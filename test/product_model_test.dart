import 'package:flutter_test/flutter_test.dart';
import 'package:wholemarket/models/product.dart';

void main() {
  test('fromMap uses default values for missing or wrong fields', () {
    final product = Product.fromMap({
      'id': 5,
      'name': '   ',
      'selling_price': 'abc',
      'stock_quantity': null,
      'expiration_date': 'not a date',
    });

    expect(product.id, '5');
    expect(product.name, 'Unnamed product');
    expect(product.category, 'Other');
    expect(product.sellingPrice, 0);
    expect(product.stockQuantity, 0);
    expect(product.season, 'All Year');
  });

  test('toMap and fromMap give back the same product', () {
    final product = Product(
      id: 'p1',
      userId: 'u1',
      name: 'Milk',
      category: 'Dairy',
      sellingPrice: 25.5,
      unitCost: 18,
      stockQuantity: 12,
      expirationDate: DateTime(2027, 1, 10),
      season: 'Winter',
    );

    final copy = Product.fromMap(product.toMap());

    expect(copy.name, 'Milk');
    expect(copy.sellingPrice, 25.5);
    expect(copy.stockQuantity, 12);
    expect(copy.expirationDate, DateTime(2027, 1, 10));
    expect(copy.season, 'Winter');
  });

  test('expiry status is calculated from the date', () {
    final today = DateTime.now();
    final product = Product(
      id: 'p2',
      name: 'Yogurt',
      category: 'Dairy',
      sellingPrice: 10,
      unitCost: 7,
      stockQuantity: 3,
      expirationDate: today.add(const Duration(days: 3)),
    );
    final old = product.copyWith(
      expirationDate: today.subtract(const Duration(days: 2)),
    );

    expect(product.isExpiringSoon, isTrue);
    expect(product.isExpired, isFalse);
    expect(old.isExpired, isTrue);
  });
}