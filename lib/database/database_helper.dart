import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import '../models/promotion.dart';
import '../models/competitor_observation.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _opening;

  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    try {
      return await openDatabase(
        join(await getDatabasesPath(), 'wholemarket.db'),
        version: 3,
        onCreate: (db, _) => _createTables(db),
        onUpgrade: (db, oldVersion, _) async {
          if (oldVersion < 3) {
            await _upgradeToUserScopedTables(db, oldVersion);
          }
        },
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE products (
        id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        selling_price REAL NOT NULL,
        unit_cost REAL NOT NULL,
        stock_quantity INTEGER NOT NULL,
        expiration_date TEXT NOT NULL,
        season TEXT NOT NULL,
        PRIMARY KEY (user_id, id)
      )
    ''');
    await db.execute('''
      CREATE TABLE categories (
        user_id TEXT NOT NULL,
        name TEXT NOT NULL COLLATE NOCASE,
        PRIMARY KEY (user_id, name)
      )
    ''');
    await db.execute('''
      CREATE TABLE promotions (
        id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        type TEXT NOT NULL,
        product_id TEXT,
        category TEXT,
        name TEXT NOT NULL,
        discount REAL NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        PRIMARY KEY (user_id, id)
      )
    ''');
    await db.execute('''
      CREATE TABLE competitor_observations (
        id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        store TEXT NOT NULL,
        price REAL NOT NULL,
        date TEXT NOT NULL,
        PRIMARY KEY (user_id, id)
      )
    ''');
  }

  Future<void> _upgradeToUserScopedTables(Database db, int oldVersion) async {
    await db.execute('ALTER TABLE products RENAME TO old_products');
    await db.execute('ALTER TABLE categories RENAME TO old_categories');
    if (oldVersion >= 2) {
      await db.execute('ALTER TABLE promotions RENAME TO old_promotions');
      await db.execute(
        'ALTER TABLE competitor_observations RENAME TO old_observations',
      );
    }
    await _createTables(db);

    // Keep old records, but do not assign anonymous demo data to a new user.
    await db.execute("""
      INSERT INTO products
        (id, user_id, name, category, selling_price, unit_cost,
         stock_quantity, expiration_date, season)
      SELECT id, '', name, category, selling_price, unit_cost,
             stock_quantity, expiration_date, season FROM old_products
    """);
    await db.execute("""
      INSERT INTO categories (user_id, name)
      SELECT '', name FROM old_categories
    """);
    await db.execute('DROP TABLE old_products');
    await db.execute('DROP TABLE old_categories');
    if (oldVersion >= 2) {
      await db.execute('''
        INSERT INTO promotions
          (id, user_id, type, product_id, category, name, discount, start_date, end_date)
        SELECT id, user_id, type, product_id, category, name, discount, start_date, end_date
        FROM old_promotions
      ''');
      await db.execute('''
        INSERT INTO competitor_observations
          (id, user_id, product_id, store, price, date)
        SELECT id, user_id, product_id, store, price, date FROM old_observations
      ''');
      await db.execute('DROP TABLE old_promotions');
      await db.execute('DROP TABLE old_observations');
    }
  }

  void _checkUser(String userId) {
    if (userId.trim().isEmpty) {
      throw StateError('A signed-in user is required.');
    }
  }

  Future<List<Map<String, Object?>>> _read(
    String table,
    String userId,
    String orderBy,
  ) async {
    _checkUser(userId);
    return (await database).query(
      table,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: orderBy,
    );
  }

  Future<void> _save(
    String table,
    String userId,
    Map<String, Object?> values,
  ) async {
    _checkUser(userId);
    await (await database).insert(table, {
      ...values,
      'user_id': userId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> _delete(String table, String userId, String id) async {
    _checkUser(userId);
    await (await database).delete(
      table,
      where: 'user_id = ? AND id = ?',
      whereArgs: [userId, id],
    );
  }

  Future<List<Product>> getProducts(String userId) async => (await _read(
    'products',
    userId,
    'name COLLATE NOCASE ASC',
  )).map(Product.fromMap).toList();

  Future<void> insertProduct(String userId, Product product) =>
      _save('products', userId, product.toMap());

  Future<void> deleteProduct(String userId, String id) =>
      _delete('products', userId, id);

  Future<List<String>> getCategories(String userId) async => (await _read(
    'categories',
    userId,
    'name COLLATE NOCASE ASC',
  )).map((row) => row['name'] as String).toList();

  Future<void> insertCategory(String userId, String name) async {
    _checkUser(userId);
    if (name.trim().isEmpty) return;
    await (await database).insert('categories', {
      'user_id': userId,
      'name': name.trim(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Promotion>> getPromotions(String userId) async => (await _read(
    'promotions',
    userId,
    'start_date ASC',
  )).map(Promotion.fromMap).toList();

  Future<void> insertPromotion(String userId, Promotion promotion) =>
      _save('promotions', userId, promotion.toMap());

  Future<void> deletePromotion(String userId, String id) =>
      _delete('promotions', userId, id);

  Future<List<CompetitorObservation>> getCompetitorObservations(
    String userId,
  ) async => (await _read(
    'competitor_observations',
    userId,
    'date DESC',
  )).map(CompetitorObservation.fromMap).toList();

  Future<void> insertCompetitorObservation(
    String userId,
    CompetitorObservation observation,
  ) => _save('competitor_observations', userId, observation.toMap());

  Future<void> deleteCompetitorObservation(String userId, String id) =>
      _delete('competitor_observations', userId, id);
}
