import 'session_notifier.dart';

import '../models/competitor_observation.dart';
import '../services/competitor_service.dart';

class CompetitorProvider extends SessionNotifier {
  final CompetitorService _service;

  CompetitorProvider(String userId) : _service = CompetitorService(userId);

  List<CompetitorObservation> _observations = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<CompetitorObservation> get observations =>
      List.unmodifiable(_observations);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadObservations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _observations = await _service.fetchObservations();
    } catch (e) {
      _errorMessage = 'Could not load competitor observations.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> saveObservation(CompetitorObservation observation) async {
    try {
      await _service.saveObservation(observation);

      final index = _observations.indexWhere(
        (item) => item.id == observation.id,
      );

      if (index == -1) {
        _observations.add(
          CompetitorObservation.fromMap({
            ...observation.toMap(),
            'user_id': _service.userId,
          }),
        );
      } else {
        _observations[index] = CompetitorObservation.fromMap({
          ...observation.toMap(),
          'user_id': _service.userId,
        });
      }

      _observations.sort((a, b) => b.date.compareTo(a.date));

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteObservation(String id) async {
    try {
      await _service.deleteObservation(id);

      _observations.removeWhere((observation) => observation.id == id);

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
