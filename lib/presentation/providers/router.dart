import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:football_tactics/presentation/providers/providers.dart';
import 'package:football_tactics/presentation/screens/auth/login_screen.dart';
import 'package:football_tactics/presentation/screens/admin/admin_dashboard.dart';
import 'package:football_tactics/presentation/screens/admin/players_screen.dart';
import 'package:football_tactics/presentation/screens/admin/teams_screen.dart';
import 'package:football_tactics/presentation/screens/admin/create_session_screen.dart';
import 'package:football_tactics/presentation/screens/coach/coach_dashboard.dart';
import 'package:football_tactics/presentation/screens/assistant/assistant_dashboard.dart';
import 'package:football_tactics/presentation/screens/shared/session_detail_screen.dart';
import 'package:football_tactics/presentation/screens/shared/sessions_list_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final userState = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isLoginPage = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoginPage) return '/login';
      if (isLoggedIn && isLoginPage) {
        final user = userState.valueOrNull;
        if (user == null) return null;
        return switch (user.role) {
          'admin' => '/admin',
          'coach' => '/coach',
          'assistant' => '/assistant',
          _ => '/login',
        };
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),

      // Admin routes
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminDashboard(),
        routes: [
          GoRoute(
            path: 'players',
            builder: (_, __) => const PlayersScreen(),
          ),
          GoRoute(
            path: 'teams',
            builder: (_, __) => const TeamsScreen(),
          ),
          GoRoute(
            path: 'sessions',
            builder: (_, __) => const SessionsListScreen(),
          ),
          GoRoute(
            path: 'sessions/create',
            builder: (_, __) => const CreateSessionScreen(),
          ),
          GoRoute(
            path: 'sessions/:id',
            builder: (ctx, state) => SessionDetailScreen(
              sessionId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),

      // Coach routes
      GoRoute(
        path: '/coach',
        builder: (_, __) => const CoachDashboard(),
        routes: [
          GoRoute(
            path: 'sessions',
            builder: (_, __) => const SessionsListScreen(),
          ),
          GoRoute(
            path: 'sessions/:id',
            builder: (ctx, state) => SessionDetailScreen(
              sessionId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),

      // Assistant routes
      GoRoute(
        path: '/assistant',
        builder: (_, __) => const AssistantDashboard(),
        routes: [
          GoRoute(
            path: 'sessions',
            builder: (_, __) => const SessionsListScreen(),
          ),
          GoRoute(
            path: 'sessions/:id',
            builder: (ctx, state) => SessionDetailScreen(
              sessionId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});
