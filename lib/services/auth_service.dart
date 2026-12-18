import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';

class AccountSession {
  final String uid;
  final String email;
  final bool emailVerified;

  const AccountSession(this.uid, this.email, this.emailVerified);

  factory AccountSession.fromUser(User user) =>
      AccountSession(user.uid, user.email ?? '', user.emailVerified);
}

abstract class AuthService {
  Stream<AccountSession?> get sessions;
  Future<void> signIn(String email, String password);
  Future<AccountSession> signUp(
    String email,
    String password,
    String owner,
    String store,
  );
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);
  Future<void> sendVerification();
  Future<AccountSession> refreshSession();
  Future<void> updatePassword(String currentPassword, String newPassword);
  Future<UserProfile?> loadProfile(String uid);
  Future<void> saveProfile(UserProfile profile);
}

class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);
}

class FirebaseAuthService implements AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User get _user {
    final user = _auth.currentUser;
    if (user == null) throw const AuthFailure('Please sign in first.');
    return user;
  }

  @override
  Stream<AccountSession?> get sessions => _auth.userChanges().map(
    (user) => user == null ? null : AccountSession.fromUser(user),
  );

  @override
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<AccountSession> signUp(
    String email,
    String password,
    String owner,
    String store,
  ) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user!;
    try {
      await saveProfile(
        UserProfile(userId: user.uid, ownerName: owner, storeName: store),
      );
    } catch (_) {
      await _auth.signOut();
      throw const AuthFailure(
        'Account created, but the profile could not be saved. '
        'Sign in and complete your profile in Settings.',
      );
    }
    return AccountSession.fromUser(user);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> sendVerification() => _user.sendEmailVerification();

  @override
  Future<AccountSession> refreshSession() async {
    await _user.reload();
    return AccountSession.fromUser(_user);
  }

  @override
  Future<void> updatePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = _user;
    final email = user.email;
    if (email == null) throw const AuthFailure('Email is unavailable.');
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: currentPassword),
    );
    await user.updatePassword(newPassword);
  }

  @override
  Future<UserProfile?> loadProfile(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .get()
        .timeout(const Duration(seconds: 20));
    final data = snapshot.data();
    return data == null ? null : UserProfile.fromMap(uid, data);
  }

  @override
  Future<void> saveProfile(UserProfile profile) => _firestore
      .collection('users')
      .doc(profile.userId)
      .set(profile.toMap())
      .timeout(const Duration(seconds: 20));
}

String authErrorMessage(Object error) {
  if (error is AuthFailure) return error.message;
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Choose a stronger password (at least 6 characters).';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'network-request-failed':
        return 'Check your internet connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'requires-recent-login':
        return 'Please sign in again before changing your password.';
      case 'operation-not-allowed':
        return 'Email/password authentication is not enabled.';
    }
  }
  return 'Something went wrong. Please try again.';
}
