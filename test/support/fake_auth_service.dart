import 'dart:async';

import 'package:wholemarket/models/user_profile.dart';
import 'package:wholemarket/services/auth_service.dart';

class FakeAuthService implements AuthService {
  final controller = StreamController<AccountSession?>.broadcast();
  AccountSession? current;
  final profiles = <String, UserProfile>{};
  bool resetSent = false;

  @override
  Stream<AccountSession?> get sessions => controller.stream;

  @override
  Future<void> signIn(String email, String password) async {
    if (password != 'correct-password') {
      throw const AuthFailure('Incorrect email or password.');
    }
    current = AccountSession(email, email, false);
    controller.add(current);
  }

  @override
  Future<AccountSession> signUp(
    String email,
    String password,
    String owner,
    String store,
  ) async {
    current = AccountSession(email, email, false);
    controller.add(current);
    await saveProfile(
      UserProfile(userId: email, ownerName: owner, storeName: store),
    );
    return current!;
  }

  @override
  Future<void> signOut() async {
    current = null;
    controller.add(null);
  }

  @override
  Future<UserProfile?> loadProfile(String uid) async => profiles[uid];

  @override
  Future<void> saveProfile(UserProfile profile) async {
    profiles[profile.userId] = profile;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    resetSent = true;
  }

  @override
  Future<void> sendVerification() async {}

  @override
  Future<AccountSession> refreshSession() async {
    final session = current!;
    current = AccountSession(session.uid, session.email, true);
    controller.add(current);
    return current!;
  }

  @override
  Future<void> updatePassword(
    String currentPassword,
    String newPassword,
  ) async {}
}
