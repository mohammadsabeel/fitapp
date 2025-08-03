import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/workouts/presentation/pages/workout_library_page.dart';
import '../../features/workouts/presentation/pages/workout_detail_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/progress/presentation/pages/progress_page.dart';
import '../../features/progress/presentation/pages/daily_checkin_page.dart';
import '../../features/messaging/presentation/pages/messaging_page.dart';
import '../../features/messaging/presentation/pages/messages_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/trainer/presentation/pages/trainer_dashboard_page.dart';

// Router provider
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/role-selection',
    routes: [
      // Authentication Routes
      GoRoute(
        path: '/role-selection',
        name: 'role-selection',
        builder: (context, state) => const RoleSelectionPage(),
      ),
      GoRoute(
        path: '/login/:role',
        name: 'login',
        builder: (context, state) {
          final role = state.pathParameters['role']!;
          return LoginPage(role: role);
        },
      ),
      GoRoute(
        path: '/register/:role',
        name: 'register',
        builder: (context, state) {
          final role = state.pathParameters['role']!;
          return RegisterPage(role: role);
        },
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),

      // Main App Routes
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomePage(),
        routes: [
          // Trainee Routes
          GoRoute(
            path: 'workouts',
            name: 'workouts',
            builder: (context, state) => const WorkoutLibraryPage(),
            routes: [
              GoRoute(
                path: ':workoutId',
                name: 'workout-detail',
                builder: (context, state) {
                  final workoutId = state.pathParameters['workoutId']!;
                  return WorkoutDetailPage(workoutId: workoutId);
                },
              ),
            ],
          ),
          GoRoute(
            path: 'progress',
            name: 'progress',
            builder: (context, state) => const ProgressPage(),
          ),
          GoRoute(
            path: 'messages',
            name: 'messages',
            builder: (context, state) => const MessagesPage(),
          ),
          GoRoute(
            path: 'profile',
            name: 'profile',
            builder: (context, state) => const ProfilePage(),
          ),

          // Trainer Routes
          GoRoute(
            path: 'trainer-dashboard',
            name: 'trainer-dashboard',
            builder: (context, state) => const TrainerDashboardPage(),
          ),

          // Admin Routes
          GoRoute(
            path: 'admin-dashboard',
            name: 'admin-dashboard',
            builder: (context, state) => const AdminDashboardPage(),
          ),
        ],
      ),

      // Standalone feature routes
      GoRoute(
        path: '/workouts',
        name: 'workouts-standalone',
        builder: (context, state) => const WorkoutLibraryPage(),
      ),
      GoRoute(
        path: '/daily-checkin',
        name: 'daily-checkin',
        builder: (context, state) => const DailyCheckInPage(),
      ),
      GoRoute(
        path: '/messages',
        name: 'messages-standalone',
        builder: (context, state) => const MessagingPage(),
      ),
      GoRoute(
        path: '/progress',
        name: 'progress-standalone',
        builder: (context, state) => const ProgressPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.error.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/role-selection'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});
