import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:football_tactics/presentation/providers/providers.dart';
import 'package:football_tactics/presentation/widgets/common/app_button.dart';
import 'package:football_tactics/data/models/models.dart';
import 'package:football_tactics/core/theme/app_theme.dart';
import 'package:football_tactics/core/constants/app_constants.dart';

class PlayersScreen extends ConsumerWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playersAsync = ref.watch(allPlayersProvider);
    final teamsAsync = ref.watch(teamsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Players'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            color: AppTheme.accentGold,
            onPressed: () => _showAddPlayerDialog(context, ref, teamsAsync.valueOrNull ?? []),
          ),
        ],
      ),
      body: playersAsync.when(
        data: (players) {
          if (players.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_off, size: 64, color: AppTheme.textMuted),
                  const SizedBox(height: 16),
                  const Text('No players yet', style: TextStyle(color: AppTheme.textSecondary)),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Add Player',
                    icon: Icons.add,
                    onPressed: () => _showAddPlayerDialog(context, ref, teamsAsync.valueOrNull ?? []),
                    width: 180,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: players.length,
            itemBuilder: (context, i) {
              final player = players[i];
              return _PlayerCard(
                player: player,
                teams: teamsAsync.valueOrNull ?? [],
                onEdit: () => _showEditPlayerDialog(context, ref, player, teamsAsync.valueOrNull ?? []),
                onDelete: () => _confirmDelete(context, ref, player),
              )
                  .animate(delay: Duration(milliseconds: i * 30))
                  .slideX(begin: 0.2, duration: 300.ms)
                  .fade();
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.accentGold)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: playersAsync.maybeWhen(
        data: (players) => players.isNotEmpty
            ? FloatingActionButton(
                onPressed: () => _showAddPlayerDialog(context, ref, teamsAsync.valueOrNull ?? []),
                child: const Icon(Icons.add),
              )
            : null,
        orElse: () => null,
      ),
    );
  }

  void _showAddPlayerDialog(BuildContext context, WidgetRef ref, List<TeamModel> teams) {
    showDialog(
      context: context,
      builder: (_) => _PlayerFormDialog(teams: teams, onSave: (name, pos, teamId, number) async {
        await ref.read(firestoreServiceProvider).createPlayer(
          name: name,
          position: pos,
          teamId: teamId,
          jerseyNumber: number,
        );
      }),
    );
  }

  void _showEditPlayerDialog(BuildContext context, WidgetRef ref, PlayerModel player, List<TeamModel> teams) {
    showDialog(
      context: context,
      builder: (_) => _PlayerFormDialog(
        teams: teams,
        initialPlayer: player,
        onSave: (name, pos, teamId, number) async {
          await ref.read(firestoreServiceProvider).updatePlayer(
            player.copyWith(name: name, position: pos, teamId: teamId, jerseyNumber: number),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, PlayerModel player) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Player'),
        content: Text('Remove ${player.name} from the squad?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(firestoreServiceProvider).deletePlayer(player.id);
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.accentRed)),
          ),
        ],
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  final PlayerModel player;
  final List<TeamModel> teams;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PlayerCard({
    required this.player,
    required this.teams,
    required this.onEdit,
    required this.onDelete,
  });

  String get _teamName {
    try {
      return teams.firstWhere((t) => t.id == player.teamId).name;
    } catch (_) {
      return 'Unknown Team';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGK = player.position == 'GK';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          // Jersey
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isGK ? AppTheme.playerGoalkeeper : AppTheme.playerHome,
              boxShadow: [
                BoxShadow(
                  color: (isGK ? AppTheme.playerGoalkeeper : AppTheme.playerHome).withOpacity(0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Center(
              child: Text(
                player.jerseyNumber != null
                    ? '${player.jerseyNumber}'
                    : player.name[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _PositionChip(position: player.position),
                    const SizedBox(width: 8),
                    Text(
                      _teamName,
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            color: AppTheme.bgSurface,
            icon: const Icon(Icons.more_vert, color: AppTheme.textMuted, size: 20),
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: AppTheme.accentRed)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PositionChip extends StatelessWidget {
  final String position;

  const _PositionChip({required this.position});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.accentBlue.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
      ),
      child: Text(
        position,
        style: const TextStyle(
          color: AppTheme.accentBlue,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─── Player Form Dialog ───────────────────────────────────────────────────────
class _PlayerFormDialog extends StatefulWidget {
  final List<TeamModel> teams;
  final PlayerModel? initialPlayer;
  final Future<void> Function(String name, String position, String teamId, int? number) onSave;

  const _PlayerFormDialog({required this.teams, this.initialPlayer, required this.onSave});

  @override
  State<_PlayerFormDialog> createState() => _PlayerFormDialogState();
}

class _PlayerFormDialogState extends State<_PlayerFormDialog> {
  final _nameCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedPosition = 'CM';
  String? _selectedTeamId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPlayer != null) {
      _nameCtrl.text = widget.initialPlayer!.name;
      _selectedPosition = widget.initialPlayer!.position;
      _selectedTeamId = widget.initialPlayer!.teamId;
      if (widget.initialPlayer!.jerseyNumber != null) {
        _numberCtrl.text = '${widget.initialPlayer!.jerseyNumber}';
      }
    } else if (widget.teams.isNotEmpty) {
      _selectedTeamId = widget.teams.first.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialPlayer != null;

    return AlertDialog(
      title: Text(isEdit ? 'Edit Player' : 'Add Player'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Player Name'),
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _numberCtrl,
                decoration: const InputDecoration(labelText: 'Jersey Number (optional)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedPosition,
                decoration: const InputDecoration(labelText: 'Position'),
                dropdownColor: AppTheme.bgCard,
                items: AppConstants.playerPositions
                    .map((p) => DropdownMenuItem(value: p, child: Text('$p — ${AppConstants.positionFullNames[p]}')))
                    .toList(),
                onChanged: (v) => setState(() => _selectedPosition = v!),
              ),
              const SizedBox(height: 16),

              if (widget.teams.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _selectedTeamId,
                  decoration: const InputDecoration(labelText: 'Team'),
                  dropdownColor: AppTheme.bgCard,
                  items: widget.teams
                      .map((t) => DropdownMenuItem(value: t.id, child: Text(t.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedTeamId = v),
                  validator: (v) => v == null ? 'Select a team' : null,
                )
              else
                const Text(
                  'No teams available. Create a team first.',
                  style: TextStyle(color: AppTheme.accentRed, fontSize: 12),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.bgDark),
                )
              : Text(isEdit ? 'Save' : 'Add'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTeamId == null) return;

    setState(() => _isLoading = true);
    try {
      final number = _numberCtrl.text.isNotEmpty ? int.tryParse(_numberCtrl.text) : null;
      await widget.onSave(_nameCtrl.text.trim(), _selectedPosition, _selectedTeamId!, number);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
