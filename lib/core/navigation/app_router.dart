import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../features/jobs/presentation/pages/job_board_page.dart';
import '../../../features/jobs/presentation/pages/job_create_page.dart';
import '../../../features/jobs/presentation/pages/job_detail_page.dart';
import '../../../features/jobs/presentation/pages/job_preferences_page.dart';
import '../../../features/jobs/presentation/pages/applicants_page.dart';
import '../../../features/jobs/presentation/pages/created_job_detail_page.dart';

import '../../../features/auth/presentation/pages/login_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/jobs',
      builder: (context, state) => const JobBoardPage(),
      routes: [
        GoRoute(
          path: 'create',
          builder: (context, state) => Scaffold(
            appBar: AppBar(title: const Text("Post a Job")),
            body: const JobCreatePage(),
          ),
        ),
        GoRoute(
          path: 'preferences',
          builder: (context, state) => const JobPreferencesPage(),
        ),
        GoRoute(
          path: 'detail/:jobId',
          builder: (context, state) {
            final jobId = state.pathParameters['jobId']!;
            final isSaved = state.extra as bool?;
            return JobDetailPage(jobId: jobId, isSaved: isSaved);
          },
        ),
        GoRoute(
          path: 'created-detail/:jobId',
          builder: (context, state) {
            final jobId = state.pathParameters['jobId']!;
            return CreatedJobDetailPage(jobId: jobId);
          },
        ),
        GoRoute(
          path: 'applicants/:jobId',
          builder: (context, state) {
            final jobId = state.pathParameters['jobId']!;
            return ApplicantsPage(jobId: jobId);
          },
        ),
      ],
    ),
  ],
);
