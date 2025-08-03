import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/progress_model.dart';

class ProgressService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Log daily check-in
  Future<void> logCheckIn(CheckInModel checkIn) async {
    try {
      // Check if there's already a check-in for today
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final existingCheckIn = await _firestore
          .collection('check_ins')
          .where('userId', isEqualTo: checkIn.userId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      if (existingCheckIn.docs.isNotEmpty) {
        // Update existing check-in
        await _firestore
            .collection('check_ins')
            .doc(existingCheckIn.docs.first.id)
            .update(checkIn.toFirestore());
      } else {
        // Create new check-in
        await _firestore.collection('check_ins').add(checkIn.toFirestore());
      }

      // Update streak
      await _updateStreak(checkIn.userId);
    } catch (e) {
      throw Exception('Failed to log check-in: $e');
    }
  }

  // Get user check-ins
  Stream<List<CheckInModel>> getUserCheckIns(String userId, {int? limitDays}) {
    Query query = _firestore
        .collection('check_ins')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true);

    if (limitDays != null) {
      final cutoffDate = DateTime.now().subtract(Duration(days: limitDays));
      query = query.where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(cutoffDate),
      );
    }

    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => CheckInModel.fromFirestore(doc)).toList(),
    );
  }

  // Get today's check-in
  Future<CheckInModel?> getTodayCheckIn(String userId) async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final query = await _firestore
          .collection('check_ins')
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      if (query.docs.isNotEmpty) {
        return CheckInModel.fromFirestore(query.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get today\'s check-in: $e');
    }
  }

  // Get user progress statistics
  Future<ProgressStatsModel> getUserStats(String userId) async {
    try {
      final doc = await _firestore.collection('user_stats').doc(userId).get();
      if (doc.exists) {
        return ProgressStatsModel.fromFirestore(doc);
      } else {
        // Create default stats
        final defaultStats = ProgressStatsModel(
          userId: userId,
          lastWorkout: DateTime.now().subtract(const Duration(days: 365)),
        );
        await _firestore
            .collection('user_stats')
            .doc(userId)
            .set(defaultStats.toFirestore());
        return defaultStats;
      }
    } catch (e) {
      throw Exception('Failed to get user stats: $e');
    }
  }

  // Get trainer's assigned users and their progress
  Stream<List<TrainerAssignmentModel>> getTrainerAssignments(String trainerId) {
    return _firestore
        .collection('trainer_assignments')
        .where('trainerId', isEqualTo: trainerId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TrainerAssignmentModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Assign trainer to trainee (Admin only)
  Future<void> assignTrainer(
    String trainerId,
    String traineeId, {
    String? notes,
  }) async {
    try {
      // Check if assignment already exists
      final existing = await _firestore
          .collection('trainer_assignments')
          .where('trainerId', isEqualTo: trainerId)
          .where('traineeId', isEqualTo: traineeId)
          .where('isActive', isEqualTo: true)
          .get();

      if (existing.docs.isEmpty) {
        final assignment = TrainerAssignmentModel(
          id: '',
          trainerId: trainerId,
          traineeId: traineeId,
          assignedAt: DateTime.now(),
          notes: notes,
        );

        await _firestore
            .collection('trainer_assignments')
            .add(assignment.toFirestore());
      }
    } catch (e) {
      throw Exception('Failed to assign trainer: $e');
    }
  }

  // Remove trainer assignment (Admin only)
  Future<void> removeTrainerAssignment(String assignmentId) async {
    try {
      await _firestore
          .collection('trainer_assignments')
          .doc(assignmentId)
          .update({'isActive': false});
    } catch (e) {
      throw Exception('Failed to remove trainer assignment: $e');
    }
  }

  // Get weekly progress summary
  Future<Map<String, dynamic>> getWeeklyProgress(String userId) async {
    try {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 7));

      // Get check-ins for the week
      final checkIns = await _firestore
          .collection('check_ins')
          .where('userId', isEqualTo: userId)
          .where(
            'date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfWeek),
          )
          .where('date', isLessThan: Timestamp.fromDate(endOfWeek))
          .get();

      // Get workouts for the week
      final workouts = await _firestore
          .collection('workout_progress')
          .where('userId', isEqualTo: userId)
          .where(
            'completedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfWeek),
          )
          .where('completedAt', isLessThan: Timestamp.fromDate(endOfWeek))
          .get();

      final checkInData = checkIns.docs
          .map((doc) => CheckInModel.fromFirestore(doc))
          .toList();
      final workoutData = workouts.docs.map((doc) => doc.data()).toList();

      return {
        'checkIns': checkInData.length,
        'workouts': workoutData.length,
        'totalMinutes': workoutData.fold<int>(
          0,
          (total, workout) => total + ((workout['duration'] ?? 0) as int),
        ),
        'averageMood': checkInData.isEmpty
            ? 'neutral'
            : _calculateAverageMood(checkInData),
        'averageEnergy': checkInData.isEmpty
            ? 5.0
            : checkInData.map((c) => c.energyLevel).reduce((a, b) => a + b) /
                  checkInData.length,
      };
    } catch (e) {
      throw Exception('Failed to get weekly progress: $e');
    }
  }

  // Private method to update user streak
  Future<void> _updateStreak(String userId) async {
    try {
      final now = DateTime.now();

      // Get recent check-ins
      final recentCheckIns = await _firestore
          .collection('check_ins')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .limit(30)
          .get();

      final checkInDates =
          recentCheckIns.docs
              .map((doc) => CheckInModel.fromFirestore(doc))
              .map(
                (checkIn) => DateTime(
                  checkIn.date.year,
                  checkIn.date.month,
                  checkIn.date.day,
                ),
              )
              .toSet()
              .toList()
            ..sort((a, b) => b.compareTo(a));

      int currentStreak = 0;
      DateTime expectedDate = DateTime(now.year, now.month, now.day);

      for (final checkInDate in checkInDates) {
        if (checkInDate.isAtSameMomentAs(expectedDate)) {
          currentStreak++;
          expectedDate = expectedDate.subtract(const Duration(days: 1));
        } else {
          break;
        }
      }

      // Update user stats with new streak
      final statsRef = _firestore.collection('user_stats').doc(userId);
      await _firestore.runTransaction((transaction) async {
        final statsDoc = await transaction.get(statsRef);

        final currentData = statsDoc.exists
            ? statsDoc.data() as Map<String, dynamic>
            : {};
        final longestStreak = currentData['longestStreak'] ?? 0;

        transaction.set(statsRef, {
          ...currentData,
          'currentStreak': currentStreak,
          'longestStreak': currentStreak > longestStreak
              ? currentStreak
              : longestStreak,
        }, SetOptions(merge: true));
      });
    } catch (e) {
      throw Exception('Failed to update streak: $e');
    }
  }

  String _calculateAverageMood(List<CheckInModel> checkIns) {
    final moodCounts = <String, int>{};
    for (final checkIn in checkIns) {
      moodCounts[checkIn.mood] = (moodCounts[checkIn.mood] ?? 0) + 1;
    }

    String mostCommonMood = 'neutral';
    int maxCount = 0;
    moodCounts.forEach((mood, occurrences) {
      if (occurrences > maxCount) {
        maxCount = occurrences;
        mostCommonMood = mood;
      }
    });

    return mostCommonMood;
  }
}

// Providers
final progressServiceProvider = Provider<ProgressService>(
  (ref) => ProgressService(),
);

final userCheckInsProvider = StreamProvider.family<List<CheckInModel>, String>((
  ref,
  userId,
) {
  final service = ref.read(progressServiceProvider);
  return service.getUserCheckIns(userId, limitDays: 30);
});

final userStatsProvider = FutureProvider.family<ProgressStatsModel, String>((
  ref,
  userId,
) {
  final service = ref.read(progressServiceProvider);
  return service.getUserStats(userId);
});

final trainerAssignmentsProvider =
    StreamProvider.family<List<TrainerAssignmentModel>, String>((
      ref,
      trainerId,
    ) {
      final service = ref.read(progressServiceProvider);
      return service.getTrainerAssignments(trainerId);
    });

final todayCheckInProvider = FutureProvider.family<CheckInModel?, String>((
  ref,
  userId,
) {
  final service = ref.read(progressServiceProvider);
  return service.getTodayCheckIn(userId);
});

final weeklyProgressProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, userId) {
      final service = ref.read(progressServiceProvider);
      return service.getWeeklyProgress(userId);
    });
