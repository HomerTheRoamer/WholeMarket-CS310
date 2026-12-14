import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<Product> _products = [];
  List<String> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => _products;
  List<String> get categories => _categories;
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

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _service.fetchProducts();
      _categories = await _service.fetchCategories();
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
      if (index == -1) {
        _products.add(product);
      } else {
        _products[index] = product;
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