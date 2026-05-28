import 'package:airman_toga_assessment/features/auth/presentation/login_screen.dart';
import 'package:airman_toga_assessment/features/dashboard/presentation/dashboard_screen.dart';
import 'package:airman_toga_assessment/features/logbook/presentation/logbook_screen.dart';
import 'package:airman_toga_assessment/features/notes/presentation/notes_screen.dart';
import 'package:airman_toga_assessment/features/study/presentation/study_subjects_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_routes.dart';
import '../../features/auth/providers/auth_provider.dart';

import '../../features/study/presentation/screens/subject_detail_screen.dart';

import '../../features/notifications/presentation/screens/notifications_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) {
      final isLoggedIn = authState.isLoggedIn;
      final isLoginRoute = state.matchedLocation == AppRoutes.login;

      if (!isLoggedIn && !isLoginRoute) return AppRoutes.login;
      if (isLoggedIn && isLoginRoute) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.studySubjects,
        builder: (context, state) => const StudySubjectsScreen(),
      ),
      GoRoute(
        path: AppRoutes.subjectDetail,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return SubjectDetailScreen(subjectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.notes,
        builder: (context, state) => const NotesScreen(),
      ),
      GoRoute(
        path: AppRoutes.logbook,
        builder: (context, state) => const LogbookScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Route not found: ${state.uri}'),
      ),
    ),
  );
});