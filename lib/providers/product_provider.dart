import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'session_notifier.dart';

import '../models/product.dart';
import '../services/discount_service.dart';
import '../services/product_service.dart';

class ProductProvider extends SessionNotifier {
  final ProductService _service;

  ProductProvider(String userId) : _service = ProductService(userId);

  List<Product> _products = [];
  List<String> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;

  // productId -> suggested discount at the moment the price was changed.
  Map<String, double> _changedSuggestions = {};

  List<Product> get products => List.unmodifiable(_products);
  List<String> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Product> get expiringSoonProducts {
    return _products.where((product) => product.isExpiringSoon).toList();
  }

  List<Product> get expiredProducts {
    return _products.where((product) => product.isExpired).toList();
  }

  Product? getProductById(String id) {
    for (final product in _products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }

  bool isSuggestionHandled(String productId, double discount) {
    final saved = _changedSuggestions[productId];
    return saved != null && discount <= saved;
  }

  String get _changedSuggestionsKey =>
      'changed_suggestions_${_service.userId}';

  Future<void> _loadChangedSuggestions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_changedSuggestionsKey);
      if (text == null) return;

      final data = jsonDecode(text) as Map<String, dynamic>;
      _changedSuggestions = data.map(
            (id, value) => MapEntry(id, (value as num).toDouble()),
      );
    } catch (e) {
      _changedSuggestions = {};
    }
  }

  Future<void> _saveChangedSuggestions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _changedSuggestionsKey,
        jsonEncode(_changedSuggestions),
      );
    } catch (e) {
      // The suggestion list is only a convenience, so a failure is ignored.
    }
  }

  Future<void> _rememberPriceChange(
      Product oldProduct,
      Product newProduct,
      ) async {
    if (oldProduct.sellingPrice == newProduct.sellingPrice) return;

    final discount = DiscountService.recommendedDiscount(
      daysLeft: newProduct.daysUntilExpiry,
      peakSeason: newProduct.season,
      today: DateTime.now(),
    );

    if (discount > 0) {
      _changedSuggestions[newProduct.id] = discount;
    } else {
      _changedSuggestions.remove(newProduct.id);
    }
    await _saveChangedSuggestions();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _service.fetchProducts();
      _categories = await _service.fetchCategories();
      await _loadChangedSuggestions();
    } catch (e) {
      _errorMessage = 'Could not load products.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> saveProduct(Product product) async {
    try {
      await _service.saveProduct(product);

      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        await _rememberPriceChange(_products[index], product);
      }
      if (index == -1) {
        _products.add(
          Product.fromMap({...product.toMap(), 'user_id': _service.userId}),
        );
      } else {
        _products[index] = Product.fromMap({
          ...product.toMap(),
          'user_id': _service.userId,
        });
      }
      _products.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      await _service.deleteProduct(id);
      _products.removeWhere((product) => product.id == id);
      if (_changedSuggestions.remove(id) != null) {
        await _saveChangedSuggestions();
      }
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addCategory(String name) async {
    final category = name.trim();
    if (category.isEmpty) return false;

    try {
      await _service.addCategory(category);

      final exists = _categories.any(
            (c) => c.toLowerCase() == category.toLowerCase(),
      );
      if (!exists) {
        _categories.add(category);
      }

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}