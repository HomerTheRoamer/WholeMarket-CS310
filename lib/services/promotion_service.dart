import '../database/database_helper.dart';
import '../models/promotion.dart';

class PromotionService {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final String userId;

  PromotionService(this.userId);

  Future<List<Promotion>> fetchPromotions() {
    return _db.getPromotions(userId);
  }

  Future<void> savePromotion(Promotion promotion) {
    return _db.insertPromotion(userId, promotion);
  }

  Future<void> deletePromotion(String id) {
    return _db.deletePromotion(userId, id);
  }
}
