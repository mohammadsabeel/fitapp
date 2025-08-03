import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TrainerAnalyticsPage extends ConsumerWidget {
  const TrainerAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trainer Analytics'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Cards
            _buildOverviewSection(context),
            const SizedBox(height: 24),

            // Client Progress
            _buildSectionTitle(context, 'Client Progress'),
            const SizedBox(height: 16),
            _buildClientProgressChart(context),
            const SizedBox(height: 24),

            // Workout Performance
            _buildSectionTitle(context, 'Workout Performance'),
            const SizedBox(height: 16),
            _buildWorkoutPerformanceSection(context),
            const SizedBox(height: 24),

            // Engagement Metrics
            _buildSectionTitle(context, 'Engagement Metrics'),
            const SizedBox(height: 16),
            _buildEngagementMetrics(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
      ),
    );
  }

  Widget _buildOverviewSection(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _buildMetricCard(
          context,
          'Total Trainees',
          '12',
          Icons.people,
          Colors.blue,
          '+2 this month',
        ),
        _buildMetricCard(
          context,
          'Avg Progress',
          '87%',
          Icons.trending_up,
          Colors.green,
          '+5% vs last month',
        ),
        _buildMetricCard(
          context,
          'Workouts Created',
          '24',
          Icons.fitness_center,
          Colors.orange,
          '8 this month',
        ),
        _buildMetricCard(
          context,
          'Client Rating',
          '4.8',
          Icons.star,
          Colors.purple,
          '⭐ Excellent',
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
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
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey[600], fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientProgressChart(BuildContext context) {
    final clients = [
      {'name': 'Sarah Johnson', 'progress': 85, 'trend': 'up'},
      {'name': 'Mike Chen', 'progress': 92, 'trend': 'up'},
      {'name': 'Emma Wilson', 'progress': 78, 'trend': 'stable'},
      {'name': 'David Brown', 'progress': 95, 'trend': 'up'},
      {'name': 'Lisa Garcia', 'progress': 68, 'trend': 'down'},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: clients.map((client) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.1),
                    child: Text(
                      client['name']!.toString()[0],
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          client['name']!.toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: (client['progress'] as int) / 100,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      Text(
                        '${client['progress']}%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Icon(
                        client['trend'] == 'up'
                            ? Icons.trending_up
                            : client['trend'] == 'down'
                            ? Icons.trending_down
                            : Icons.trending_flat,
                        size: 16,
                        color: client['trend'] == 'up'
                            ? Colors.green
                            : client['trend'] == 'down'
                            ? Colors.red
                            : Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildWorkoutPerformanceSection(BuildContext context) {
    final workouts = [
      {'name': 'HIIT Cardio Blast', 'completions': 28, 'rating': 4.9},
      {'name': 'Upper Body Strength', 'completions': 22, 'rating': 4.7},
      {'name': 'Core & Flexibility', 'completions': 19, 'rating': 4.8},
      {'name': 'Full Body Burn', 'completions': 16, 'rating': 4.6},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Top Performing Workouts',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(onPressed: () {}, child: const Text('View All')),
              ],
            ),
            const SizedBox(height: 16),
            ...workouts.map((workout) {
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.fitness_center,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                title: Text(workout['name']!.toString()),
                subtitle: Text('${workout['completions']} completions'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    Text(' ${workout['rating']}'),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementMetrics(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(
                    Icons.message,
                    size: 32,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '156',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Text('Messages Sent'),
                  const SizedBox(height: 4),
                  Text(
                    '↗ 12% vs last month',
                    style: TextStyle(color: Colors.green[600], fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 32,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '4.2h',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Text('Avg Response Time'),
                  const SizedBox(height: 4),
                  Text(
                    '↘ 15min faster',
                    style: TextStyle(color: Colors.green[600], fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
