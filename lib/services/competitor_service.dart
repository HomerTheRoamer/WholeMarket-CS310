import '../database/database_helper.dart';
import '../models/competitor_observation.dart';

class CompetitorService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<CompetitorObservation>> fetchObservations() {
    return _db.getCompetitorObservations();
  }

  Future<void> saveObservation(CompetitorObservation observation) {
    return _db.insertCompetitorObservation(observation);
  }

  Future<void> updateObservation(CompetitorObservation observation) {
    return _db.updateCompetitorObservation(observation);
  }

  Future<void> deleteObservation(String id) {
    return _db.deleteCompetitorObservation(id);
  }
}
