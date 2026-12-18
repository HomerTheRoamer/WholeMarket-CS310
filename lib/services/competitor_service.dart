import '../database/database_helper.dart';
import '../models/competitor_observation.dart';

class CompetitorService {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final String userId;

  CompetitorService(this.userId);

  Future<List<CompetitorObservation>> fetchObservations() {
    return _db.getCompetitorObservations(userId);
  }

  Future<void> saveObservation(CompetitorObservation observation) {
    return _db.insertCompetitorObservation(userId, observation);
  }

  Future<void> deleteObservation(String id) {
    return _db.deleteCompetitorObservation(userId, id);
  }
}
