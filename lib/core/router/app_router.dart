import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';
import '../../features/authentication/presentation/screens/profile_screen.dart';
import '../../features/authentication/presentation/providers/auth_provider.dart';

import '../../features/jobs/presentation/screens/jobs_screen.dart';
import '../../features/jobs/presentation/screens/job_create_screen.dart';
import '../../features/jobs/presentation/screens/job_detail_screen.dart';
import '../../features/jobs/domain/models/job_model.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/reporting/presentation/screens/report_screen.dart';
import '../../features/reporting/presentation/screens/admin_panel_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final isAuthenticated = authState.value != null;
      
      if (isLoading) return null;

      final isGoingToLogin = state.matchedLocation == '/login';
      final isGoingToRegister = state.matchedLocation == '/register';

      if (!isAuthenticated && !isGoingToLogin && !isGoingToRegister) {
        return '/login';
      }

      if (isAuthenticated) {
        final user = authState.value!;
        if (user.isAdmin) {
          if (state.matchedLocation != '/admin') return '/admin';
        } else {
          if (state.matchedLocation == '/admin' || isGoingToLogin || isGoingToRegister) {
            return '/jobs';
          }
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminPanelScreen(),
      ),
      GoRoute(
        path: '/jobs',
        builder: (context, state) => const JobsScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const JobCreateScreen(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final jobId = state.pathParameters['id']!;
              return JobDetailScreen(jobId: jobId);
            },
            routes: [
              GoRoute(
                path: 'chat',
                builder: (context, state) => ChatScreen(jobId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'report',
                builder: (context, state) => ReportScreen(targetId: state.pathParameters['id']!),
              ),
            ]
          ),
        ]
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
});
