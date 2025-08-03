import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/workout_model.dart';
import '../../data/services/mock_workout_service.dart';

class WorkoutDetailPage extends ConsumerWidget {
  final String workoutId;

  const WorkoutDetailPage({super.key, required this.workoutId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allWorkouts = ref.watch(mockWorkoutProvider);
    final workout = allWorkouts.firstWhere(
      (w) => w.id == workoutId,
      orElse: () => allWorkouts.first, // Fallback to first workout if not found
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(workout.title),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _buildWorkoutDetail(context, workout),
    );
  }

  Widget _buildWorkoutDetail(BuildContext context, WorkoutModel workout) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Image
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withValues(alpha: 0.7),
                ],
              ),
            ),
            child: workout.imageUrl != null && workout.imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: workout.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[300],
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) =>
                        _buildPlaceholderImage(context),
                  )
                : _buildPlaceholderImage(context),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Category
                Text(
                  workout.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Chip(
                      label: Text(workout.category),
                      backgroundColor: Theme.of(
                        context,
                      ).primaryColor.withValues(alpha: 0.1),
                    ),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(workout.difficulty),
                      backgroundColor: _getDifficultyColor(
                        workout.difficulty,
                      ).withValues(alpha: 0.1),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Quick Info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildInfoItem(
                      Icons.timer,
                      '${workout.duration} min',
                      'Duration',
                    ),
                    _buildInfoItem(
                      Icons.local_fire_department,
                      '${_estimateCalories(workout.duration)}',
                      'Calories',
                    ),
                    _buildInfoItem(
                      Icons.fitness_center,
                      '${workout.exercises.length}',
                      'Exercises',
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Description
                if (workout.description.isNotEmpty) ...[
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    workout.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                ],

                // Target Muscles
                if (workout.targetMuscles.isNotEmpty) ...[
                  Text(
                    'Target Muscles',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: workout.targetMuscles
                        .map(
                          (muscle) => Chip(
                            label: Text(muscle.capitalize()),
                            backgroundColor: Colors.grey[200],
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                // Exercises
                Text(
                  'Exercises',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                ...workout.exercises.asMap().entries.map((entry) {
                  final index = entry.key;
                  final exercise = entry.value;
                  return _buildExerciseCard(context, exercise, index + 1);
                }),

                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _startWorkout(context, workout),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start Workout'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () => _addToFavorites(context, workout),
                      icon: const Icon(Icons.favorite_border),
                      label: const Text('Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: const Center(
        child: Icon(Icons.fitness_center, size: 64, color: Colors.white),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  Widget _buildExerciseCard(
    BuildContext context,
    ExerciseModel exercise,
    int number,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (exercise.sets > 0 && exercise.reps > 0)
                    Text('${exercise.sets} sets × ${exercise.reps} reps')
                  else if (exercise.reps > 0)
                    Text('${exercise.reps} reps'),
                  if (exercise.restTime != null && exercise.restTime! > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Rest: ${exercise.restTime} seconds',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                  if (exercise.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      exercise.description,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
            ),
            if (exercise.videoUrl != null && exercise.videoUrl!.isNotEmpty)
              IconButton(
                onPressed: () => _playVideo(context, exercise.videoUrl!),
                icon: const Icon(Icons.play_circle_filled),
                color: Theme.of(context).primaryColor,
              ),
          ],
        ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  int _estimateCalories(int duration) {
    // Simple estimation: ~10 calories per minute for strength training
    return duration * 10;
  }

  void _startWorkout(BuildContext context, WorkoutModel workout) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Starting workout: ${workout.title}'),
        action: SnackBarAction(
          label: 'Track',
          onPressed: () {
            // TODO: Navigate to workout tracking page
          },
        ),
      ),
    );
  }

  void _addToFavorites(BuildContext context, WorkoutModel workout) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${workout.title} added to favorites')),
    );
  }

  void _playVideo(BuildContext context, String videoUrl) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Video player integration will be available in the next update',
        ),
      ),
    );
  }
}

extension StringCapitalize on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}
