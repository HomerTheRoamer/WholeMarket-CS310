import '../database/database_helper.dart';
import '../models/product.dart';

class ProductService {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final String userId;

  ProductService(this.userId);

  Future<List<Product>> fetchProducts() {
    return _db.getProducts(userId);
  }

  Future<void> saveProduct(Product product) {
    return _db.insertProduct(userId, product);
  }

  Future<void> deleteProduct(String id) {
    return _db.deleteProduct(userId, id);
  }

  Future<List<String>> fetchCategories() {
    return _db.getCategories(userId);
  }

  Future<void> addCategory(String name) {
    return _db.insertCategory(userId, name);
  }
}
