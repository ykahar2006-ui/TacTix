import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:football_tactics/data/models/models.dart';
import 'package:football_tactics/core/theme/app_theme.dart';
import 'package:football_tactics/presentation/providers/providers.dart';
import 'package:football_tactics/presentation/widgets/tactical_board/pitch_painter.dart';
import 'package:football_tactics/presentation/widgets/tactical_board/player_token.dart';

/// The main tactical board with drag-and-drop players
class TacticalBoard extends ConsumerStatefulWidget {
  final SessionModel session;
  final List<PlayerModel> players;
  final bool canEdit; // coach/admin can move players; assistant view-only for positions

  const TacticalBoard({
    super.key,
    required this.session,
    required this.players,
    required this.canEdit,
  });

  @override
  ConsumerState<TacticalBoard> createState() => _TacticalBoardState();
}

class _TacticalBoardState extends ConsumerState<TacticalBoard> {
  final GlobalKey _pitchKey = GlobalKey();
  Size _pitchSize = Size.zero;

  // Local optimistic positions for smooth UX
  late List<PlayerPosition> _localPositions;
  String? _draggingPlayerId;

  @override
  void initState() {
    super.initState();
    _localPositions = List.from(widget.session.positions);
  }

  @override
  void didUpdateWidget(TacticalBoard old) {
    super.didUpdateWidget(old);
    // Sync from Firestore when not dragging
    if (_draggingPlayerId == null) {
      _localPositions = List.from(widget.session.positions);
    }
  }

  Size _getPitchSize() {
    final box = _pitchKey.currentContext?.findRenderObject() as RenderBox?;
    return box?.size ?? Size.zero;
  }

  PlayerModel? _findPlayer(String playerId) {
    try {
      return widget.players.firstWhere((p) => p.id == playerId);
    } catch (_) {
      return null;
    }
  }

  void _onPlayerDragUpdate(String playerId, dynamic details) {
    if (!widget.canEdit) return;
    final size = _getPitchSize();
    if (size == Size.zero) return;

    final box = _pitchKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    final localPos = box.globalToLocal(details.globalPosition);
    final x = (localPos.dx / size.width).clamp(0.04, 0.96);
    final y = (localPos.dy / size.height).clamp(0.04, 0.96);

    setState(() {
      _draggingPlayerId = playerId;
      _localPositions = _localPositions.map((pos) {
        if (pos.playerId == playerId) return pos.copyWith(x: x, y: y);
        return pos;
      }).toList();
    });
  }



  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Maintain 65:100 aspect ratio (portrait football pitch)
        final maxH = constraints.maxHeight;
        final maxW = constraints.maxWidth;
        final pitchW = maxW;
        final pitchH = (pitchW / 0.65).clamp(0.0, maxH);

        return Center(
          child: Container(
            width: pitchW,
            height: pitchH,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: AppTheme.pitchGreen.withOpacity(0.2),
                  blurRadius: 40,
                  spreadRadius: -4,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // ── Pitch painting ─────────────────────────────────────────
                Positioned.fill(
                  child: CustomPaint(
                    key: _pitchKey,
                    painter: const FootballPitchPainter(),
                  ),
                ),

                // ── Player tokens ──────────────────────────────────────────
                ..._buildPlayerTokens(pitchW, pitchH),

                // ── Formation label ────────────────────────────────────────
                Positioned(
                  top: 8,
                  left: 12,
                  child: _FormationLabel(formation: widget.session.formation),
                ),

                // ── Edit indicator ────────────────────────────────────────
                if (!widget.canEdit)
                  Positioned(
                    bottom: 8,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.visibility, size: 12, color: AppTheme.textSecondary),
                          SizedBox(width: 4),
                          Text(
                            'View Only',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildPlayerTokens(double pitchW, double pitchH) {
    return _localPositions.map((pos) {
      final player = _findPlayer(pos.playerId);
      if (player == null) return const SizedBox.shrink();

      final left = pos.x * pitchW - 22; // center token (44px wide)
      final top = pos.y * pitchH - 22;
      final isDragging = _draggingPlayerId == pos.playerId;

      Widget token = PlayerToken(
        player: player,
        position: pos.position,
        isDragging: isDragging,
        isGoalkeeper: player.position == 'GK',
      );

      if (widget.canEdit) {
        token = GestureDetector(
          onPanStart: (details) {
            setState(() => _draggingPlayerId = pos.playerId);
          },
          onPanUpdate: (details) =>
              _onPlayerDragUpdate(pos.playerId, details),
          onPanEnd: (_) {
            setState(() => _draggingPlayerId = null);
            ref.read(firestoreServiceProvider).updatePlayerPositions(
              widget.session.id,
              _localPositions,
            );
          },
          child: token,
        );
      }

      return AnimatedPositioned(
        key: ValueKey(pos.playerId),
        duration: isDragging
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        left: left,
        top: top,
        child: token.animate(key: ValueKey('anim_${pos.playerId}')).scale(
          duration: 400.ms,
          curve: Curves.elasticOut,
        ),
      );
    }).toList();
  }
}

// ─── Formation Label ──────────────────────────────────────────────────────────
class _FormationLabel extends StatelessWidget {
  final String formation;

  const _FormationLabel({required this.formation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        formation,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
