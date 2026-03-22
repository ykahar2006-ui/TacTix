import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:football_tactics/data/models/models.dart';
import 'package:football_tactics/core/constants/app_constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── Current User Stream ─────────────────────────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // ─── Sign In ─────────────────────────────────────────────────────────────────
  Future<UserModel?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user == null) return null;
    return getUserById(credential.user!.uid);
  }

  // ─── Sign Out ────────────────────────────────────────────────────────────────
  Future<void> signOut() => _auth.signOut();

  // ─── Get User by ID ──────────────────────────────────────────────────────────
  Future<UserModel?> getUserById(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  // ─── Create User (Admin only) ────────────────────────────────────────────────
  Future<UserModel> createUser({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    // Create auth user
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = UserModel(
      id: credential.user!.uid,
      name: name,
      email: email,
      role: role,
    );

    // Save to Firestore
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.id)
        .set(user.toFirestore());

    return user;
  }

  // ─── Stream of current user's profile ───────────────────────────────────────
  Stream<UserModel?> userProfileStream(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((snap) => snap.exists ? UserModel.fromFirestore(snap) : null);
  }

  // ─── Get all coaches ─────────────────────────────────────────────────────────
  Future<List<UserModel>> getCoaches() async {
    final snapshot = await _firestore
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: AppConstants.roleCoach)
        .get();
    return snapshot.docs.map(UserModel.fromFirestore).toList();
  }
}
