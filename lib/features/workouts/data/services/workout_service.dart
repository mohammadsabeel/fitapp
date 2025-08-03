import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/workout_model.dart';

class WorkoutService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all workouts with optional filtering
  Stream<List<WorkoutModel>> getWorkouts({
    String? category,
    String? difficulty,
    List<String>? targetMuscles,
    String? createdBy,
  }) {
    Query query = _firestore
        .collection('workouts')
        .where('isActive', isEqualTo: true);

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    if (difficulty != null && difficulty.isNotEmpty) {
      query = query.where('difficulty', isEqualTo: difficulty);
    }
    if (createdBy != null && createdBy.isNotEmpty) {
      query = query.where('createdBy', isEqualTo: createdBy);
    }

    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => WorkoutModel.fromFirestore(doc)).toList(),
    );
  }

  // Get workout by ID
  Future<WorkoutModel?> getWorkoutById(String workoutId) async {
    try {
      final doc = await _firestore.collection('workouts').doc(workoutId).get();
      if (doc.exists) {
        return WorkoutModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get workout: $e');
    }
  }

  // Create new workout (Admin/Trainer only)
  Future<String> createWorkout(WorkoutModel workout) async {
    try {
      print('Creating workout: ${workout.title}');
      print('Created by: ${workout.createdBy}');
      print('Exercises count: ${workout.exercises.length}');

      final workoutData = workout.toFirestore();
      print('Workout data: $workoutData');

      final docRef = await _firestore.collection('workouts').add(workoutData);
      print('Workout created successfully with ID: ${docRef.id}');

      return docRef.id;
    } catch (e) {
      print('Error creating workout: $e');
      throw Exception('Failed to create workout: $e');
    }
  }

  // Update workout (Admin/Trainer only)
  Future<void> updateWorkout(String workoutId, WorkoutModel workout) async {
    try {
      await _firestore
          .collection('workouts')
          .doc(workoutId)
          .update(workout.toFirestore());
    } catch (e) {
      throw Exception('Failed to update workout: $e');
    }
  }

  // Delete workout (Admin only)
  Future<void> deleteWorkout(String workoutId) async {
    try {
      await _firestore.collection('workouts').doc(workoutId).update({
        'isActive': false,
      });
    } catch (e) {
      throw Exception('Failed to delete workout: $e');
    }
  }

  // Search workouts
  Future<List<WorkoutModel>> searchWorkouts(String searchTerm) async {
    try {
      final query = await _firestore
          .collection('workouts')
          .where('isActive', isEqualTo: true)
          .get();

      final allWorkouts = query.docs
          .map((doc) => WorkoutModel.fromFirestore(doc))
          .toList();

      // Filter workouts based on search term
      return allWorkouts.where((workout) {
        final titleMatch = workout.title.toLowerCase().contains(
          searchTerm.toLowerCase(),
        );
        final descMatch = workout.description.toLowerCase().contains(
          searchTerm.toLowerCase(),
        );
        final categoryMatch = workout.category.toLowerCase().contains(
          searchTerm.toLowerCase(),
        );
        final musclesMatch = workout.targetMuscles.any(
          (muscle) => muscle.toLowerCase().contains(searchTerm.toLowerCase()),
        );

        return titleMatch || descMatch || categoryMatch || musclesMatch;
      }).toList();
    } catch (e) {
      throw Exception('Failed to search workouts: $e');
    }
  }

  // Get workout categories
  Future<List<String>> getWorkoutCategories() async {
    try {
      final query = await _firestore
          .collection('workouts')
          .where('isActive', isEqualTo: true)
          .get();

      final categories = <String>{};
      for (final doc in query.docs) {
        final workout = WorkoutModel.fromFirestore(doc);
        categories.add(workout.category);
      }

      return categories.toList()..sort();
    } catch (e) {
      throw Exception('Failed to get categories: $e');
    }
  }

  // Log workout completion
  Future<void> logWorkoutProgress(WorkoutProgressModel progress) async {
    try {
      await _firestore
          .collection('workout_progress')
          .add(progress.toFirestore());

      // Update user stats
      await _updateUserStats(progress.userId, progress);
    } catch (e) {
      throw Exception('Failed to log workout progress: $e');
    }
  }

  // Get workout progress for a user
  Stream<List<WorkoutProgressModel>> getUserWorkoutProgress(String userId) {
    return _firestore
        .collection('workout_progress')
        .where('userId', isEqualTo: userId)
        .orderBy('completedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => WorkoutProgressModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Private method to update user statistics
  Future<void> _updateUserStats(
    String userId,
    WorkoutProgressModel progress,
  ) async {
    final statsRef = _firestore.collection('user_stats').doc(userId);

    await _firestore.runTransaction((transaction) async {
      final statsDoc = await transaction.get(statsRef);

      if (statsDoc.exists) {
        final currentStats = statsDoc.data() as Map<String, dynamic>;
        transaction.update(statsRef, {
          'totalWorkouts': (currentStats['totalWorkouts'] ?? 0) + 1,
          'totalMinutesExercised':
              (currentStats['totalMinutesExercised'] ?? 0) + progress.duration,
          'lastWorkout': Timestamp.fromDate(progress.completedAt),
          'averageRating': _calculateNewAverage(
            currentStats['averageRating'] ?? 0.0,
            currentStats['totalWorkouts'] ?? 0,
            progress.rating,
          ),
        });
      } else {
        transaction.set(statsRef, {
          'totalWorkouts': 1,
          'totalMinutesExercised': progress.duration,
          'lastWorkout': Timestamp.fromDate(progress.completedAt),
          'averageRating': progress.rating,
        });
      }
    });
  }

  double _calculateNewAverage(
    double currentAvg,
    int totalWorkouts,
    double newRating,
  ) {
    if (totalWorkouts == 0) return newRating;
    return ((currentAvg * totalWorkouts) + newRating) / (totalWorkouts + 1);
  }
}

// Providers
// Riverpod provider
final workoutServiceProvider = Provider<WorkoutService>(
  (ref) => WorkoutService(),
);

// Stream provider for all workouts
final workoutsStreamProvider = StreamProvider<List<WorkoutModel>>((ref) {
  final service = ref.read(workoutServiceProvider);
  return service.getWorkouts();
});

// Provider for filtered workouts by category
final workoutsByCategoryProvider =
    StreamProvider.family<List<WorkoutModel>, String>((ref, category) {
      final service = ref.read(workoutServiceProvider);
      return service.getWorkouts(category: category != 'All' ? category : null);
    });

// Provider for workouts by creator
final workoutsByCreatorProvider =
    StreamProvider.family<List<WorkoutModel>, String>((ref, creatorId) {
      final service = ref.read(workoutServiceProvider);
      return service.getWorkouts(createdBy: creatorId);
    });

final workoutsProvider =
    StreamProvider.family<List<WorkoutModel>, WorkoutFilters>((ref, filters) {
      final service = ref.read(workoutServiceProvider);
      return service.getWorkouts(
        category: filters.category,
        difficulty: filters.difficulty,
        targetMuscles: filters.targetMuscles,
        createdBy: filters.createdBy,
      );
    });

final workoutCategoriesProvider = FutureProvider<List<String>>((ref) {
  final service = ref.read(workoutServiceProvider);
  return service.getWorkoutCategories();
});

final userWorkoutProgressProvider =
    StreamProvider.family<List<WorkoutProgressModel>, String>((ref, userId) {
      final service = ref.read(workoutServiceProvider);
      return service.getUserWorkoutProgress(userId);
    });

class WorkoutFilters {
  final String? category;
  final String? difficulty;
  final List<String>? targetMuscles;
  final String? createdBy;

  WorkoutFilters({
    this.category,
    this.difficulty,
    this.targetMuscles,
    this.createdBy,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutFilters &&
          runtimeType == other.runtimeType &&
          category == other.category &&
          difficulty == other.difficulty &&
          targetMuscles == other.targetMuscles &&
          createdBy == other.createdBy;

  @override
  int get hashCode =>
      category.hashCode ^
      difficulty.hashCode ^
      targetMuscles.hashCode ^
      createdBy.hashCode;
}
