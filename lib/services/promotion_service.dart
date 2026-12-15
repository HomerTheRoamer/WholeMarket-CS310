import '../database/database_helper.dart';
import '../models/promotion.dart';

class PromotionService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<Promotion>> fetchPromotions() {
    return _db.getPromotions();
  }

  Future<void> savePromotion(Promotion promotion) {
    return _db.insertPromotion(promotion);
  }

  Future<void> updatePromotion(Promotion promotion) {
    return _db.updatePromotion(promotion);
  }

  Future<void> deletePromotion(String id) {
    return _db.deletePromotion(id);
  }
}
