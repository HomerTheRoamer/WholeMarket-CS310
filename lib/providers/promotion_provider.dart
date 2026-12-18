import 'package:flutter/foundation.dart';

import '../models/promotion.dart';
import '../services/promotion_service.dart';

class PromotionProvider extends ChangeNotifier {
  final PromotionService _service = PromotionService();

  List<Promotion> _promotions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Promotion> get promotions => _promotions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Promotion> get activePromotions {
    return _promotions.where((promotion) => promotion.isActive).toList();
  }

  Future<void> loadPromotions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _promotions = await _service.fetchPromotions();
    } catch (e) {
      _errorMessage = 'Could not load promotions.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> savePromotion(Promotion promotion) async {
    try {
      await _service.savePromotion(promotion);

      final index = _promotions.indexWhere((p) => p.id == promotion.id);

      if (index == -1) {
        _promotions.add(promotion);
      } else {
        _promotions[index] = promotion;
      }

      _promotions.sort((a, b) => a.startDate.compareTo(b.startDate));

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deletePromotion(String id) async {
    try {
      await _service.deletePromotion(id);

      _promotions.removeWhere((promotion) => promotion.id == id);

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
