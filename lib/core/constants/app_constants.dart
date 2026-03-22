class AppConstants {
  // ─── Firestore Collections ───────────────────────────────────────────────────
  static const String usersCollection = 'users';
  static const String playersCollection = 'players';
  static const String teamsCollection = 'teams';
  static const String sessionsCollection = 'sessions';

  // ─── User Roles ──────────────────────────────────────────────────────────────
  static const String roleAdmin = 'admin';
  static const String roleCoach = 'coach';
  static const String roleAssistant = 'assistant';

  // ─── Formations ──────────────────────────────────────────────────────────────
  static const List<String> formations = [
    '4-3-3',
    '4-4-2',
    '4-2-3-1',
    '3-5-2',
    '5-3-2',
    '4-1-4-1',
    '3-4-3',
    '4-3-2-1',
  ];

  // ─── Positions ───────────────────────────────────────────────────────────────
  static const List<String> playerPositions = [
    'GK',
    'CB',
    'LB',
    'RB',
    'LWB',
    'RWB',
    'DM',
    'CM',
    'AM',
    'LM',
    'RM',
    'LW',
    'RW',
    'SS',
    'ST',
  ];

  static const Map<String, String> positionFullNames = {
    'GK': 'Goalkeeper',
    'CB': 'Centre Back',
    'LB': 'Left Back',
    'RB': 'Right Back',
    'LWB': 'Left Wing Back',
    'RWB': 'Right Wing Back',
    'DM': 'Defensive Mid',
    'CM': 'Central Mid',
    'AM': 'Attacking Mid',
    'LM': 'Left Mid',
    'RM': 'Right Mid',
    'LW': 'Left Wing',
    'RW': 'Right Wing',
    'SS': 'Second Striker',
    'ST': 'Striker',
  };

  // ─── Formation Preset Positions ───────────────────────────────────────────────
  /// Each formation maps to a list of {position, x, y} relative to pitch (0.0-1.0)
  /// x: 0=left, 1=right | y: 0=top(opponent goal), 1=bottom(own goal)
  static const Map<String, List<Map<String, dynamic>>> formationPresets = {
    '4-3-3': [
      {'position': 'GK', 'x': 0.5, 'y': 0.92},
      {'position': 'LB', 'x': 0.15, 'y': 0.75},
      {'position': 'CB', 'x': 0.35, 'y': 0.78},
      {'position': 'CB', 'x': 0.65, 'y': 0.78},
      {'position': 'RB', 'x': 0.85, 'y': 0.75},
      {'position': 'CM', 'x': 0.25, 'y': 0.55},
      {'position': 'CM', 'x': 0.5, 'y': 0.52},
      {'position': 'CM', 'x': 0.75, 'y': 0.55},
      {'position': 'LW', 'x': 0.15, 'y': 0.25},
      {'position': 'ST', 'x': 0.5, 'y': 0.18},
      {'position': 'RW', 'x': 0.85, 'y': 0.25},
    ],
    '4-4-2': [
      {'position': 'GK', 'x': 0.5, 'y': 0.92},
      {'position': 'LB', 'x': 0.12, 'y': 0.76},
      {'position': 'CB', 'x': 0.35, 'y': 0.80},
      {'position': 'CB', 'x': 0.65, 'y': 0.80},
      {'position': 'RB', 'x': 0.88, 'y': 0.76},
      {'position': 'LM', 'x': 0.12, 'y': 0.55},
      {'position': 'CM', 'x': 0.37, 'y': 0.55},
      {'position': 'CM', 'x': 0.63, 'y': 0.55},
      {'position': 'RM', 'x': 0.88, 'y': 0.55},
      {'position': 'ST', 'x': 0.36, 'y': 0.22},
      {'position': 'ST', 'x': 0.64, 'y': 0.22},
    ],
    '4-2-3-1': [
      {'position': 'GK', 'x': 0.5, 'y': 0.92},
      {'position': 'LB', 'x': 0.12, 'y': 0.76},
      {'position': 'CB', 'x': 0.35, 'y': 0.80},
      {'position': 'CB', 'x': 0.65, 'y': 0.80},
      {'position': 'RB', 'x': 0.88, 'y': 0.76},
      {'position': 'DM', 'x': 0.36, 'y': 0.60},
      {'position': 'DM', 'x': 0.64, 'y': 0.60},
      {'position': 'LW', 'x': 0.15, 'y': 0.38},
      {'position': 'AM', 'x': 0.5, 'y': 0.36},
      {'position': 'RW', 'x': 0.85, 'y': 0.38},
      {'position': 'ST', 'x': 0.5, 'y': 0.18},
    ],
    '3-5-2': [
      {'position': 'GK', 'x': 0.5, 'y': 0.92},
      {'position': 'CB', 'x': 0.25, 'y': 0.80},
      {'position': 'CB', 'x': 0.5, 'y': 0.82},
      {'position': 'CB', 'x': 0.75, 'y': 0.80},
      {'position': 'LWB', 'x': 0.08, 'y': 0.58},
      {'position': 'CM', 'x': 0.3, 'y': 0.56},
      {'position': 'CM', 'x': 0.5, 'y': 0.53},
      {'position': 'CM', 'x': 0.7, 'y': 0.56},
      {'position': 'RWB', 'x': 0.92, 'y': 0.58},
      {'position': 'ST', 'x': 0.36, 'y': 0.22},
      {'position': 'ST', 'x': 0.64, 'y': 0.22},
    ],
  };

  // ─── Animation Durations ──────────────────────────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);
}
