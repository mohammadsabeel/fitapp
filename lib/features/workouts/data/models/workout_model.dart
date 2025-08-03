import 'package:cloud_firestore/cloud_firestore.dart';

class WorkoutModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final int duration; // in minutes
  final String difficulty; // beginner, intermediate, advanced
  final List<String> targetMuscles;
  final List<ExerciseModel> exercises;
  final String? imageUrl;
  final String? videoUrl;
  final String createdBy; // trainer/admin ID
  final DateTime createdAt;
  final bool isActive;
  final Map<String, dynamic> metadata;

  WorkoutModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.duration,
    required this.difficulty,
    required this.targetMuscles,
    required this.exercises,
    this.imageUrl,
    this.videoUrl,
    required this.createdBy,
    required this.createdAt,
    this.isActive = true,
    this.metadata = const {},
  });

  factory WorkoutModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WorkoutModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      duration: data['duration'] ?? 0,
      difficulty: data['difficulty'] ?? 'beginner',
      targetMuscles: List<String>.from(data['targetMuscles'] ?? []),
      exercises:
          (data['exercises'] as List<dynamic>?)
              ?.map((e) => ExerciseModel.fromMap(e))
              .toList() ??
          [],
      imageUrl: data['imageUrl'],
      videoUrl: data['videoUrl'],
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
      metadata: data['metadata'] ?? {},
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'duration': duration,
      'difficulty': difficulty,
      'targetMuscles': targetMuscles,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
      'metadata': metadata,
    };
  }
}

class ExerciseModel {
  final String name;
  final String description;
  final int sets;
  final int reps;
  final int? restTime; // in seconds
  final String? imageUrl;
  final String? videoUrl;
  final Map<String, dynamic> notes;

  ExerciseModel({
    required this.name,
    required this.description,
    required this.sets,
    required this.reps,
    this.restTime,
    this.imageUrl,
    this.videoUrl,
    this.notes = const {},
  });

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      sets: map['sets'] ?? 0,
      reps: map['reps'] ?? 0,
      restTime: map['restTime'],
      imageUrl: map['imageUrl'],
      videoUrl: map['videoUrl'],
      notes: map['notes'] ?? {},
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'sets': sets,
      'reps': reps,
      'restTime': restTime,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'notes': notes,
    };
  }
}

class WorkoutProgressModel {
  final String id;
  final String userId;
  final String workoutId;
  final DateTime completedAt;
  final int duration; // actual time taken
  final List<ExerciseProgress> exerciseProgress;
  final double rating; // 1-5 stars
  final String? notes;

  WorkoutProgressModel({
    required this.id,
    required this.userId,
    required this.workoutId,
    required this.completedAt,
    required this.duration,
    required this.exerciseProgress,
    this.rating = 0.0,
    this.notes,
  });

  factory WorkoutProgressModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WorkoutProgressModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      workoutId: data['workoutId'] ?? '',
      completedAt: (data['completedAt'] as Timestamp).toDate(),
      duration: data['duration'] ?? 0,
      exerciseProgress:
          (data['exerciseProgress'] as List<dynamic>?)
              ?.map((e) => ExerciseProgress.fromMap(e))
              .toList() ??
          [],
      rating: (data['rating'] ?? 0.0).toDouble(),
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'workoutId': workoutId,
      'completedAt': Timestamp.fromDate(completedAt),
      'duration': duration,
      'exerciseProgress': exerciseProgress.map((e) => e.toMap()).toList(),
      'rating': rating,
      'notes': notes,
    };
  }
}

class ExerciseProgress {
  final String exerciseName;
  final int completedSets;
  final int completedReps;
  final bool isCompleted;
  final String? notes;

  ExerciseProgress({
    required this.exerciseName,
    required this.completedSets,
    required this.completedReps,
    this.isCompleted = false,
    this.notes,
  });

  factory ExerciseProgress.fromMap(Map<String, dynamic> map) {
    return ExerciseProgress(
      exerciseName: map['exerciseName'] ?? '',
      completedSets: map['completedSets'] ?? 0,
      completedReps: map['completedReps'] ?? 0,
      isCompleted: map['isCompleted'] ?? false,
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exerciseName': exerciseName,
      'completedSets': completedSets,
      'completedReps': completedReps,
      'isCompleted': isCompleted,
      'notes': notes,
    };
  }
}
