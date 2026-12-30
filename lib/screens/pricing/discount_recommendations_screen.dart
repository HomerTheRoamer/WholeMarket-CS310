import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/product_provider.dart';

import 'competitor_comparison_screen.dart';

import 'package:wholemarket/screens/promotions/promotion_planner_screen.dart';

import 'package:wholemarket/models/product.dart';
import 'package:wholemarket/services/discount_service.dart';

class DiscountRecommendationsScreen extends StatelessWidget {
  final String? productId;

  const DiscountRecommendationsScreen({super.key, this.productId});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final products = productId == null
        ? List<Product>.of(provider.products)
        : provider.products
              .where((product) => product.id == productId)
              .toList();

    // Recommended products first, highest discount on top. Expired ones last.
    double sortValue(Product product) {
      if (product.isExpired) return -1;
      final discount = DiscountService.recommendedDiscount(
        daysLeft: product.daysUntilExpiration,
        peakSeason: product.peakSeason,
        today: DateTime.now(),
      );
      if (provider.isSuggestionHandled(product.id, discount)) return 0;
      return discount;
    }

    products.sort((a, b) => sortValue(b).compareTo(sortValue(a)));
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Screen title
                  Text(
                    'Pricing insights',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),

                  const SizedBox(height: 4),

                  const Text('Rules-based suggestions'),

                  const SizedBox(height: 24),

                  // Pricing tabs
                  Row(
                    children: [
                      Expanded(
                        child: Chip(
                          label: const Text('Recommendations'),
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primaryContainer,
                          side: BorderSide.none,
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: ActionChip(
                          label: const Text('Compare prices'),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const CompetitorComparisonScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Text(
                    '${products.length} products',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),

                  const SizedBox(height: 12),

                  // Dynamic product list
                  Expanded(
                    child: provider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : provider.errorMessage != null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(provider.errorMessage!),
                                TextButton(
                                  onPressed: provider.loadProducts,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : products.isEmpty
                        ? Center(
                            child: Text(
                              'No products available.\n'
                              'Add products to see discount recommendations.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final product = products[index];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _buildProductCard(
                                  context,
                                  product,
                                  provider,
                                ),
                              );
                            },
                          ),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PromotionPlannerScreen(),
                        ),
                      );
                    },

                    child: const Text('Plan a promotion'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    Product product,
    ProductProvider provider,
  ) {
    final daysLeft = product.daysUntilExpiration;

    final expiryDiscount = DiscountService.expirationDiscount(daysLeft);

    final seasonDiscount = DiscountService.seasonalDiscount(
      product.peakSeason,
      DiscountService.currentSeason(DateTime.now()),
    );

    final suggestedDiscount = DiscountService.recommendedDiscount(
      daysLeft: daysLeft,
      peakSeason: product.peakSeason,
      today: DateTime.now(),
    );

    final priceChanged = provider.isSuggestionHandled(
      product.id,
      suggestedDiscount,
    );

    final discount = priceChanged ? 0.0 : suggestedDiscount;

    final discountedPrice = DiscountService.discountedPrice(
      product.sellingPrice,
      discount,
    );

    final isAboveCost = DiscountService.isAboveCost(
      product.sellingPrice,
      product.unitCost,
      discount,
    );

    String reason;

    if (product.isExpired) {
      reason =
          'This product has expired. '
          'It is not eligible for promotion.';
    } else if (priceChanged) {
      reason =
          'The price was changed after this suggestion, '
          'so no new discount is suggested for now.';
    } else if (discount == 0) {
      reason = 'No promotion is currently recommended.';
    } else if (expiryDiscount >= seasonDiscount) {
      reason =
          'This product is approaching its expiration '
          'date. A discount may help reduce waste.';
    } else {
      reason =
          'This product is outside its peak season. '
          'A promotion may help increase demand.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product name
            Text(
              product.name,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              product.category,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 12),

            // Expiration information
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                product.isExpired ? 'Expired' : '$daysLeft days left',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onTertiaryContainer,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Suggested discount
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Suggested discount'),

                Text(
                  product.isExpired
                      ? 'Not eligible'
                      : '${discount.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')}%',
                  style: TextStyle(
                    color: product.isExpired
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.primary,
                    fontSize: product.isExpired ? 14 : 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Current and suggested prices
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Current price'),
                Text('${product.sellingPrice.toStringAsFixed(2)} TL'),
              ],
            ),

            if (!product.isExpired) ...[
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Suggested price'),

                  Text(
                    '${discountedPrice.toStringAsFixed(2)} TL',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 14),

            const Divider(),

            const SizedBox(height: 8),

            const Text(
              'Why this suggestion?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(reason, style: const TextStyle(fontSize: 13)),

            if (!product.isExpired && discount > 0 && !isAboveCost) ...[
              const SizedBox(height: 10),

              Text(
                'Warning: Suggested price is below unit cost.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
