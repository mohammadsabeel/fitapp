import 'package:cloud_firestore/cloud_firestore.dart';

class CheckInModel {
  final String id;
  final String userId;
  final DateTime date;
  final double? weight;
  final String mood; // happy, neutral, tired, motivated, etc.
  final int energyLevel; // 1-10
  final int sleepHours;
  final String? notes;
  final List<String> completedWorkouts;
  final Map<String, dynamic> customFields;

  CheckInModel({
    required this.id,
    required this.userId,
    required this.date,
    this.weight,
    required this.mood,
    required this.energyLevel,
    required this.sleepHours,
    this.notes,
    required this.completedWorkouts,
    this.customFields = const {},
  });

  factory CheckInModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CheckInModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      weight: data['weight']?.toDouble(),
      mood: data['mood'] ?? 'neutral',
      energyLevel: data['energyLevel'] ?? 5,
      sleepHours: data['sleepHours'] ?? 8,
      notes: data['notes'],
      completedWorkouts: List<String>.from(data['completedWorkouts'] ?? []),
      customFields: data['customFields'] ?? {},
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'weight': weight,
      'mood': mood,
      'energyLevel': energyLevel,
      'sleepHours': sleepHours,
      'notes': notes,
      'completedWorkouts': completedWorkouts,
      'customFields': customFields,
    };
  }
}

class ProgressStatsModel {
  final String userId;
  final int totalWorkouts;
  final int totalMinutesExercised;
  final double averageRating;
  final Map<String, int> workoutsByCategory;
  final Map<String, int> workoutsByDifficulty;
  final DateTime lastWorkout;
  final int currentStreak;
  final int longestStreak;
  final List<WeightRecord> weightHistory;
  final Map<String, dynamic> achievements;

  ProgressStatsModel({
    required this.userId,
    this.totalWorkouts = 0,
    this.totalMinutesExercised = 0,
    this.averageRating = 0.0,
    this.workoutsByCategory = const {},
    this.workoutsByDifficulty = const {},
    required this.lastWorkout,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.weightHistory = const [],
    this.achievements = const {},
  });

  factory ProgressStatsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProgressStatsModel(
      userId: doc.id,
      totalWorkouts: data['totalWorkouts'] ?? 0,
      totalMinutesExercised: data['totalMinutesExercised'] ?? 0,
      averageRating: (data['averageRating'] ?? 0.0).toDouble(),
      workoutsByCategory: Map<String, int>.from(
        data['workoutsByCategory'] ?? {},
      ),
      workoutsByDifficulty: Map<String, int>.from(
        data['workoutsByDifficulty'] ?? {},
      ),
      lastWorkout: data['lastWorkout'] != null
          ? (data['lastWorkout'] as Timestamp).toDate()
          : DateTime.now().subtract(const Duration(days: 365)),
      currentStreak: data['currentStreak'] ?? 0,
      longestStreak: data['longestStreak'] ?? 0,
      weightHistory:
          (data['weightHistory'] as List<dynamic>?)
              ?.map((e) => WeightRecord.fromMap(e))
              .toList() ??
          [],
      achievements: data['achievements'] ?? {},
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'totalWorkouts': totalWorkouts,
      'totalMinutesExercised': totalMinutesExercised,
      'averageRating': averageRating,
      'workoutsByCategory': workoutsByCategory,
      'workoutsByDifficulty': workoutsByDifficulty,
      'lastWorkout': Timestamp.fromDate(lastWorkout),
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'weightHistory': weightHistory.map((e) => e.toMap()).toList(),
      'achievements': achievements,
    };
  }
}

class WeightRecord {
  final DateTime date;
  final double weight;

  WeightRecord({required this.date, required this.weight});

  factory WeightRecord.fromMap(Map<String, dynamic> map) {
    return WeightRecord(
      date: (map['date'] as Timestamp).toDate(),
      weight: (map['weight'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'date': Timestamp.fromDate(date), 'weight': weight};
  }
}

class TrainerAssignmentModel {
  final String id;
  final String trainerId;
  final String traineeId;
  final DateTime assignedAt;
  final bool isActive;
  final String? notes;

  TrainerAssignmentModel({
    required this.id,
    required this.trainerId,
    required this.traineeId,
    required this.assignedAt,
    this.isActive = true,
    this.notes,
  });

  factory TrainerAssignmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TrainerAssignmentModel(
      id: doc.id,
      trainerId: data['trainerId'] ?? '',
      traineeId: data['traineeId'] ?? '',
      assignedAt: (data['assignedAt'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'trainerId': trainerId,
      'traineeId': traineeId,
      'assignedAt': Timestamp.fromDate(assignedAt),
      'isActive': isActive,
      'notes': notes,
    };
  }
}
