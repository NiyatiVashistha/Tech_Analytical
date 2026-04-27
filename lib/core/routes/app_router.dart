import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/enums.dart';
import '../widgets/responsive_shell.dart';
import '../hod/dashboard_screen.dart';

// Provides the GoRouter
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/hod/dashboard',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const Scaffold(body: Center(child: Text("Login Screen"))),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return ResponsiveShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/hod/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(child: HODDashboardScreen()),
          ),
          GoRoute(
            path: '/hod/students',
            pageBuilder: (context, state) => const NoTransitionPage(child: Center(child: Text("Students Module"))),
          ),
          GoRoute(
            path: '/hod/events',
            pageBuilder: (context, state) => const NoTransitionPage(child: Center(child: Text("Events Module"))),
          ),
        ],
      )
    ],
  );
});
