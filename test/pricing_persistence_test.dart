import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wholemarket/database/database_helper.dart';
import 'package:wholemarket/models/promotion.dart';
import 'package:wholemarket/models/competitor_observation.dart';
import 'package:wholemarket/services/promotion_service.dart';
import 'package:wholemarket/services/competitor_service.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    tempDir = await Directory.systemTemp.createTemp('pricing-test');

    await databaseFactory.setDatabasesPath(tempDir.path);
  });

  tearDownAll(() async {
    final db = await DatabaseHelper.instance.database;
    await db.close();
    await tempDir.delete(recursive: true);
  });

  Promotion createPromotion(double discount) {
    return Promotion(
      id: 'promo1',
      type: 'Product',
      productId: 'product1',
      name: 'Milk',
      discount: discount,
      startDate: DateTime(2027, 1, 1),
      endDate: DateTime(2027, 1, 5),
    );
  }

  CompetitorObservation createObservation(double price) {
    return CompetitorObservation(
      id: 'obs1',
      productId: 'product1',
      store: 'Test Store',
      price: price,
      date: DateTime(2027, 1, 1),
    );
  }

  test('Promotion records support create read update and delete', () async {
    final service = PromotionService('promotion-user');

    expect(await service.fetchPromotions(), isEmpty);

    await service.savePromotion(createPromotion(10));

    final restoredService = PromotionService('promotion-user');

    final created = await restoredService.fetchPromotions();

    expect(created.length, 1);
    expect(created.single.name, 'Milk');
    expect(created.single.discount, 10);

    await service.savePromotion(createPromotion(20));

    final updated = await service.fetchPromotions();

    expect(updated.length, 1);
    expect(updated.single.discount, 20);

    await service.deletePromotion('promo1');

    expect(await service.fetchPromotions(), isEmpty);
  });

  test('Competitor records support create read update and delete', () async {
    final service = CompetitorService('competitor-user');

    expect(await service.fetchObservations(), isEmpty);

    await service.saveObservation(createObservation(80));

    final restoredService = CompetitorService('competitor-user');

    final created = await restoredService.fetchObservations();

    expect(created.length, 1);
    expect(created.single.price, 80);
    expect(created.single.store, 'Test Store');

    await service.saveObservation(createObservation(90));

    final updated = await service.fetchObservations();

    expect(updated.length, 1);
    expect(updated.single.price, 90);

    await service.deleteObservation('obs1');

    expect(await service.fetchObservations(), isEmpty);
  });

  test('Pricing records with identical IDs remain user scoped', () async {
    final promoA = PromotionService('user-a');
    final promoB = PromotionService('user-b');

    final competitorA = CompetitorService('user-a');
    final competitorB = CompetitorService('user-b');

    await promoA.savePromotion(createPromotion(10));
    await promoB.savePromotion(createPromotion(25));

    await competitorA.saveObservation(createObservation(80));
    await competitorB.saveObservation(createObservation(95));

    expect((await promoA.fetchPromotions()).single.discount, 10);

    expect((await promoB.fetchPromotions()).single.discount, 25);

    expect((await competitorA.fetchObservations()).single.price, 80);

    expect((await competitorB.fetchObservations()).single.price, 95);

    await promoA.deletePromotion('promo1');
    await competitorA.deleteObservation('obs1');

    expect(await promoA.fetchPromotions(), isEmpty);
    expect(await competitorA.fetchObservations(), isEmpty);

    expect((await promoB.fetchPromotions()).length, 1);
    expect((await competitorB.fetchObservations()).length, 1);
  });
}
