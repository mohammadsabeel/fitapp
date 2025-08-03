import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'create_workout_page.dart';
import 'trainer_users_page.dart';
import 'trainer_messaging_page.dart';
import 'trainer_analytics_page.dart';
import 'test_workout_creation_page.dart';

class TrainerDashboardPage extends ConsumerWidget {
  const TrainerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trainer Dashboard'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () => _testDatabaseConnection(context),
            tooltip: 'Test Database',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _createWorkout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(context),
            const SizedBox(height: 24),

            // Stats Overview
            Text(
              'Your Performance',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatsGrid(context),

            const SizedBox(height: 24),

            // Active Clients
            Text(
              'Active Clients',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildActiveClients(context),

            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildQuickActions(context),

            const SizedBox(height: 24),

            // Recent Activity
            Text(
              'Recent Activity',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildRecentActivity(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.sports, size: 48, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            'Welcome back, Trainer!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Track your clients\' progress and create amazing workouts',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _buildStatCard(
          context,
          'Active Clients',
          '12',
          Icons.people,
          Colors.blue,
        ),
        _buildStatCard(
          context,
          'This Week',
          '8',
          Icons.calendar_today,
          Colors.green,
          'Sessions',
        ),
        _buildStatCard(
          context,
          'Workouts Created',
          '24',
          Icons.fitness_center,
          Colors.orange,
        ),
        _buildStatCard(
          context,
          'Avg Rating',
          '4.8',
          Icons.star,
          Colors.purple,
          '⭐',
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color, [
    String? subtitle,
  ]) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey[500], fontSize: 10),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveClients(BuildContext context) {
    final clients = [
      {'name': 'Sarah Johnson', 'progress': '85%', 'lastSeen': '2 hours ago'},
      {'name': 'Mike Chen', 'progress': '92%', 'lastSeen': '5 hours ago'},
      {'name': 'Emma Wilson', 'progress': '78%', 'lastSeen': '1 day ago'},
      {'name': 'David Brown', 'progress': '95%', 'lastSeen': '3 hours ago'},
    ];

    return Column(
      children: [
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: clients.length,
            itemBuilder: (context, index) {
              final client = clients[index];
              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.1),
                          child: Text(
                            client['name']![0],
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          client['name']!,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Progress: ${client['progress']}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          client['lastSeen']!,
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _viewAllClients(context),
            icon: const Icon(Icons.people),
            label: const Text('View All Trainees'),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            context,
            'Create Workout',
            Icons.add_circle,
            () => _createWorkout(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            context,
            'Message Clients',
            Icons.message,
            () => _messageClients(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            context,
            'View Analytics',
            Icons.analytics,
            () => _viewAnalytics(context),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: Theme.of(context).primaryColor),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    final activities = [
      {
        'action': 'Sarah completed "Upper Body Blast"',
        'time': '15 minutes ago',
      },
      {'action': 'Mike started "Cardio Burn"', 'time': '1 hour ago'},
      {'action': 'Emma sent you a message', 'time': '2 hours ago'},
      {'action': 'New workout "Core Power" published', 'time': '5 hours ago'},
    ];

    return Column(
      children: activities
          .map(
            (activity) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: Theme.of(
                    context,
                  ).primaryColor.withValues(alpha: 0.1),
                  child: Icon(
                    Icons.fitness_center,
                    color: Theme.of(context).primaryColor,
                    size: 16,
                  ),
                ),
                title: Text(
                  activity['action']!,
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: Text(
                  activity['time']!,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  void _createWorkout(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const CreateWorkoutPage()));
  }

  void _messageClients(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const TrainerMessagingPage()),
    );
  }

  void _viewAnalytics(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const TrainerAnalyticsPage()),
    );
  }

  void _testDatabaseConnection(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const TestWorkoutCreationPage()),
    );
  }

  void _viewAllClients(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const TrainerUsersPage()));
  }
}
