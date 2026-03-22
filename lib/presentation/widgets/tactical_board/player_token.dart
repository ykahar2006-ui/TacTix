import 'package:flutter/material.dart';
import 'package:football_tactics/data/models/models.dart';
import 'package:football_tactics/core/theme/app_theme.dart';

class PlayerToken extends StatelessWidget {
  final PlayerModel player;
  final String position;
  final bool isDragging;
  final bool isGoalkeeper;
  final double scale;

  const PlayerToken({
    super.key,
    required this.player,
    required this.position,
    this.isDragging = false,
    this.isGoalkeeper = false,
    this.scale = 1.0,
  });

  Color get _tokenColor {
    if (isGoalkeeper) return AppTheme.playerGoalkeeper;
    return AppTheme.playerHome;
  }

  @override
  Widget build(BuildContext context) {
    const tokenSize = 44.0;

    return Transform.scale(
      scale: scale,
      child: SizedBox(
        width: tokenSize,
        height: tokenSize + 16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Circle ──────────────────────────────────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: tokenSize,
              height: tokenSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _tokenColor,
                border: Border.all(
                  color: isDragging ? AppTheme.accentGold : Colors.white,
                  width: isDragging ? 2.5 : 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _tokenColor.withOpacity(isDragging ? 0.6 : 0.4),
                    blurRadius: isDragging ? 16 : 8,
                    spreadRadius: isDragging ? 4 : 2,
                  ),
                ],
              ),
              child: Center(
                child: player.jerseyNumber != null
                    ? Text(
                        '${player.jerseyNumber}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      )
                    : const Icon(Icons.person, color: Colors.white, size: 20),
              ),
            ),

            // ── Name below ───────────────────────────────────────────────
            const SizedBox(height: 2),
            Container(
              constraints: const BoxConstraints(maxWidth: 50),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.65),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                _lastName(player.name),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _lastName(String name) {
    final parts = name.trim().split(' ');
    final last = parts.last;
    return last.length > 7 ? last.substring(0, 7) : last;
  }
}

// ─── Player List Tile ─────────────────────────────────────────────────────────
class PlayerListTile extends StatelessWidget {
  final PlayerModel player;
  final bool isInSession;
  final VoidCallback? onToggle;
  final bool showActions;

  const PlayerListTile({
    super.key,
    required this.player,
    this.isInSession = false,
    this.onToggle,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    final isGK = player.position == 'GK';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isInSession ? AppTheme.pitchGreenLight.withOpacity(0.4) : AppTheme.borderColor,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isGK ? AppTheme.playerGoalkeeper : AppTheme.playerHome,
            ),
            child: Center(
              child: Text(
                player.jerseyNumber != null ? '${player.jerseyNumber}' : player.name[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(player.name, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                Text(player.position, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
          if (showActions && onToggle != null)
            IconButton(
              onPressed: onToggle,
              icon: Icon(isInSession ? Icons.remove_circle : Icons.add_circle,
                  color: isInSession ? AppTheme.accentRed : AppTheme.pitchGreenLight, size: 22),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
        ],
      ),
    );
  }
}