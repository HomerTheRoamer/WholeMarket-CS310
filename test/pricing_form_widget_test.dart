import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wholemarket/models/product.dart';
import 'package:wholemarket/screens/promotions/create_promotion_screen.dart';
import 'package:wholemarket/screens/pricing/add_competitor_price_screen.dart';

void main() {
  final products = [
    Product(
      id: 'product1',
      name: 'Milk',
      category: 'Dairy',
      sellingPrice: 100,
      unitCost: 60,
      stockQuantity: 20,
      expirationDate: DateTime.now().add(const Duration(days: 30)),
    ),
  ];

  testWidgets('Promotion form rejects missing product and discount', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: CreatePromotionScreen(products: products)),
    );

    final saveButton = find.widgetWithText(ElevatedButton, 'Save promotion');

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter a discount between 0 and 100'), findsOneWidget);

    expect(find.text('Select a product'), findsWidgets);

    expect(find.byType(CreatePromotionScreen), findsOneWidget);
  });

  testWidgets('Competitor form rejects a negative price', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AddCompetitorPriceScreen(products: products)),
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Milk').last);
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), 'Test Store');

    await tester.enterText(fields.at(1), '-50');

    final saveButton = find.widgetWithText(ElevatedButton, 'Save observation');

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid price greater than 0'), findsOneWidget);

    expect(find.byType(AddCompetitorPriceScreen), findsOneWidget);
  });
}
