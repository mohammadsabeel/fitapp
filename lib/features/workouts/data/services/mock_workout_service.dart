import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/workout_model.dart';

class MockWorkoutService {
  static List<WorkoutModel> _mockWorkouts = [
    WorkoutModel(
      id: '1',
      title: 'Full Body HIIT Blast',
      description:
          'High-intensity interval training to burn calories and build strength. Perfect for busy schedules!',
      category: 'HIIT',
      duration: 30,
      difficulty: 'intermediate',
      targetMuscles: ['full body', 'cardio', 'core'],
      exercises: [
        ExerciseModel(
          name: 'Burpees',
          description: 'Full-body explosive movement',
          sets: 3,
          reps: 12,
          restTime: 30,
        ),
        ExerciseModel(
          name: 'Mountain Climbers',
          description: 'Core and cardio exercise',
          sets: 3,
          reps: 20,
          restTime: 30,
        ),
        ExerciseModel(
          name: 'Jump Squats',
          description: 'Explosive lower body movement',
          sets: 3,
          reps: 15,
          restTime: 45,
        ),
        ExerciseModel(
          name: 'Push-up to T',
          description: 'Upper body and core stabilization',
          sets: 3,
          reps: 10,
          restTime: 30,
        ),
      ],
      imageUrl:
          'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=500&h=300&fit=crop',
      createdBy: 'trainer_1',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),

    WorkoutModel(
      id: '2',
      title: 'Upper Body Strength Builder',
      description:
          'Build impressive upper body strength with these compound exercises. Focus on form and progressive overload.',
      category: 'Strength',
      duration: 45,
      difficulty: 'intermediate',
      targetMuscles: ['chest', 'back', 'shoulders', 'arms'],
      exercises: [
        ExerciseModel(
          name: 'Push-ups',
          description: 'Classic chest and tricep builder',
          sets: 4,
          reps: 12,
          restTime: 60,
        ),
        ExerciseModel(
          name: 'Pull-ups',
          description: 'Back and bicep strengthener',
          sets: 4,
          reps: 8,
          restTime: 90,
        ),
        ExerciseModel(
          name: 'Pike Push-ups',
          description: 'Shoulder focused variation',
          sets: 3,
          reps: 10,
          restTime: 60,
        ),
        ExerciseModel(
          name: 'Tricep Dips',
          description: 'Bodyweight tricep exercise',
          sets: 3,
          reps: 12,
          restTime: 60,
        ),
      ],
      imageUrl:
          'https://images.unsplash.com/photo-1605296867424-35fc25c9212a?w=500&h=300&fit=crop',
      createdBy: 'trainer_2',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),

    WorkoutModel(
      id: '3',
      title: 'Core Power Yoga Flow',
      description:
          'Strengthen your core while improving flexibility and balance. Perfect mind-body connection workout.',
      category: 'Yoga',
      duration: 40,
      difficulty: 'beginner',
      targetMuscles: ['core', 'flexibility', 'balance'],
      exercises: [
        ExerciseModel(
          name: 'Plank',
          description: 'Core stability hold',
          sets: 3,
          reps: 1,
          restTime: 30,
        ),
        ExerciseModel(
          name: 'Boat Pose',
          description: 'V-shaped core strengthener',
          sets: 3,
          reps: 1,
          restTime: 30,
        ),
        ExerciseModel(
          name: 'Warrior III',
          description: 'Balance and core integration',
          sets: 2,
          reps: 1,
          restTime: 30,
        ),
        ExerciseModel(
          name: 'Side Plank',
          description: 'Lateral core strength',
          sets: 2,
          reps: 1,
          restTime: 30,
        ),
      ],
      imageUrl:
          'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=500&h=300&fit=crop',
      createdBy: 'trainer_3',
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),

    WorkoutModel(
      id: '4',
      title: 'Cardio Dance Party',
      description:
          'Fun, high-energy dance workout that burns calories while having a blast. No experience needed!',
      category: 'Cardio',
      duration: 35,
      difficulty: 'beginner',
      targetMuscles: ['cardio', 'full body', 'coordination'],
      exercises: [
        ExerciseModel(
          name: 'Grapevine Steps',
          description: 'Side-stepping dance move',
          sets: 4,
          reps: 16,
          restTime: 15,
        ),
        ExerciseModel(
          name: 'Box Steps',
          description: 'Four-count stepping pattern',
          sets: 4,
          reps: 20,
          restTime: 15,
        ),
        ExerciseModel(
          name: 'Arm Circles',
          description: 'Rhythmic arm movements',
          sets: 3,
          reps: 24,
          restTime: 10,
        ),
        ExerciseModel(
          name: 'Hip Swivels',
          description: 'Core and hip mobility',
          sets: 3,
          reps: 20,
          restTime: 15,
        ),
      ],
      imageUrl:
          'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=500&h=300&fit=crop',
      createdBy: 'trainer_4',
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),

    WorkoutModel(
      id: '5',
      title: 'Lower Body Power',
      description:
          'Build strong, powerful legs with this intense lower body workout. Squats, lunges, and more!',
      category: 'Strength',
      duration: 50,
      difficulty: 'advanced',
      targetMuscles: ['quads', 'glutes', 'hamstrings', 'calves'],
      exercises: [
        ExerciseModel(
          name: 'Squats',
          description: 'Fundamental lower body exercise',
          sets: 4,
          reps: 15,
          restTime: 60,
        ),
        ExerciseModel(
          name: 'Bulgarian Split Squats',
          description: 'Single-leg strength builder',
          sets: 3,
          reps: 12,
          restTime: 60,
        ),
        ExerciseModel(
          name: 'Single-leg Deadlifts',
          description: 'Hamstring and balance challenge',
          sets: 3,
          reps: 10,
          restTime: 60,
        ),
        ExerciseModel(
          name: 'Walking Lunges',
          description: 'Dynamic leg strengthener',
          sets: 3,
          reps: 20,
          restTime: 45,
        ),
      ],
      imageUrl:
          'https://images.unsplash.com/photo-1434608519344-49d77a699e1d?w=500&h=300&fit=crop',
      createdBy: 'trainer_1',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),

    WorkoutModel(
      id: '6',
      title: 'Mindful Stretching Session',
      description:
          'Relax and restore with gentle stretches that improve flexibility and reduce tension.',
      category: 'Flexibility',
      duration: 25,
      difficulty: 'beginner',
      targetMuscles: ['flexibility', 'relaxation', 'mobility'],
      exercises: [
        ExerciseModel(
          name: 'Cat-Cow Stretch',
          description: 'Spine mobility and flexibility',
          sets: 2,
          reps: 10,
          restTime: 10,
        ),
        ExerciseModel(
          name: 'Child\'s Pose',
          description: 'Relaxing back stretch',
          sets: 1,
          reps: 1,
          restTime: 0,
        ),
        ExerciseModel(
          name: 'Pigeon Pose',
          description: 'Hip opener and stretch',
          sets: 2,
          reps: 1,
          restTime: 30,
        ),
        ExerciseModel(
          name: 'Seated Forward Fold',
          description: 'Hamstring and back stretch',
          sets: 1,
          reps: 1,
          restTime: 0,
        ),
      ],
      imageUrl:
          'https://images.unsplash.com/photo-1506629905607-bb015ec4db12?w=500&h=300&fit=crop',
      createdBy: 'trainer_3',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  static List<WorkoutModel> getAllWorkouts() {
    return _mockWorkouts;
  }

  static List<WorkoutModel> getWorkoutsByCategory(String category) {
    return _mockWorkouts
        .where(
          (workout) => workout.category.toLowerCase() == category.toLowerCase(),
        )
        .toList();
  }

  static List<WorkoutModel> getWorkoutsByDifficulty(String difficulty) {
    return _mockWorkouts
        .where(
          (workout) =>
              workout.difficulty.toLowerCase() == difficulty.toLowerCase(),
        )
        .toList();
  }

  static WorkoutModel? getWorkoutById(String id) {
    try {
      return _mockWorkouts.firstWhere((workout) => workout.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<WorkoutModel> searchWorkouts(String query) {
    if (query.isEmpty) return _mockWorkouts;

    return _mockWorkouts
        .where(
          (workout) =>
              workout.title.toLowerCase().contains(query.toLowerCase()) ||
              workout.description.toLowerCase().contains(query.toLowerCase()) ||
              workout.category.toLowerCase().contains(query.toLowerCase()) ||
              workout.targetMuscles.any(
                (muscle) => muscle.toLowerCase().contains(query.toLowerCase()),
              ),
        )
        .toList();
  }

  static List<String> getCategories() {
    return _mockWorkouts.map((w) => w.category).toSet().toList();
  }

  static List<String> getDifficulties() {
    return ['beginner', 'intermediate', 'advanced'];
  }
}

// Providers for Riverpod
final mockWorkoutProvider = Provider<List<WorkoutModel>>((ref) {
  return MockWorkoutService.getAllWorkouts();
});

final workoutByIdProvider = Provider.family<WorkoutModel?, String>((ref, id) {
  return MockWorkoutService.getWorkoutById(id);
});

final workoutsByCategoryProvider = Provider.family<List<WorkoutModel>, String>((
  ref,
  category,
) {
  return MockWorkoutService.getWorkoutsByCategory(category);
});

final workoutsByDifficultyProvider =
    Provider.family<List<WorkoutModel>, String>((ref, difficulty) {
      return MockWorkoutService.getWorkoutsByDifficulty(difficulty);
    });

final searchWorkoutsProvider = Provider.family<List<WorkoutModel>, String>((
  ref,
  query,
) {
  return MockWorkoutService.searchWorkouts(query);
});

final workoutCategoriesProvider = Provider<List<String>>((ref) {
  return MockWorkoutService.getCategories();
});
