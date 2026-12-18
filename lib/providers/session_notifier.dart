import 'package:flutter/foundation.dart';

// A database operation may finish after its signed-in session has been closed.
abstract class SessionNotifier extends ChangeNotifier {
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
