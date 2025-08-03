import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../messaging/presentation/pages/messaging_page.dart';
import '../../../progress/data/models/progress_model.dart';
import '../../../progress/data/services/progress_service.dart';

class TrainerMessagingPage extends ConsumerWidget {
  const TrainerMessagingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trainerId = 'current_trainer_id'; // TODO: Get from auth
    final assignmentsAsync = ref.watch(trainerAssignmentsProvider(trainerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Message Trainees'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment),
            onPressed: () => _startNewConversation(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick access to trainee list
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Trainees',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                assignmentsAsync.when(
                  data: (assignments) {
                    if (assignments.isEmpty) {
                      return const Text(
                        'No assigned trainees yet',
                        style: TextStyle(color: Colors.grey),
                      );
                    }

                    return SizedBox(
                      height: 60,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: assignments.length,
                        itemBuilder: (context, index) {
                          final assignment = assignments[index];
                          return _buildTraineeQuickAccess(context, assignment);
                        },
                      ),
                    );
                  },
                  loading: () => const SizedBox(
                    height: 60,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stack) => const Text(
                    'Error loading trainees',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ),

          // Main messaging interface
          Expanded(
            child: const MessagingPage(), // Reuse existing messaging page
          ),
        ],
      ),
    );
  }

  Widget _buildTraineeQuickAccess(
    BuildContext context,
    TrainerAssignmentModel assignment,
  ) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _messageTrainee(context, assignment.traineeId),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Theme.of(
                context,
              ).primaryColor.withValues(alpha: 0.1),
              child: Text(
                'T', // TODO: Get actual initials
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Trainee', // TODO: Get actual name
            style: const TextStyle(fontSize: 10),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _messageTrainee(BuildContext context, String traineeId) {
    // TODO: Navigate to specific conversation with trainee
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening conversation with trainee $traineeId')),
    );
  }

  void _startNewConversation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start New Conversation'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Trainee Email or ID',
                hintText: 'Enter trainee email or ID',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Initial Message',
                hintText: 'Type your message...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Conversation started!')),
              );
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }
}
