import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:football_tactics/presentation/providers/providers.dart';
import 'package:football_tactics/presentation/widgets/common/app_button.dart';
import 'package:football_tactics/core/theme/app_theme.dart';
import 'package:football_tactics/core/constants/app_constants.dart';

class CreateSessionScreen extends ConsumerStatefulWidget {
  const CreateSessionScreen({super.key});

  @override
  ConsumerState<CreateSessionScreen> createState() => _CreateSessionScreenState();
}

class _CreateSessionScreenState extends ConsumerState<CreateSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _formation = '4-3-3';
  String? _selectedTeamId;
  String? _selectedCoachId;
  DateTime _scheduledAt = DateTime.now().add(const Duration(hours: 2));
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final teams = ref.watch(teamsProvider);
    final coaches = ref.watch(coachesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Session')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Session Title',
                hintText: 'e.g. Pre-Match Tactical Briefing',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (v) => v?.isEmpty == true ? 'Title required' : null,
            ),
            const SizedBox(height: 16),

            // Formation selector
            _buildFormationSelector(),
            const SizedBox(height: 16),

            // Team selector
            teams.when(
              data: (teamList) => DropdownButtonFormField<String>(
                value: _selectedTeamId,
                decoration: const InputDecoration(
                  labelText: 'Team',
                  prefixIcon: Icon(Icons.shield_outlined),
                ),
                dropdownColor: AppTheme.bgCard,
                items: teamList
                    .map((t) => DropdownMenuItem(value: t.id, child: Text(t.name)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedTeamId = v),
                validator: (v) => v == null ? 'Select a team' : null,
              ),
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 16),

            // Coach selector
            coaches.when(
              data: (coachList) => DropdownButtonFormField<String>(
                value: _selectedCoachId,
                decoration: const InputDecoration(
                  labelText: 'Assign Coach',
                  prefixIcon: Icon(Icons.sports_rounded),
                ),
                dropdownColor: AppTheme.bgCard,
                items: coachList
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCoachId = v),
                validator: (v) => v == null ? 'Assign a coach' : null,
              ),
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 16),

            // Date & Time
            InkWell(
              onTap: _pickDateTime,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        color: AppTheme.textMuted, size: 20),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Scheduled Date & Time',
                          style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12,
                          ),
                        ),
                        Text(
                          DateFormat('EEE, MMM d — HH:mm').format(_scheduledAt),
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.edit_calendar,
                        color: AppTheme.accentGold, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Tactical instructions, focus areas...',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            AppButton(
              label: 'Create Session',
              icon: Icons.add_circle_outline,
              isLoading: _isLoading,
              onPressed: _createSession,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormationSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Formation',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConstants.formations.map((f) {
            final selected = f == _formation;
            return GestureDetector(
              onTap: () => setState(() => _formation = f),
              child: AnimatedContainer(
                duration: AppConstants.animFast,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected
                      ? AppTheme.accentGold.withOpacity(0.15)
                      : AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? AppTheme.accentGold : AppTheme.borderColor,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  f,
                  style: TextStyle(
                    color: selected ? AppTheme.accentGold : AppTheme.textSecondary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.accentGold),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt),
    );
    if (time == null) return;

    setState(() {
      _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _createSession() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final session = await ref.read(firestoreServiceProvider).createSession(
        title: _titleCtrl.text.trim(),
        coachId: _selectedCoachId!,
        teamId: _selectedTeamId!,
        formation: _formation,
        scheduledAt: _scheduledAt,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session created!')),
      );
      context.go('/admin/sessions/${session.id}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
