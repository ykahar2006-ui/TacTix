import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/firestore_service.dart';
import '../../data/models/models.dart';

// ─── Services ────────────────────────────────────────────────────────────────
final authServiceProvider = Provider<AuthService>((_) => AuthService());
final firestoreServiceProvider =
    Provider<FirestoreService>((_) => FirestoreService());

// ─── Auth State ───────────────────────────────────────────────────────────────
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ─── Current User Profile ────────────────────────────────────────────────────
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.watch(authServiceProvider).userProfileStream(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

// ─── Teams ───────────────────────────────────────────────────────────────────
final teamsProvider = StreamProvider<List<TeamModel>>((ref) {
  return ref.watch(firestoreServiceProvider).teamsStream();
});

// ─── All Players ──────────────────────────────────────────────────────────────
final allPlayersProvider = StreamProvider<List<PlayerModel>>((ref) {
  return ref.watch(firestoreServiceProvider).playersStream();
});

// ─── Players by Team ─────────────────────────────────────────────────────────
final playersByTeamProvider =
    StreamProvider.family<List<PlayerModel>, String>((ref, teamId) {
  return ref.watch(firestoreServiceProvider).playersStream(teamId: teamId);
});

// ─── All Sessions ─────────────────────────────────────────────────────────────
final allSessionsProvider = StreamProvider<List<SessionModel>>((ref) {
  return ref.watch(firestoreServiceProvider).sessionsStream();
});

// ─── Sessions by Coach ───────────────────────────────────────────────────────
final sessionsByCoachProvider =
    StreamProvider.family<List<SessionModel>, String>((ref, coachId) {
  return ref.watch(firestoreServiceProvider).sessionsStream(coachId: coachId);
});

// ─── Single Session (real-time) ───────────────────────────────────────────────
final sessionProvider =
    StreamProvider.family<SessionModel?, String>((ref, sessionId) {
  return ref.watch(firestoreServiceProvider).sessionStream(sessionId);
});

// ─── Selected Session ID ──────────────────────────────────────────────────────
final selectedSessionIdProvider = StateProvider<String?>((ref) => null);

// ─── Tactical Board State ─────────────────────────────────────────────────────
class TacticalBoardNotifier extends StateNotifier<TacticalBoardState> {
  final FirestoreService _service;
  final String sessionId;

  TacticalBoardNotifier(this._service, this.sessionId)
      : super(const TacticalBoardState());

  /// Move a player on the board and sync to Firestore
  Future<void> movePlayer(
    String playerId,
    double x,
    double y,
    List<PlayerPosition> currentPositions,
  ) async {
    // Optimistically update local state
    final updated = currentPositions.map((pos) {
      if (pos.playerId == playerId) {
        return pos.copyWith(x: x, y: y);
      }
      return pos;
    }).toList();

    // Sync to Firestore
    await _service.updatePlayerPositions(sessionId, updated);
  }

  void setDragging(bool isDragging) {
    state = state.copyWith(isDragging: isDragging);
  }

  void setSelectedPlayer(String? playerId) {
    state = state.copyWith(selectedPlayerId: playerId);
  }
}

class TacticalBoardState {
  final bool isDragging;
  final String? selectedPlayerId;

  const TacticalBoardState({
    this.isDragging = false,
    this.selectedPlayerId,
  });

  TacticalBoardState copyWith({bool? isDragging, String? selectedPlayerId}) =>
      TacticalBoardState(
        isDragging: isDragging ?? this.isDragging,
        selectedPlayerId: selectedPlayerId ?? this.selectedPlayerId,
      );
}

final tacticalBoardProvider = StateNotifierProvider.family<
    TacticalBoardNotifier, TacticalBoardState, String>(
  (ref, sessionId) => TacticalBoardNotifier(
    ref.watch(firestoreServiceProvider),
    sessionId,
  ),
);

// ─── Auth State Notifier ──────────────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AsyncValue.data(null));

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authService.signIn(email, password);
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = const AsyncValue.data(null);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});

// ─── Coaches list (for admin) ────────────────────────────────────────────────
final coachesProvider = FutureProvider<List<UserModel>>((ref) {
  return ref.watch(authServiceProvider).getCoaches();
});
