import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:football_tactics/presentation/providers/providers.dart';
import 'package:football_tactics/presentation/widgets/common/app_button.dart';
import 'package:football_tactics/data/models/models.dart';
import 'package:football_tactics/core/theme/app_theme.dart';

class SessionsListScreen extends ConsumerWidget {
  const SessionsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.valueOrNull;

    // Choose which sessions stream based on role
    final sessionsAsync = user?.isCoach == true
        ? ref.watch(sessionsByCoachProvider(user!.id))
        : ref.watch(allSessionsProvider);

    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sessions'),
        actions: [
          if (isAdmin)
            TextButton.icon(
              onPressed: () => context.go('/admin/sessions/create'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New'),
              style: TextButton.styleFrom(foregroundColor: AppTheme.accentGold),
            ),
        ],
      ),
      body: sessionsAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.sports_soccer, size: 72, color: AppTheme.textMuted),
                  const SizedBox(height: 16),
                  Text(
                    user?.isCoach == true ? 'No sessions assigned to you yet.' : 'No sessions yet.',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 15),
                    textAlign: TextAlign.center,
                  ),
                  if (isAdmin) ...[
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Create First Session',
                      icon: Icons.add,
                      onPressed: () => context.go('/admin/sessions/create'),
                      width: 220,
                    ),
                  ],
                ],
              ),
            );
          }

          // Group by status
          final live = sessions.where((s) => s.status == 'live').toList();
          final upcoming = sessions.where((s) => s.status == 'upcoming').toList();
          final completed = sessions.where((s) => s.status == 'completed').toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (live.isNotEmpty) ...[
                _SectionLabel(label: '🔴 Live', count: live.length),
                const SizedBox(height: 8),
                ...live.asMap().entries.map((e) => _SessionCard(
                  session: e.value,
                  user: user,
                  onTap: () => _openSession(context, user, e.value.id),
                ).animate(delay: Duration(milliseconds: e.key * 50)).slideX(begin: 0.2).fade()),
                const SizedBox(height: 20),
              ],
              if (upcoming.isNotEmpty) ...[
                _SectionLabel(label: 'Upcoming', count: upcoming.length),
                const SizedBox(height: 8),
                ...upcoming.asMap().entries.map((e) => _SessionCard(
                  session: e.value,
                  user: user,
                  onTap: () => _openSession(context, user, e.value.id),
                ).animate(delay: Duration(milliseconds: e.key * 50 + 100)).slideX(begin: 0.2).fade()),
                const SizedBox(height: 20),
              ],
              if (completed.isNotEmpty) ...[
                _SectionLabel(label: 'Completed', count: completed.length),
                const SizedBox(height: 8),
                ...completed.asMap().entries.map((e) => _SessionCard(
                  session: e.value,
                  user: user,
                  onTap: () => _openSession(context, user, e.value.id),
                ).animate(delay: Duration(milliseconds: e.key * 50 + 200)).slideX(begin: 0.2).fade()),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.accentGold)),
        error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppTheme.accentRed))),
      ),
    );
  }

  void _openSession(BuildContext context, dynamic user, String sessionId) {
    final prefix = switch (user?.role) {
      'admin' => '/admin',
      'coach' => '/coach',
      'assistant' => '/assistant',
      _ => '/admin',
    };
    context.go('$prefix/sessions/$sessionId');
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final int count;

  const _SectionLabel({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppTheme.bgSurface,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$count',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _SessionCard extends StatelessWidget {
  final SessionModel session;
  final dynamic user;
  final VoidCallback onTap;

  const _SessionCard({required this.session, required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLive = session.status == 'live';
    final isCompleted = session.status == 'completed';

    final statusColor = isLive
        ? AppTheme.accentRed
        : isCompleted
            ? AppTheme.textMuted
            : AppTheme.accentBlue;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isLive ? AppTheme.accentRed.withOpacity(0.4) : AppTheme.borderColor,
            width: isLive ? 1.5 : 1,
          ),
          boxShadow: isLive
              ? [BoxShadow(color: AppTheme.accentRed.withOpacity(0.15), blurRadius: 16)]
              : [],
        ),
        child: Column(
          children: [
            // Top section
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Pitch icon
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.pitchGreen,
                          AppTheme.pitchGreenLight,
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.sports_soccer, color: Colors.white, size: 20),
                        Text(
                          session.formation,
                          style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.people_outline, size: 13, color: AppTheme.textMuted),
                            const SizedBox(width: 4),
                            Text(
                              '${session.playerIds.length} players',
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isLive) ...[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.accentRed,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          session.status.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bottom bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded, size: 13, color: AppTheme.textMuted),
                  const SizedBox(width: 5),
                  Text(
                    DateFormat('EEE, MMM d • HH:mm').format(session.scheduledAt),
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                  ),
                  const Spacer(),
                  const Text(
                    'Open Board',
                    style: TextStyle(
                      color: AppTheme.accentGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded, size: 14, color: AppTheme.accentGold),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
