import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:football_tactics/data/models/models.dart';
import 'package:football_tactics/core/constants/app_constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Teams ───────────────────────────────────────────────────────────────────
  Stream<List<TeamModel>> teamsStream() {
    return _db
        .collection(AppConstants.teamsCollection)
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(TeamModel.fromFirestore).toList());
  }

  Future<TeamModel> createTeam(String name) async {
    final ref = _db.collection(AppConstants.teamsCollection).doc();
    final team = TeamModel(
      id: ref.id,
      name: name,
      createdAt: DateTime.now(),
    );
    await ref.set(team.toFirestore());
    return team;
  }

  Future<void> deleteTeam(String teamId) =>
      _db.collection(AppConstants.teamsCollection).doc(teamId).delete();

  // ─── Players ─────────────────────────────────────────────────────────────────
  Stream<List<PlayerModel>> playersStream({String? teamId}) {
    Query<Map<String, dynamic>> query =
        _db.collection(AppConstants.playersCollection);
    if (teamId != null) {
      query = query.where('teamId', isEqualTo: teamId);
    }
    return query
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(PlayerModel.fromFirestore).toList());
  }

  Future<List<PlayerModel>> getPlayersByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    // Firestore whereIn has 30 limit — chunk if needed
    final results = <PlayerModel>[];
    final chunks = <List<String>>[];
    for (var i = 0; i < ids.length; i += 30) {
      chunks.add(ids.sublist(i, i + 30 > ids.length ? ids.length : i + 30));
    }
    for (final chunk in chunks) {
      final snap = await _db
          .collection(AppConstants.playersCollection)
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      results.addAll(snap.docs.map(PlayerModel.fromFirestore));
    }
    return results;
  }

  Future<PlayerModel> createPlayer({
    required String name,
    required String position,
    required String teamId,
    int? jerseyNumber,
  }) async {
    final ref = _db.collection(AppConstants.playersCollection).doc();
    final player = PlayerModel(
      id: ref.id,
      name: name,
      position: position,
      teamId: teamId,
      jerseyNumber: jerseyNumber,
    );
    await ref.set(player.toFirestore());
    return player;
  }

  Future<void> updatePlayer(PlayerModel player) async {
    await _db
        .collection(AppConstants.playersCollection)
        .doc(player.id)
        .update(player.toFirestore());
  }

  Future<void> deletePlayer(String playerId) async {
    await _db
        .collection(AppConstants.playersCollection)
        .doc(playerId)
        .delete();
  }

  // ─── Sessions ────────────────────────────────────────────────────────────────
  Stream<List<SessionModel>> sessionsStream({String? coachId}) {
    Query<Map<String, dynamic>> query = _db
        .collection(AppConstants.sessionsCollection)
        .orderBy('scheduledAt', descending: true);

    if (coachId != null) {
      query = _db
          .collection(AppConstants.sessionsCollection)
          .where('coachId', isEqualTo: coachId)
          .orderBy('scheduledAt', descending: true);
    }

    return query
        .snapshots()
        .map((snap) => snap.docs.map(SessionModel.fromFirestore).toList());
  }

  Stream<SessionModel?> sessionStream(String sessionId) {
    return _db
        .collection(AppConstants.sessionsCollection)
        .doc(sessionId)
        .snapshots()
        .map((snap) => snap.exists ? SessionModel.fromFirestore(snap) : null);
  }

  Future<SessionModel> createSession({
    required String title,
    required String coachId,
    required String teamId,
    required String formation,
    required DateTime scheduledAt,
    String? notes,
  }) async {
    final ref = _db.collection(AppConstants.sessionsCollection).doc();

    // Pre-fill positions from formation preset
    final presetPositions =
        AppConstants.formationPresets[formation] ?? [];

    final session = SessionModel(
      id: ref.id,
      title: title,
      coachId: coachId,
      teamId: teamId,
      formation: formation,
      positions: [], // filled when players are assigned
      playerIds: [],
      status: 'upcoming',
      scheduledAt: scheduledAt,
      notes: notes,
    );

    await ref.set(session.toFirestore());
    return session;
  }

  Future<void> updateSession(SessionModel session) async {
    await _db
        .collection(AppConstants.sessionsCollection)
        .doc(session.id)
        .update({
      ...session.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteSession(String sessionId) async {
    await _db
        .collection(AppConstants.sessionsCollection)
        .doc(sessionId)
        .delete();
  }

  /// Update player positions on the tactical board in real-time
  Future<void> updatePlayerPositions(
    String sessionId,
    List<PlayerPosition> positions,
  ) async {
    await _db
        .collection(AppConstants.sessionsCollection)
        .doc(sessionId)
        .update({
      'positions': positions.map((p) => p.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Add/remove players from session
  Future<void> updateSessionPlayers(
    String sessionId,
    List<String> playerIds,
    List<PlayerPosition> positions,
  ) async {
    await _db
        .collection(AppConstants.sessionsCollection)
        .doc(sessionId)
        .update({
      'playerIds': playerIds,
      'positions': positions.map((p) => p.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Change session formation and reset positions
  Future<void> updateFormation(String sessionId, String formation) async {
    await _db
        .collection(AppConstants.sessionsCollection)
        .doc(sessionId)
        .update({
      'formation': formation,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Change session status
  Future<void> updateSessionStatus(String sessionId, String status) async {
    await _db
        .collection(AppConstants.sessionsCollection)
        .doc(sessionId)
        .update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
