import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:football_tactics/presentation/providers/providers.dart';
import 'package:football_tactics/data/models/models.dart';

class CoachDashboard extends ConsumerStatefulWidget {
  const CoachDashboard({super.key});
  @override
  ConsumerState<CoachDashboard> createState() => _CoachDashboardState();
}

class _CoachDashboardState extends ConsumerState<CoachDashboard> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<String> _banners = [
    'https://images.unsplash.com/photo-1459865264687-595d652de67e?w=800&q=80',
    'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800&q=80',
    'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=800&q=80',
    'https://images.unsplash.com/photo-1551958219-acbc595d9474?w=800&q=80',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.valueOrNull;
    final sessionsAsync = user != null
        ? ref.watch(sessionsByCoachProvider(user.id))
        : const AsyncValue<List<SessionModel>>.loading();
    final players = ref.watch(allPlayersProvider);
    final teams = ref.watch(teamsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: CustomScrollView(
        slivers: [
          // ── Hero Banner ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 280,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemCount: _banners.length,
                    itemBuilder: (context, i) => Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(_banners[i], fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1B5E20))),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.black.withOpacity(0.3), Colors.black.withOpacity(0.85)],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Top bar
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.blue.withOpacity(0.3),
                              border: Border.all(color: Colors.blue.withOpacity(0.5)),
                            ),
                            child: const Icon(Icons.sports_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(user?.name ?? 'Coach', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                              const Text('Head Coach', style: TextStyle(color: Colors.white54, fontSize: 11)),
                            ],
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
                    ),
                  ),

                  // TACTIX title
                  const Positioned(left: 16, bottom: 56,
                    child: Text('TACTIX', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 5))),
                  const Positioned(left: 16, bottom: 38,
                    child: Text('Real-time tactical control', style: TextStyle(color: Colors.white60, fontSize: 11))),

                  // Page dots
                  Positioned(
                    bottom: 12, right: 16,
                    child: Row(
                      children: List.generate(_banners.length, (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(left: 4),
                        width: _currentPage == i ? 20 : 6, height: 6,
                        decoration: BoxDecoration(
                          color: _currentPage == i ? Colors.white : Colors.white38,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      )),
                    ),
                  ),

                  // Start Session button
                  Positioned(
                    bottom: 26, left: 0, right: 0,
                    child: Center(
                      child: ElevatedButton(
                        onPressed: () => _showCreateSessionDialog(context, user?.id ?? ''),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text('Start Session', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 15)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Stats ────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: sessionsAsync.when(
              data: (sessions) {
                final live = sessions.where((s) => s.status == 'live').length;
                final upcoming = sessions.where((s) => s.status == 'upcoming').length;
                final done = sessions.where((s) => s.status == 'completed').length;
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    _StatBox(value: '$live', label: 'Live', color: Colors.red.shade700),
                    const SizedBox(width: 10),
                    _StatBox(value: '$upcoming', label: 'Upcoming', color: const Color(0xFF1A5FA8)),
                    const SizedBox(width: 10),
                    _StatBox(value: '$done', label: 'Done', color: const Color(0xFF1A3A1A)),
                  ]),
                );
              },
              loading: () => const SizedBox(height: 80),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          // ── Quick Actions ────────────────────────────────────────────────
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
              child: Column(children: [
                Row(children: [
                  Expanded(child: _GradientActionCard(
                    label: 'New Session', icon: Icons.add_circle_outline, bgIcon: Icons.sports_soccer_outlined,
                    gradientColors: const [Color(0xFF8B6914), Color(0xFFCBAF72)],
                    onTap: () => _showCreateSessionDialog(context, user?.id ?? ''),
                  ).animate().slideX(begin: -0.2, duration: 350.ms).fade()),
                  const SizedBox(width: 10),
                  Expanded(child: _GradientActionCard(
                    label: 'My Sessions', icon: Icons.list_alt_rounded, bgIcon: Icons.assignment_rounded,
                    gradientColors: const [Color(0xFF1A5FA8), Color(0xFF4A90D9)],
                    onTap: () => context.go('/coach/sessions'),
                  ).animate(delay: 60.ms).slideX(begin: 0.2, duration: 350.ms).fade()),
                ]),
                const SizedBox(height: 10),

              ]),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // ── Sessions ────────────────────────────────────────────────────
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Your Sessions', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          sessionsAsync.when(
            data: (sessions) {
              if (sessions.isEmpty) {
                return SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(children: [
                        const Icon(Icons.sports_soccer, size: 48, color: Colors.white24),
                        const SizedBox(height: 12),
                        const Text('No sessions yet', style: TextStyle(color: Colors.white38)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _showCreateSessionDialog(context, user?.id ?? ''),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                          child: const Text('Create First Session', style: TextStyle(color: Colors.white)),
                        ),
                      ]),
                    ),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: _SessionCard(
                      session: sessions[i],
                      onTap: () => context.go('/coach/sessions/${sessions[i].id}'),
                    ).animate(delay: Duration(milliseconds: i * 60)).slideY(begin: 0.2).fade(),
                  ),
                  childCount: sessions.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32)))),
            error: (e, _) => SliverToBoxAdapter(child: Text('Error: $e')),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  void _showCreateSessionDialog(BuildContext context, String coachId) {
    final titleCtrl = TextEditingController();
    String formation = '4-3-3';
    String? teamId;
    final teamsAsync = ref.read(teamsProvider);
    final teams = teamsAsync.valueOrNull ?? [];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: const Color(0xFF0D1F3C),
          title: const Text('New Session', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                controller: titleCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Session Title',
                  labelStyle: const TextStyle(color: Colors.white54),
                  filled: true, fillColor: Colors.white10,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 14),
              if (teams.isEmpty)
                const Text('No teams available. Create a team first.', style: TextStyle(color: Colors.orange, fontSize: 12))
              else
                DropdownButtonFormField<String>(
                  value: teamId,
                  dropdownColor: const Color(0xFF0D1F3C),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Team',
                    labelStyle: const TextStyle(color: Colors.white54),
                    filled: true, fillColor: Colors.white10,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                  items: teams.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
                  onChanged: (v) => setS(() => teamId = v),
                ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: formation,
                dropdownColor: const Color(0xFF0D1F3C),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Formation',
                  labelStyle: const TextStyle(color: Colors.white54),
                  filled: true, fillColor: Colors.white10,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
                items: ['4-3-3','4-4-2','4-2-3-1','3-5-2','5-3-2']
                    .map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                onChanged: (v) => setS(() => formation = v!),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || teamId == null) return;
                await ref.read(firestoreServiceProvider).createSession(
                  title: titleCtrl.text.trim(),
                  coachId: coachId,
                  teamId: teamId!,
                  formation: formation,
                  scheduledAt: DateTime.now(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Create', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value, label;
  final Color color;
  const _StatBox({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ]),
    ),
  );
}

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
      height: 110,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradientColors),
      ),
      child: Stack(children: [
        Positioned(right: -8, bottom: -8, child: Icon(bgIcon, size: 85, color: Colors.white.withOpacity(0.12))),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: Colors.white, size: 24),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          ]),
        ),
      ]),
    ),
  );
}

class _SessionCard extends StatelessWidget {
  final SessionModel session;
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isLive ? Colors.red.withOpacity(0.5) : const Color(0xFF1A3A5C), width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(fit: StackFit.expand, children: [
          Image.network(_imgs[session.title.length % 4], fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1B5E20))),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight, end: Alignment.centerLeft,
                colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.75)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
              Text(session.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text('${DateFormat('EEE, MMM d • HH:mm').format(session.scheduledAt)}  •  ${session.formation}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ]),
          ),
          Positioned(
            top: 12, right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black45, borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.people_outline, color: Colors.white70, size: 12),
                const SizedBox(width: 4),
                Text('${session.playerIds.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
