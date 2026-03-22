import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:football_tactics/presentation/providers/providers.dart';
import 'package:football_tactics/presentation/widgets/tactical_board/tactical_board.dart';
import 'package:football_tactics/presentation/widgets/tactical_board/player_token.dart';
import 'package:football_tactics/data/models/models.dart';
import 'package:football_tactics/core/theme/app_theme.dart';
import 'package:football_tactics/core/constants/app_constants.dart';

// ─── Drawing Tool Enum ────────────────────────────────────────────────────────
enum DrawTool { select, arrow, line, dashedLine, zone, text, eraser }

// ─── Drawing Element ─────────────────────────────────────────────────────────
class DrawElement {
  final DrawTool tool;
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final bool filled;

  const DrawElement({
    required this.tool,
    required this.points,
    this.color = Colors.yellow,
    this.strokeWidth = 2.5,
    this.filled = false,
  });
}

class SessionDetailScreen extends ConsumerStatefulWidget {
  final String sessionId;
  const SessionDetailScreen({super.key, required this.sessionId});

  @override
  ConsumerState<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends ConsumerState<SessionDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Drawing state
  DrawTool _selectedTool = DrawTool.select;
  Color _selectedColor = Colors.yellow;
  List<DrawElement> _elements = [];
  List<Offset> _currentPoints = [];
  bool _isDrawing = false;

  final List<Color> _colorPalette = [
    Colors.yellow, Colors.white, Colors.red,
    Colors.blue, Colors.green, Colors.orange, Colors.purple,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(sessionProvider(widget.sessionId));
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.valueOrNull;

    return sessionAsync.when(
      data: (session) {
        if (session == null) {
          return Scaffold(appBar: AppBar(title: const Text('Session')),
              body: const Center(child: Text('Session not found.')));
        }
        final canManage = user?.isAdmin == true || user?.isCoach == true;
        final canDraw = canManage || user?.isAssistant == true;

        return Scaffold(
          backgroundColor: const Color(0xFF0A1628),
          body: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────
              _buildHeader(session, canManage),

              // ── Tab Bar ──────────────────────────────────────────────────
              Container(
                color: const Color(0xFF0D1F3C),
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white38,
                  indicatorColor: const Color(0xFF2E7D32),
                  indicatorWeight: 3,
                  tabs: const [
                    Tab(icon: Icon(Icons.sports_soccer, size: 16), text: 'Tactical Board'),
                    Tab(icon: Icon(Icons.people_rounded, size: 16), text: 'Squad'),
                  ],
                ),
              ),

              // ── Tab Content ───────────────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildTacticalTab(session, canManage, canDraw),
                    _buildSquadTab(session, canManage),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32)))),
      error: (e, _) => Scaffold(appBar: AppBar(), body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _buildHeader(SessionModel session, bool canManage) {
    final isLive = session.status == 'live';
    return SafeArea(
      child: Container(
        color: const Color(0xFF0D1F3C),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              onPressed: () => context.pop(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                  Row(children: [
                    Text(session.formation, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                    if (isLive) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                        child: const Text('● LIVE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ]),
                ],
              ),
            ),
            if (canManage)
              PopupMenuButton<String>(
                icon: const Icon(Icons.tune_rounded, color: Colors.white54, size: 20),
                color: const Color(0xFF0D1F3C),
                onSelected: (f) => _changeFormation(session, f),
                itemBuilder: (_) => AppConstants.formations.map((f) =>
                  PopupMenuItem(value: f, child: Row(children: [
                    if (f == session.formation) const Icon(Icons.check, size: 14, color: Color(0xFF2E7D32)),
                    if (f != session.formation) const SizedBox(width: 14),
                    const SizedBox(width: 6),
                    Text(f, style: const TextStyle(color: Colors.white)),
                  ]))).toList(),
              ),
            if (canManage)
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, color: Colors.white54, size: 20),
                color: const Color(0xFF0D1F3C),
                onSelected: (s) => _changeStatus(session.id, s),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'upcoming', child: Text('Upcoming', style: TextStyle(color: Colors.white))),
                  const PopupMenuItem(value: 'live', child: Text('Start Live', style: TextStyle(color: Colors.white))),
                  const PopupMenuItem(value: 'completed', child: Text('Completed', style: TextStyle(color: Colors.white))),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTacticalTab(SessionModel session, bool canManage, bool canDraw) {
    final allPlayersAsync = ref.watch(playersByTeamProvider(session.teamId));
    return allPlayersAsync.when(
      data: (allTeamPlayers) {
        final sessionPlayers = allTeamPlayers.where((p) => session.playerIds.contains(p.id)).toList();
        return Column(
          children: [
            // ── Pitch + Drawing Canvas ──────────────────────────────────
            Expanded(
              child: Stack(
                children: [
                  // Pitch + Drawing layer
                  Positioned.fill(
                    child: Stack(
                      children: [
                        // Pitch with players (drag only when select tool active)
                        Positioned.fill(
                          child: TacticalBoard(
                            session: session,
                            players: sessionPlayers,
                            canEdit: canManage && _selectedTool == DrawTool.select,
                          ),
                        ),
                        // Drawing canvas (only active when a drawing tool selected)
                        if (_selectedTool != DrawTool.select)
                          Positioned.fill(
                            child: GestureDetector(
                              onPanStart: canDraw ? (d) => _onPanStart(d) : null,
                              onPanUpdate: canDraw ? (d) => _onPanUpdate(d) : null,
                              onPanEnd: canDraw ? (d) => _onPanEnd(d) : null,
                              child: CustomPaint(
                                painter: _DrawingPainter(
                                  elements: _elements,
                                  currentPoints: _currentPoints,
                                  currentTool: _selectedTool,
                                  currentColor: _selectedColor,
                                ),
                              ),
                            ),
                          )
                        else
                          // Show drawings on top but don't block touch
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                painter: _DrawingPainter(
                                  elements: _elements,
                                  currentPoints: _currentPoints,
                                  currentTool: _selectedTool,
                                  currentColor: _selectedColor,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // No players message
                  if (session.playerIds.isEmpty && _selectedTool == DrawTool.select)
                    Center(
                      child: Container(
                        margin: const EdgeInsets.all(32),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.group_add_rounded, size: 36, color: Color(0xFFCBAF72)),
                          const SizedBox(height: 10),
                          const Text('Go to Squad tab to add players', style: TextStyle(color: Colors.white, fontSize: 13), textAlign: TextAlign.center),
                          if (canManage) ...[
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => _tabController.animateTo(1),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                              child: const Text('Squad', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ]),
                      ),
                    ),
                ],
              ),
            ),

            // ── Drawing Toolbar ─────────────────────────────────────────
            if (canDraw) _buildDrawingToolbar(),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32))),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildDrawingToolbar() {
    return Container(
      color: const Color(0xFF060D0A),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tool buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _ToolBtn(icon: Icons.pan_tool_alt_outlined, label: 'Select', selected: _selectedTool == DrawTool.select,
                    onTap: () => setState(() => _selectedTool = DrawTool.select)),
                const SizedBox(width: 4),
                _ToolBtn(icon: Icons.arrow_forward_rounded, label: 'Arrow', selected: _selectedTool == DrawTool.arrow,
                    onTap: () => setState(() => _selectedTool = DrawTool.arrow)),
                const SizedBox(width: 4),
                _ToolBtn(icon: Icons.remove_rounded, label: 'Line', selected: _selectedTool == DrawTool.line,
                    onTap: () => setState(() => _selectedTool = DrawTool.line)),
                const SizedBox(width: 4),
                _ToolBtn(icon: Icons.more_horiz_rounded, label: 'Dashed', selected: _selectedTool == DrawTool.dashedLine,
                    onTap: () => setState(() => _selectedTool = DrawTool.dashedLine)),
                const SizedBox(width: 4),
                _ToolBtn(icon: Icons.crop_square_rounded, label: 'Zone', selected: _selectedTool == DrawTool.zone,
                    onTap: () => setState(() => _selectedTool = DrawTool.zone)),

                const SizedBox(width: 4),
                _ToolBtn(icon: Icons.delete_outline_rounded, label: 'Clear', selected: false,
                    onTap: () => setState(() { _elements.clear(); _currentPoints.clear(); }), color: Colors.red),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Color palette
          Row(
            children: [
              const Text('Color:', style: TextStyle(color: Colors.white38, fontSize: 10)),
              const SizedBox(width: 8),
              ..._colorPalette.map((c) => GestureDetector(
                onTap: () => setState(() => _selectedColor = c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 6),
                  width: _selectedColor == c ? 28 : 22,
                  height: _selectedColor == c ? 28 : 22,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: _selectedColor == c ? Border.all(color: Colors.white, width: 2.5) : null,
                    boxShadow: _selectedColor == c ? [BoxShadow(color: c.withOpacity(0.5), blurRadius: 8)] : null,
                  ),
                ),
              )),
              const Spacer(),
              // Undo
              IconButton(
                icon: const Icon(Icons.undo_rounded, color: Colors.white54, size: 22),
                onPressed: _elements.isNotEmpty ? () => setState(() => _elements.removeLast()) : null,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Drawing gesture handlers
  RenderBox? _getRenderBox(BuildContext context) => null;

  void _onPanStart(DragStartDetails details) {
    if (_selectedTool == DrawTool.select) return;
    setState(() {
      _isDrawing = true;
      _currentPoints = [details.localPosition];
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDrawing || _selectedTool == DrawTool.select) return;
    setState(() => _currentPoints.add(details.localPosition));
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_isDrawing || _currentPoints.isEmpty) return;
    setState(() {
      _isDrawing = false;
      if (_currentPoints.length > 1) {
        _elements.add(DrawElement(
          tool: _selectedTool,
          points: List.from(_currentPoints),
          color: _selectedColor,
          strokeWidth: 2.5,
        ));
      }
      _currentPoints.clear();
    });
  }

  Widget _buildSquadTab(SessionModel session, bool canManage) {
    final allPlayersAsync = ref.watch(playersByTeamProvider(session.teamId));
    return allPlayersAsync.when(
      data: (allTeamPlayers) {
        final inSession = allTeamPlayers.where((p) => session.playerIds.contains(p.id)).toList();
        final available = allTeamPlayers.where((p) => !session.playerIds.contains(p.id)).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              const Text('In Session', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFF1A6B2A), borderRadius: BorderRadius.circular(8)),
                child: Text('${inSession.length}/11', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 10),
            if (inSession.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFF0D1F3C), borderRadius: BorderRadius.circular(12)),
                child: const Text('No players added.', style: TextStyle(color: Colors.white38), textAlign: TextAlign.center),
              )
            else
              ...inSession.map((p) => _PlayerRow(
                player: p, isInSession: true, showActions: canManage,
                onToggle: canManage ? () => _removePlayer(session, p.id) : null,
              )),
            const SizedBox(height: 20),
            if (available.isNotEmpty) ...[
              const Text('Available Players', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 10),
              ...available.map((p) => _PlayerRow(
                player: p, isInSession: false, showActions: canManage,
                onToggle: canManage ? () => _addPlayer(session, p) : null,
              )),
            ],
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32))),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Future<void> _addPlayer(SessionModel session, PlayerModel player) async {
    if (session.playerIds.length >= 11) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Max 11 players.')));
      return;
    }
    final updatedIds = [...session.playerIds, player.id];
    final presetPositions = AppConstants.formationPresets[session.formation] ?? [];
    final positionIndex = session.positions.length;
    final updatedPositions = [...session.positions];
    if (positionIndex < presetPositions.length) {
      final preset = presetPositions[positionIndex];
      updatedPositions.add(PlayerPosition(playerId: player.id, x: preset['x'] as double, y: preset['y'] as double, position: preset['position'] as String));
    } else {
      updatedPositions.add(PlayerPosition(playerId: player.id, x: 0.5, y: 0.5, position: player.position));
    }
    await ref.read(firestoreServiceProvider).updateSessionPlayers(session.id, updatedIds, updatedPositions);
  }

  Future<void> _removePlayer(SessionModel session, String playerId) async {
    final updatedIds = session.playerIds.where((id) => id != playerId).toList();
    final updatedPositions = session.positions.where((p) => p.playerId != playerId).toList();
    await ref.read(firestoreServiceProvider).updateSessionPlayers(session.id, updatedIds, updatedPositions);
  }

  Future<void> _changeFormation(SessionModel session, String newFormation) async {
    await ref.read(firestoreServiceProvider).updateFormation(session.id, newFormation);
    final preset = AppConstants.formationPresets[newFormation] ?? [];
    final newPositions = <PlayerPosition>[];
    for (int i = 0; i < session.playerIds.length && i < preset.length; i++) {
      newPositions.add(PlayerPosition(playerId: session.playerIds[i], x: preset[i]['x'] as double, y: preset[i]['y'] as double, position: preset[i]['position'] as String));
    }
    await ref.read(firestoreServiceProvider).updatePlayerPositions(session.id, newPositions);
  }

  Future<void> _changeStatus(String sessionId, String status) async {
    await ref.read(firestoreServiceProvider).updateSessionStatus(sessionId, status);
  }
}

// ─── Drawing Painter ──────────────────────────────────────────────────────────
class _DrawingPainter extends CustomPainter {
  final List<DrawElement> elements;
  final List<Offset> currentPoints;
  final DrawTool currentTool;
  final Color currentColor;

  const _DrawingPainter({
    required this.elements,
    required this.currentPoints,
    required this.currentTool,
    required this.currentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final element in elements) {
      _drawElement(canvas, element);
    }
    // Draw current element being drawn
    if (currentPoints.length > 1) {
      _drawElement(canvas, DrawElement(tool: currentTool, points: currentPoints, color: currentColor));
    }
  }

  void _drawElement(Canvas canvas, DrawElement element) {
    if (element.points.length < 2) return;

    final paint = Paint()
      ..color = element.color
      ..strokeWidth = element.strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final start = element.points.first;
    final end = element.points.last;

    switch (element.tool) {
      case DrawTool.arrow:
        // Draw line
        canvas.drawLine(start, end, paint);
        // Draw arrowhead
        _drawArrowHead(canvas, start, end, paint);
        break;

      case DrawTool.line:
        canvas.drawLine(start, end, paint);
        break;

      case DrawTool.dashedLine:
        _drawDashedLine(canvas, start, end, paint);
        break;

      case DrawTool.zone:
        final rect = Rect.fromPoints(start, end);
        final zonePaint = Paint()
          ..color = element.color.withOpacity(0.25)
          ..style = PaintingStyle.fill;
        canvas.drawRect(rect, zonePaint);
        canvas.drawRect(rect, paint);
        break;

      default:
        // Freehand
        final path = Path()..moveTo(start.dx, start.dy);
        for (int i = 1; i < element.points.length; i++) {
          path.lineTo(element.points[i].dx, element.points[i].dy);
        }
        canvas.drawPath(path, paint);
    }
  }

  void _drawArrowHead(Canvas canvas, Offset start, Offset end, Paint paint) {
    const arrowSize = 16.0;
    final angle = (end - start).direction;
    final path = Path();
    path.moveTo(end.dx, end.dy);
    path.lineTo(end.dx - arrowSize * (0.866 * (end.dx - start.dx).sign + 0.5 * (end.dy - start.dy).sign),
                end.dy - arrowSize * (0.5 * (end.dx - start.dx).sign - 0.866 * (end.dy - start.dy).sign));
    // Simple arrow using offsets
    final arrowPaint = Paint()..color = paint.color..strokeWidth = paint.strokeWidth..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final len = (dx * dx + dy * dy).abs() > 0 ? (dx * dx + dy * dy) : 1;
    final ndx = dx / len * arrowSize;
    final ndy = dy / len * arrowSize;
    canvas.drawLine(end, Offset(end.dx - ndx * 10 - ndy * 6, end.dy - ndy * 10 + ndx * 6), arrowPaint);
    canvas.drawLine(end, Offset(end.dx - ndx * 10 + ndy * 6, end.dy - ndy * 10 - ndx * 6), arrowPaint);
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashLen = 10.0;
    const gapLen = 6.0;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final total = (dx * dx + dy * dy) > 0 ? (dx * dx + dy * dy) : 1;
    final ndx = dx / total;
    final ndy = dy / total;
    double traveled = 0.0;
    final lineLen = (dx * dx + dy * dy);
    bool drawing = true;
    Offset current = start;
    while (traveled * traveled < lineLen) {
      final segLen = drawing ? dashLen : gapLen;
      final next = Offset(current.dx + ndx * segLen, current.dy + ndy * segLen);
      if (drawing) canvas.drawLine(current, next, paint);
      current = next;
      traveled += segLen;
      drawing = !drawing;
    }
  }

  @override
  bool shouldRepaint(_DrawingPainter old) => true;
}

// ─── Tool Button ──────────────────────────────────────────────────────────────
class _ToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  const _ToolBtn({required this.icon, required this.label, required this.selected, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF2E7D32) : const Color(0xFF0D1F3C),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? const Color(0xFF4CAF50) : Colors.white12),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color ?? (selected ? Colors.white : Colors.white54), size: 18),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: color ?? (selected ? Colors.white : Colors.white38), fontSize: 8)),
      ]),
    ),
  );
}

// ─── Player Row ───────────────────────────────────────────────────────────────
class _PlayerRow extends StatelessWidget {
  final PlayerModel player;
  final bool isInSession, showActions;
  final VoidCallback? onToggle;
  const _PlayerRow({required this.player, required this.isInSession, required this.showActions, this.onToggle});

  @override
  Widget build(BuildContext context) {
    final isGK = player.position == 'GK';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1F3C),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isInSession ? const Color(0xFF2E7D32).withOpacity(0.4) : Colors.white10),
      ),
      child: Row(children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(shape: BoxShape.circle, color: isGK ? Colors.orange : Colors.blue.shade700),
          child: Center(child: Text(
            player.jerseyNumber != null ? '${player.jerseyNumber}' : player.name[0],
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
          )),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(player.name, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
          Text(player.position, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ])),
        if (showActions && onToggle != null)
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isInSession ? Colors.red.withOpacity(0.15) : const Color(0xFF1A6B2A),
              ),
              child: Icon(isInSession ? Icons.remove : Icons.add, color: isInSession ? Colors.red : Colors.white, size: 16),
            ),
          ),
      ]),
    );
  }
}
