import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../progress/data/models/progress_model.dart';
import '../../../progress/data/services/progress_service.dart';

class TrainerUsersPage extends ConsumerWidget {
  const TrainerUsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trainerId = 'current_trainer_id'; // TODO: Get from auth
    final assignmentsAsync = ref.watch(trainerAssignmentsProvider(trainerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Trainees'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: assignmentsAsync.when(
        data: (assignments) {
          if (assignments.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.group_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No assigned trainees yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Trainees will appear here once assigned by an admin',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              final assignment = assignments[index];
              return _buildTraineeCard(context, ref, assignment);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Error loading trainees',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTraineeCard(
    BuildContext context,
    WidgetRef ref,
    TrainerAssignmentModel assignment,
  ) {
    // TODO: Get actual user data
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(
                    context,
                  ).primaryColor.withValues(alpha: 0.1),
                  child: Text(
                    'U', // TODO: Get actual initials
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Trainee ${assignment.traineeId}', // TODO: Get actual name
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Assigned: ${_formatDate(assignment.assignedAt)}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      if (assignment.notes != null &&
                          assignment.notes!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          assignment.notes!,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'view_progress':
                        _viewProgress(context, assignment.traineeId);
                        break;
                      case 'send_message':
                        _sendMessage(context, assignment.traineeId);
                        break;
                      case 'assign_workout':
                        _assignWorkout(context, assignment.traineeId);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'view_progress',
                      child: ListTile(
                        leading: Icon(Icons.trending_up),
                        title: Text('View Progress'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'send_message',
                      child: ListTile(
                        leading: Icon(Icons.message),
                        title: Text('Send Message'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'assign_workout',
                      child: ListTile(
                        leading: Icon(Icons.fitness_center),
                        title: Text('Assign Workout'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quick Stats
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    context,
                    'Workouts',
                    '12', // TODO: Get actual stats
                    Icons.fitness_center,
                  ),
                  _buildStatItem(
                    context,
                    'Streak',
                    '5 days', // TODO: Get actual stats
                    Icons.local_fire_department,
                  ),
                  _buildStatItem(
                    context,
                    'Check-ins',
                    '85%', // TODO: Get actual stats
                    Icons.check_circle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    } else {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    }
  }

  void _viewProgress(BuildContext context, String traineeId) {
    // TODO: Navigate to trainee progress page
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Viewing progress for trainee $traineeId')),
    );
  }

  void _sendMessage(BuildContext context, String traineeId) {
    // TODO: Navigate to messaging with specific trainee
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Messaging trainee $traineeId')));
  }

  void _assignWorkout(BuildContext context, String traineeId) {
    // TODO: Show workout assignment dialog
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Assigning workout to trainee $traineeId')),
    );
  }
}
