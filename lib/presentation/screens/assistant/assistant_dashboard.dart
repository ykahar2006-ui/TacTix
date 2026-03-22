import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:football_tactics/presentation/providers/providers.dart';
import 'package:football_tactics/core/theme/app_theme.dart';
import 'package:football_tactics/data/models/models.dart';

class AssistantDashboard extends ConsumerWidget {
  const AssistantDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final sessionsAsync = ref.watch(allSessionsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=800&q=80',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppTheme.pitchGreen),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withOpacity(0.3), Colors.black.withOpacity(0.85)],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.pitchGreenLight.withOpacity(0.3),
                                  border: Border.all(color: AppTheme.pitchGreenLight.withOpacity(0.5)),
                                ),
                                child: const Icon(Icons.support_agent, color: Colors.white, size: 20),
                              ),
                              const SizedBox(width: 10),
                              userAsync.when(
                                data: (u) => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(u?.name ?? 'Assistant', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                                    const Text('Assistant', style: TextStyle(color: Colors.white54, fontSize: 11)),
                                  ],
                                ),
                                loading: () => const SizedBox.shrink(),
                                error: (_, __) => const SizedBox.shrink(),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 20),
                                onPressed: () async {
                                  await ref.read(authServiceProvider).signOut();
                                  if (context.mounted) context.go('/login');
                                },
                              ),
                            ],
                          ),
                          const Spacer(),
                          const Text('TACTIX', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 5)),
                          const Text('View-only tactical access', style: TextStyle(color: Colors.white54, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.pitchGreenLight.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.pitchGreenLight.withOpacity(0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.visibility_outlined, color: AppTheme.pitchGreenLight, size: 16),
                  SizedBox(width: 8),
                  Expanded(child: Text('You can view sessions and move players on the tactical board.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12))),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('All Sessions', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),

          sessionsAsync.when(
            data: (sessions) {
              if (sessions.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No sessions available', style: TextStyle(color: AppTheme.textSecondary)))),
                );
              }
              final imgs = [
                'https://images.unsplash.com/photo-1459865264687-595d652de67e?w=400&q=60',
                'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=400&q=60',
                'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=400&q=60',
                'https://images.unsplash.com/photo-1551958219-acbc595d9474?w=400&q=60',
              ];
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final s = sessions[i];
                    final isLive = s.status == 'live';
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      child: GestureDetector(
                        onTap: () => context.go('/assistant/sessions/${s.id}'),
                        child: Container(
                          height: 90,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: isLive ? AppTheme.accentRed.withOpacity(0.4) : Colors.white10),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(imgs[s.title.length % 4], fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(color: AppTheme.pitchGreen)),
                              Container(color: Colors.black.withOpacity(0.6)),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(s.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                          const SizedBox(height: 3),
                                          Text('${s.formation}  •  ${DateFormat('MMM d, HH:mm').format(s.scheduledAt)}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isLive ? AppTheme.accentRed : Colors.white10,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(s.status.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate(delay: Duration(milliseconds: i * 50)).slideX(begin: 0.2).fade(),
                    );
                  },
                  childCount: sessions.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator(color: AppTheme.pitchGreenLight))),
            error: (e, _) => SliverToBoxAdapter(child: Text('Error: $e')),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
