import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:football_tactics/presentation/providers/providers.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final sessions = ref.watch(allSessionsProvider);
    final players = ref.watch(allPlayersProvider);
    final teams = ref.watch(teamsProvider);
    final user = userAsync.valueOrNull;

    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0D1F3C), Color(0xFF0A1628)],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFCBAF72).withOpacity(0.15),
                              border: Border.all(color: const Color(0xFFCBAF72).withOpacity(0.4), width: 1.5),
                            ),
                            child: const Icon(Icons.admin_panel_settings, color: Color(0xFFCBAF72), size: 22),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user?.name ?? 'Admin User', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                              const Text('Administrator', style: TextStyle(color: Colors.white38, fontSize: 11)),
                            ],
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.logout_rounded, color: Colors.white38, size: 22),
                            onPressed: () async {
                              await ref.read(authServiceProvider).signOut();
                              if (context.mounted) context.go('/login');
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text('TACTIX', style: TextStyle(
                        fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFFCBAF72),
                        letterSpacing: 3,
                      )),
                      const Text('Admin Control Center', style: TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Stats ─────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Row(
                children: [
                  _StatBox(value: sessions.maybeWhen(data: (l) => '${l.length}', orElse: () => '0'),
                      label: 'Sessions', icon: Icons.sports_soccer, color: const Color(0xFFCBAF72))
                      .animate().scale(duration: 400.ms).fade(),
                  const SizedBox(width: 10),
                  _StatBox(value: players.maybeWhen(data: (l) => '${l.length}', orElse: () => '0'),
                      label: 'Players', icon: Icons.people_rounded, color: const Color(0xFF4A90D9))
                      .animate(delay: 80.ms).scale(duration: 400.ms).fade(),
                  const SizedBox(width: 10),
                  _StatBox(value: teams.maybeWhen(data: (l) => '${l.length}', orElse: () => '0'),
                      label: 'Teams', icon: Icons.shield_outlined, color: const Color(0xFF4A90D9))
                      .animate(delay: 160.ms).scale(duration: 400.ms).fade(),
                ],
              ),
            ),
          ),

          // ── Quick Actions ─────────────────────────────────────────────────
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Quick Actions', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Row 1
                  Row(
                    children: [
                      Expanded(
                        child: _GradientActionCard(
                          label: 'New Session',
                          icon: Icons.add_circle_outline,
                          bgIcon: Icons.add_circle,
                          gradientColors: const [Color(0xFF8B6914), Color(0xFFCBAF72)],
                          onTap: () => context.go('/admin/sessions/create'),
                        ).animate().slideX(begin: -0.2, duration: 350.ms).fade(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _GradientActionCard(
                          label: 'Players',
                          icon: Icons.person_add_rounded,
                          bgIcon: Icons.people_rounded,
                          gradientColors: const [Color(0xFF1A5FA8), Color(0xFF4A90D9)],
                          onTap: () => context.go('/admin/players'),
                        ).animate(delay: 60.ms).slideX(begin: 0.2, duration: 350.ms).fade(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Row 2
                  Row(
                    children: [
                      Expanded(
                        child: _GradientActionCard(
                          label: 'Teams',
                          icon: Icons.shield_outlined,
                          bgIcon: Icons.shield,
                          gradientColors: const [Color(0xFF1A6B2A), Color(0xFF2E9E40)],
                          onTap: () => context.go('/admin/teams'),
                        ).animate(delay: 120.ms).slideX(begin: -0.2, duration: 350.ms).fade(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _GradientActionCard(
                          label: 'Sessions',
                          icon: Icons.list_alt_rounded,
                          bgIcon: Icons.assignment_rounded,
                          gradientColors: const [Color(0xFF8B3A0F), Color(0xFFD4622A)],
                          onTap: () => context.go('/admin/sessions'),
                        ).animate(delay: 180.ms).slideX(begin: 0.2, duration: 350.ms).fade(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // ── Recent Sessions ────────────────────────────────────────────────
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Recent Sessions', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          sessions.when(
            data: (list) => SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: _SessionCard(
                    session: list[i],
                    onTap: () => context.go('/admin/sessions/${list[i].id}'),
                  ).animate(delay: Duration(milliseconds: i * 60)).slideY(begin: 0.2).fade(),
                ),
                childCount: list.take(5).length,
              ),
            ),
            loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator(color: Color(0xFFCBAF72)))),
            error: (e, _) => SliverToBoxAdapter(child: Text('Error: $e')),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ─── Stat Box ─────────────────────────────────────────────────────────────────
class _StatBox extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _StatBox({required this.value, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1F3C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.35), width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.w800, height: 1)),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 0.5)),
      ]),
    ),
  );
}

// ─── Gradient Action Card ─────────────────────────────────────────────────────
class _GradientActionCard extends StatelessWidget {
  final String label;
  final IconData icon, bgIcon;
  final List<Color> gradientColors;
  final VoidCallback onTap;
  const _GradientActionCard({required this.label, required this.icon, required this.bgIcon, required this.gradientColors, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: Stack(children: [
        // Big background icon
        Positioned(
          right: -8, bottom: -8,
          child: Icon(bgIcon, size: 90, color: Colors.white.withOpacity(0.12)),
        ),
        // Content
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ]),
    ),
  );
}

// ─── Session Card ─────────────────────────────────────────────────────────────
class _SessionCard extends StatelessWidget {
  final dynamic session;
  final VoidCallback onTap;
  const _SessionCard({required this.session, required this.onTap});

  static const _imgs = [
    'https://images.unsplash.com/photo-1459865264687-595d652de67e?w=400&q=60',
    'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=400&q=60',
    'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=400&q=60',
    'https://images.unsplash.com/photo-1551958219-acbc595d9474?w=400&q=60',
  ];

  @override
  Widget build(BuildContext context) {
    final isLive = session.status == 'live';
    final imgIdx = session.title.toString().length % 4;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 86,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isLive ? Colors.red.withOpacity(0.5) : const Color(0xFF1A3A5C),
            width: 1.5,
          ),
          color: const Color(0xFF0D1F3C),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(fit: StackFit.expand, children: [
          // Pitch/stadium image on right side
          Positioned(
            right: 0, top: 0, bottom: 0, width: 160,
            child: Image.network(
              _imgs[imgIdx], fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)]),
                ),
              ),
            ),
          ),
          // Gradient overlay
          Positioned(
            right: 0, top: 0, bottom: 0, width: 200,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0D1F3C), Colors.transparent],
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        session.title.toString(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${session.formation}  •  ${DateFormat('MMM d, HH:mm').format(session.scheduledAt)}',
                        style: const TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isLive ? Colors.red : const Color(0xFF1A3A5C),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isLive ? Colors.red : const Color(0xFF2A5A8C)),
                  ),
                  child: Text(
                    session.status.toString().toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
