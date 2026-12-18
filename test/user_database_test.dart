import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wholemarket/database/database_helper.dart';
import 'package:wholemarket/models/product.dart';
import 'package:wholemarket/models/promotion.dart';
import 'package:wholemarket/models/competitor_observation.dart';

void main() {
  test(
    'version 2 migration retains old data and isolates CRUD by UID',
    () async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final dir = await Directory.systemTemp.createTemp('wholemarket-test');
      await databaseFactory.setDatabasesPath(dir.path);
      final old = await openDatabase(
        p.join(dir.path, 'wholemarket.db'),
        version: 2,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE products (id TEXT PRIMARY KEY, name TEXT NOT NULL, category TEXT NOT NULL, selling_price REAL NOT NULL, unit_cost REAL NOT NULL, stock_quantity INTEGER NOT NULL, expiration_date TEXT NOT NULL, season TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE categories (name TEXT PRIMARY KEY COLLATE NOCASE)',
          );
          await db.execute(
            'CREATE TABLE promotions (id TEXT PRIMARY KEY, user_id TEXT NOT NULL, type TEXT NOT NULL, product_id TEXT, category TEXT, name TEXT NOT NULL, discount REAL NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE competitor_observations (id TEXT PRIMARY KEY, user_id TEXT NOT NULL, product_id TEXT NOT NULL, store TEXT NOT NULL, price REAL NOT NULL, date TEXT NOT NULL)',
          );
          await db.insert('products', {
            'id': 'old',
            'name': 'Legacy',
            'category': 'Other',
            'selling_price': 10,
            'unit_cost': 5,
            'stock_quantity': 2,
            'expiration_date': '2027-01-01',
            'season': 'All Year',
          });
        },
      );
      await old.close();

      final db = DatabaseHelper.instance;
      final connection = await db.database;
      addTearDown(() async {
        await connection.close();
        await dir.delete(recursive: true);
      });
      expect(await db.getProducts('a'), isEmpty);
      expect(await db.getProducts('b'), isEmpty);
      expect(
        (await connection.query('products', where: "user_id = ''")).length,
        1,
      );

      final product = Product(
        id: 'same',
        name: 'Milk',
        category: 'Dairy',
        sellingPrice: 10,
        unitCost: 5,
        stockQuantity: 3,
        expirationDate: DateTime(2027, 1, 1),
      );
      await db.insertProduct('a', product);
      await db.insertProduct('b', product.copyWith(name: 'Bread'));
      await db.insertProduct('a', product.copyWith(stockQuantity: 7));
      expect((await db.getProducts('a')).single.stockQuantity, 7);
      expect((await db.getProducts('a')).single.userId, 'a');
      expect((await db.getProducts('b')).single.name, 'Bread');

      await db.insertCategory('a', 'Custom');
      expect(await db.getCategories('b'), isEmpty);
      expect(await db.getCategories('a'), ['Custom']);

      final promo = Promotion(
        id: 'p',
        type: 'Product',
        productId: 'same',
        name: 'Sale',
        discount: 10,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
      );
      await db.insertPromotion('a', promo);
      expect(await db.getPromotions('b'), isEmpty);
      await db.deletePromotion('b', 'p');
      expect((await db.getPromotions('a')).single.userId, 'a');

      final observation = CompetitorObservation(
        id: 'o',
        productId: 'same',
        store: 'Shop',
        price: 9,
        date: DateTime(2026, 12, 1),
      );
      await db.insertCompetitorObservation('a', observation);
      expect(await db.getCompetitorObservations('b'), isEmpty);
      await db.deleteCompetitorObservation('a', 'o');
      expect(await db.getCompetitorObservations('a'), isEmpty);

      await db.deleteProduct('a', 'same');
      expect(await db.getProducts('a'), isEmpty);
      expect((await db.getProducts('b')).single.name, 'Bread');
      await expectLater(db.getProducts(''), throwsStateError);
    },
  );
}
