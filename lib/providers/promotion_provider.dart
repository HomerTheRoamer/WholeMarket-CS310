import 'session_notifier.dart';

import '../models/promotion.dart';
import '../services/promotion_service.dart';
import '../services/promotion_preferences_service.dart';
import '../models/product.dart';

class PromotionProvider extends SessionNotifier {
  final PromotionService _service;
  final PromotionPreferencesService _preferencesService;

  PromotionProvider(String userId)
    : _service = PromotionService(userId),
      _preferencesService = PromotionPreferencesService(userId);

  List<Promotion> _promotions = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Promotion> get promotions => List.unmodifiable(_promotions);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Promotion> get activePromotions {
    return _promotions.where((promotion) => promotion.isActive).toList();
  }

  bool hasValidTarget(Promotion promotion, List<Product> products) {
    if (promotion.type == 'Product') {
      return products.any((product) => product.id == promotion.productId);
    }

    if (promotion.type == 'Department') {
      return products.any((product) => product.category == promotion.category);
    }

    return true;
  }

  List<Promotion> activePromotionsFor(List<Product> products) {
    return activePromotions
        .where((promotion) => hasValidTarget(promotion, products))
        .toList();
  }

  Future<bool> loadActiveOnlyPreference() {
    return _preferencesService.loadActiveOnly();
  }

  Future<bool> saveActiveOnlyPreference(bool value) {
    return _preferencesService.saveActiveOnly(value);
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
        _promotions.add(
          Promotion.fromMap({...promotion.toMap(), 'user_id': _service.userId}),
        );
      } else {
        _promotions[index] = Promotion.fromMap({
          ...promotion.toMap(),
          'user_id': _service.userId,
        });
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
