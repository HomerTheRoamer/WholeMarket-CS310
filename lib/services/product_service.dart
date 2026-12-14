import '../database/database_helper.dart';
import '../models/product.dart';

class ProductService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<Product>> fetchProducts() {
    return _db.getProducts();
  }

  Future<void> saveProduct(Product product) {
    return _db.insertProduct(product);
  }

  Future<void> deleteProduct(String id) {
    return _db.deleteProduct(id);
  }

  Future<List<String>> fetchCategories() {
    return _db.getCategories();
  }

  Future<void> addCategory(String name) {
    return _db.insertCategory(name);
  }
}