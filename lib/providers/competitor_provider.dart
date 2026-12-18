import 'package:flutter/foundation.dart';

import '../models/competitor_observation.dart';
import '../services/competitor_service.dart';

class CompetitorProvider extends ChangeNotifier {
  final CompetitorService _service = CompetitorService();

  List<CompetitorObservation> _observations = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CompetitorObservation> get observations => _observations;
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
        _observations.add(observation);
      } else {
        _observations[index] = observation;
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
