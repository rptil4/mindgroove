import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Authenticates Mindgrove users and stores each profile under its Firebase UID.
/// Passwords are managed only by Firebase Authentication.
class FirebaseAccountService {
  FirebaseAccountService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> register({
    required String email,
    required String password,
    required String username,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedUsername = username.trim();
    if (!RegExp(r'^[a-zA-Z0-9_]{3,24}$').hasMatch(normalizedUsername)) {
      throw ArgumentError('Username must be 3–24 characters using letters, numbers or underscores.');
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    final user = credential.user;
    if (user == null) throw StateError('Firebase did not return the new account.');

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': normalizedEmail,
        'username': normalizedUsername,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'progress': {
          'level': 1,
          'drops': 0,
          'completedLevels': <int>[],
          'gamesPlayed': 0,
          'bestScores': <String, int>{},
        },
      });
      await user.sendEmailVerification();
    } catch (_) {
      await user.delete();
      rethrow;
    }
    return credential;
  }

  Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());

  Future<void> signOut() => _auth.signOut();

  Stream<DocumentSnapshot<Map<String, dynamic>>> profileChanges() {
    final user = currentUser;
    if (user == null) throw StateError('Sign in to access your profile.');
    return _firestore.collection('users').doc(user.uid).snapshots();
  }

  Future<void> saveProgress({
    required int level,
    required int drops,
    required List<int> completedLevels,
    required int gamesPlayed,
    required Map<String, int> bestScores,
  }) async {
    final user = currentUser;
    if (user == null) throw StateError('Sign in to save progress.');
    await _firestore.collection('users').doc(user.uid).set({
      'updatedAt': FieldValue.serverTimestamp(),
      'progress': {
        'level': level,
        'drops': drops,
        'completedLevels': completedLevels,
        'gamesPlayed': gamesPlayed,
        'bestScores': bestScores,
      },
    }, SetOptions(merge: true));
  }
}
