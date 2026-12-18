import 'dart:async';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import 'session_notifier.dart';

class AuthProvider extends SessionNotifier {
  final AuthService _service;
  StreamSubscription<AccountSession?>? _subscription;
  AccountSession? _session;
  UserProfile? _profile;
  bool _initializing = true;
  bool _signingUp = false;
  bool _profileLoading = false;
  String? _sessionError;
  String? _profileError;

  AuthProvider(this._service) {
    _subscription = _service.sessions.listen(
      (session) {
        if (!_signingUp) _setSession(session);
      },
      onError: (Object error) {
        _initializing = false;
        _sessionError = authErrorMessage(error);
        notifyListeners();
      },
    );
  }

  AccountSession? get session => _session;
  String? get uid => _session?.uid;
  UserProfile? get profile => _profile;
  bool get initializing => _initializing;
  bool get profileLoading => _profileLoading;
  String? get sessionError => _sessionError;
  String? get profileError => _profileError;

  void _setSession(AccountSession? next) {
    final changed = uid != next?.uid;
    _session = next;
    _initializing = false;
    _sessionError = null;
    if (changed) {
      _profile = null;
      _profileError = null;
      _profileLoading = false;
      if (next != null) loadProfile();
    }
    notifyListeners();
  }

  Future<void> loadProfile() async {
    final currentUid = uid;
    if (currentUid == null) return;
    _profileLoading = true;
    _profileError = null;
    notifyListeners();
    try {
      final result = await _service.loadProfile(currentUid);
      if (uid == currentUid) _profile = result;
    } catch (_) {
      if (uid == currentUid) _profileError = 'Could not load your profile.';
    } finally {
      if (uid == currentUid) {
        _profileLoading = false;
        notifyListeners();
      }
    }
  }

  Future<String?> _perform(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (error) {
      return authErrorMessage(error);
    }
  }

  Future<String?> signIn(String email, String password) =>
      _perform(() => _service.signIn(email, password));

  Future<String?> signUp(
    String email,
    String password,
    String owner,
    String store,
  ) async {
    if (_signingUp) return 'Account creation is already in progress.';
    _signingUp = true;
    try {
      final session = await _service.signUp(email, password, owner, store);
      _setSession(session);
      return null;
    } catch (error) {
      return authErrorMessage(error);
    } finally {
      _signingUp = false;
    }
  }

  Future<String?> signOut() => _perform(() async {
    await _service.signOut();
    _setSession(null);
  });

  Future<String?> resetPassword(String email) =>
      _perform(() => _service.sendPasswordReset(email));

  Future<String?> sendVerification() => _perform(_service.sendVerification);

  Future<String?> checkVerification() => _perform(() async {
    final currentUid = uid;
    final result = await _service.refreshSession();
    if (uid == currentUid) _setSession(result);
  });

  Future<String?> updatePassword(String current, String next) =>
      _perform(() => _service.updatePassword(current, next));

  Future<String?> saveProfile(String owner, String store) async {
    final currentUid = uid;
    if (currentUid == null) return 'Please sign in first.';
    final updated = UserProfile(
      userId: currentUid,
      ownerName: owner,
      storeName: store,
    );
    return _perform(() async {
      await _service.saveProfile(updated);
      if (uid == currentUid) {
        _profile = updated;
        _profileError = null;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
