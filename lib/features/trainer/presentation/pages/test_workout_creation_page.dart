import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../workouts/data/models/workout_model.dart';
import '../../../workouts/data/services/workout_service.dart';

class TestWorkoutCreationPage extends ConsumerStatefulWidget {
  const TestWorkoutCreationPage({super.key});

  @override
  ConsumerState<TestWorkoutCreationPage> createState() =>
      _TestWorkoutCreationPageState();
}

class _TestWorkoutCreationPageState
    extends ConsumerState<TestWorkoutCreationPage> {
  bool _isLoading = false;
  String _result = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Workout Creation'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Firebase Database Test',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'This will test creating a workout directly to Firebase without authentication.',
            ),
            const SizedBox(height: 24),

            if (_isLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Creating test workout...'),
                  ],
                ),
              )
            else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createTestWorkout,
                  child: const Text('Create Test Workout'),
                ),
              ),
              const SizedBox(height: 24),

              if (_result.isNotEmpty) ...[
                const Text(
                  'Result:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _result.startsWith('Success')
                        ? Colors.green[50]
                        : Colors.red[50],
                    border: Border.all(
                      color: _result.startsWith('Success')
                          ? Colors.green
                          : Colors.red,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _result,
                    style: TextStyle(
                      color: _result.startsWith('Success')
                          ? Colors.green[800]
                          : Colors.red[800],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _createTestWorkout() async {
    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      // Create a test workout with dummy data
      final testWorkout = WorkoutModel(
        id: '', // Will be set by Firestore
        title: 'Test Workout - ${DateTime.now().millisecondsSinceEpoch}',
        description:
            'This is a test workout created to verify Firebase connectivity.',
        category: 'Test',
        duration: 30,
        difficulty: 'beginner',
        targetMuscles: ['test'],
        exercises: [
          ExerciseModel(
            name: 'Test Exercise',
            description: 'A test exercise',
            sets: 3,
            reps: 10,
            restTime: 60,
          ),
        ],
        imageUrl: null,
        createdBy: 'test_user_id',
        createdAt: DateTime.now(),
        isActive: true,
      );

      final workoutService = ref.read(workoutServiceProvider);
      final workoutId = await workoutService.createWorkout(testWorkout);

      setState(() {
        _result =
            'Success! Workout created with ID: $workoutId\n\n'
            'This confirms that:\n'
            '✓ Firebase is properly initialized\n'
            '✓ Firestore connection is working\n'
            '✓ Workout data can be saved to database\n'
            '✓ WorkoutModel.toFirestore() is functioning correctly';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result =
            'Error: ${e.toString()}\n\n'
            'This indicates:\n'
            '✗ There is an issue with Firebase connectivity or\n'
            '✗ Firestore configuration or\n'
            '✗ Data serialization\n\n'
            'Check the console for detailed error logs.';
        _isLoading = false;
      });

      print('Detailed error: $e');
    }
  }
}
