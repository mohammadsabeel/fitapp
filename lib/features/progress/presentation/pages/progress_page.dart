import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/services/progress_service.dart';
import '../../data/models/progress_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Tracking'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle),
            onPressed: () => context.push('/daily-checkin'),
            tooltip: 'Daily Check-in',
          ),
        ],
      ),
      body: authState.when(
        data: (state) {
          if (state.user == null) {
            return const Center(child: Text('Please log in to continue'));
          }

          final userStatsAsync = ref.watch(userStatsProvider(state.user!.id));
          final checkInsAsync = ref.watch(userCheckInsProvider(state.user!.id));
          final weeklyProgressAsync = ref.watch(
            weeklyProgressProvider(state.user!.id),
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 24),

                // Stats Overview
                Text(
                  'Overview',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                userStatsAsync.when(
                  data: (stats) => _buildStatsCards(context, stats),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Text('Error loading stats: $error'),
                ),

                const SizedBox(height: 24),

                // Weekly Progress
                Text(
                  'This Week',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                weeklyProgressAsync.when(
                  data: (weeklyData) =>
                      _buildWeeklyProgress(context, weeklyData),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) =>
                      Text('Error loading weekly progress: $error'),
                ),

                const SizedBox(height: 24),

                // Recent Check-ins
                Text(
                  'Recent Check-ins',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                checkInsAsync.when(
                  data: (checkIns) => _buildRecentCheckIns(context, checkIns),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) =>
                      Text('Error loading check-ins: $error'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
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
          const Icon(Icons.trending_up, size: 48, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            'Your Fitness Journey',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Track your progress and stay motivated',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, ProgressStatsModel stats) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            'Total Workouts',
            stats.totalWorkouts.toString(),
            Icons.fitness_center,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'Current Streak',
            '${stats.currentStreak} days',
            Icons.local_fire_department,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyProgress(
    BuildContext context,
    Map<String, dynamic> weeklyData,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWeeklyItem(
                  'Check-ins',
                  weeklyData['checkIns'].toString(),
                  Icons.check_circle,
                ),
                _buildWeeklyItem(
                  'Workouts',
                  weeklyData['workouts'].toString(),
                  Icons.fitness_center,
                ),
                _buildWeeklyItem(
                  'Minutes',
                  weeklyData['totalMinutes'].toString(),
                  Icons.timer,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWeeklyItem(
                  'Mood',
                  weeklyData['averageMood'].toString().capitalize(),
                  Icons.sentiment_satisfied,
                ),
                _buildWeeklyItem(
                  'Energy',
                  '${weeklyData['averageEnergy'].toStringAsFixed(1)}/10',
                  Icons.battery_charging_full,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyItem(String label, String value, IconData icon) {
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

  Widget _buildRecentCheckIns(
    BuildContext context,
    List<CheckInModel> checkIns,
  ) {
    if (checkIns.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No check-ins yet',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Text(
                'Start your daily check-ins to track your progress',
                style: TextStyle(color: Colors.grey[500]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.push('/daily-checkin'),
                child: const Text('Start Daily Check-in'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: checkIns
          .take(5)
          .map((checkIn) => _buildCheckInTile(checkIn))
          .toList(),
    );
  }

  Widget _buildCheckInTile(CheckInModel checkIn) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: _getMoodIcon(checkIn.mood),
        title: Text(_formatDate(checkIn.date)),
        subtitle: Text(
          'Energy: ${checkIn.energyLevel}/10 • Sleep: ${checkIn.sleepHours}h',
        ),
        trailing: checkIn.weight != null
            ? Text('${checkIn.weight!.toStringAsFixed(1)} kg')
            : null,
      ),
    );
  }

  Widget _getMoodIcon(String mood) {
    IconData icon;
    Color color;

    switch (mood) {
      case 'happy':
        icon = Icons.sentiment_very_satisfied;
        color = Colors.green;
        break;
      case 'motivated':
        icon = Icons.fitness_center;
        color = Colors.blue;
        break;
      case 'neutral':
        icon = Icons.sentiment_neutral;
        color = Colors.orange;
        break;
      case 'tired':
        icon = Icons.sentiment_dissatisfied;
        color = Colors.red;
        break;
      case 'stressed':
        icon = Icons.sentiment_very_dissatisfied;
        color = Colors.purple;
        break;
      default:
        icon = Icons.sentiment_neutral;
        color = Colors.grey;
    }

    return CircleAvatar(
      backgroundColor: color.withValues(alpha: 0.1),
      child: Icon(icon, color: color),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkInDate = DateTime(date.year, date.month, date.day);

    if (checkInDate == today) {
      return 'Today';
    } else if (checkInDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

extension StringCapitalize on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}
