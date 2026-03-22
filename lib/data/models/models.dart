import 'package:cloud_firestore/cloud_firestore.dart';

// ─── UserModel ────────────────────────────────────────────────────────────────
class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // admin | coach | assistant

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isAdmin => role == 'admin';
  bool get isCoach => role == 'coach';
  bool get isAssistant => role == 'assistant';

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'assistant',
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'email': email,
    'role': role,
  };

  UserModel copyWith({String? name, String? email, String? role}) => UserModel(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    role: role ?? this.role,
  );
}

// ─── TeamModel ────────────────────────────────────────────────────────────────
class TeamModel {
  final String id;
  final String name;
  final String? logoUrl;
  final DateTime createdAt;

  const TeamModel({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.createdAt,
  });

  factory TeamModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TeamModel(
      id: doc.id,
      name: data['name'] ?? '',
      logoUrl: data['logoUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'logoUrl': logoUrl,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

// ─── PlayerModel ──────────────────────────────────────────────────────────────
class PlayerModel {
  final String id;
  final String name;
  final String position; // GK, CB, LB, etc.
  final String teamId;
  final int? jerseyNumber;
  final String? avatarUrl;

  const PlayerModel({
    required this.id,
    required this.name,
    required this.position,
    required this.teamId,
    this.jerseyNumber,
    this.avatarUrl,
  });

  factory PlayerModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PlayerModel(
      id: doc.id,
      name: data['name'] ?? '',
      position: data['position'] ?? 'CM',
      teamId: data['teamId'] ?? '',
      jerseyNumber: data['jerseyNumber'],
      avatarUrl: data['avatarUrl'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'position': position,
    'teamId': teamId,
    'jerseyNumber': jerseyNumber,
    'avatarUrl': avatarUrl,
  };

  PlayerModel copyWith({
    String? name,
    String? position,
    String? teamId,
    int? jerseyNumber,
  }) => PlayerModel(
    id: id,
    name: name ?? this.name,
    position: position ?? this.position,
    teamId: teamId ?? this.teamId,
    jerseyNumber: jerseyNumber ?? this.jerseyNumber,
    avatarUrl: avatarUrl,
  );
}

// ─── PlayerPosition (on tactical board) ─────────────────────────────────────
class PlayerPosition {
  final String playerId;
  final double x; // 0.0 - 1.0 relative to pitch width
  final double y; // 0.0 - 1.0 relative to pitch height
  final String position; // tactical position label

  const PlayerPosition({
    required this.playerId,
    required this.x,
    required this.y,
    required this.position,
  });

  factory PlayerPosition.fromMap(Map<String, dynamic> map) => PlayerPosition(
    playerId: map['playerId'] ?? '',
    x: (map['x'] ?? 0.5).toDouble(),
    y: (map['y'] ?? 0.5).toDouble(),
    position: map['position'] ?? 'CM',
  );

  Map<String, dynamic> toMap() => {
    'playerId': playerId,
    'x': x,
    'y': y,
    'position': position,
  };

  PlayerPosition copyWith({double? x, double? y, String? position}) =>
      PlayerPosition(
        playerId: playerId,
        x: x ?? this.x,
        y: y ?? this.y,
        position: position ?? this.position,
      );
}

// ─── SessionModel ─────────────────────────────────────────────────────────────
class SessionModel {
  final String id;
  final String title;
  final String coachId;
  final String teamId;
  final String formation; // e.g. "4-3-3"
  final List<PlayerPosition> positions;
  final List<String> playerIds; // players in the session
  final String status; // upcoming | live | completed
  final DateTime scheduledAt;
  final DateTime? updatedAt;
  final String? notes;

  const SessionModel({
    required this.id,
    required this.title,
    required this.coachId,
    required this.teamId,
    required this.formation,
    required this.positions,
    required this.playerIds,
    required this.status,
    required this.scheduledAt,
    this.updatedAt,
    this.notes,
  });

  bool get isLive => status == 'live';
  bool get isUpcoming => status == 'upcoming';
  bool get isCompleted => status == 'completed';

  factory SessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final rawPositions = data['positions'] as List<dynamic>? ?? [];

    return SessionModel(
      id: doc.id,
      title: data['title'] ?? 'Session',
      coachId: data['coachId'] ?? '',
      teamId: data['teamId'] ?? '',
      formation: data['formation'] ?? '4-3-3',
      positions: rawPositions
          .map((p) => PlayerPosition.fromMap(p as Map<String, dynamic>))
          .toList(),
      playerIds: List<String>.from(data['playerIds'] ?? []),
      status: data['status'] ?? 'upcoming',
      scheduledAt:
          (data['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'coachId': coachId,
    'teamId': teamId,
    'formation': formation,
    'positions': positions.map((p) => p.toMap()).toList(),
    'playerIds': playerIds,
    'status': status,
    'scheduledAt': Timestamp.fromDate(scheduledAt),
    'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    'notes': notes,
  };

  SessionModel copyWith({
    String? title,
    String? coachId,
    String? teamId,
    String? formation,
    List<PlayerPosition>? positions,
    List<String>? playerIds,
    String? status,
    DateTime? scheduledAt,
    DateTime? updatedAt,
    String? notes,
  }) => SessionModel(
    id: id,
    title: title ?? this.title,
    coachId: coachId ?? this.coachId,
    teamId: teamId ?? this.teamId,
    formation: formation ?? this.formation,
    positions: positions ?? this.positions,
    playerIds: playerIds ?? this.playerIds,
    status: status ?? this.status,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    updatedAt: updatedAt ?? this.updatedAt,
    notes: notes ?? this.notes,
  );
}
