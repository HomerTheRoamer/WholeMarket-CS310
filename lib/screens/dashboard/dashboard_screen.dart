import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/discount_service.dart';

import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/promotion_provider.dart';
import '../../providers/competitor_provider.dart';
import '../../models/product.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onAddProduct;
  final VoidCallback onViewPricing;
  final VoidCallback onExpiringSoon;
  final VoidCallback onActiveOffers;
  final VoidCallback onPriceGaps;
  final VoidCallback onSuggestions;
  final VoidCallback? onProfile;

  const DashboardScreen({
    super.key,
    required this.onAddProduct,
    required this.onViewPricing,
    required this.onExpiringSoon,
    required this.onActiveOffers,
    required this.onPriceGaps,
    required this.onSuggestions,
    this.onProfile,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<void> _loadProducts() async {
    await Future.wait([
      context.read<ProductProvider>().loadProducts(),
      context.read<PromotionProvider>().loadPromotions(),
      context.read<CompetitorProvider>().loadObservations(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<ProductProvider>();
    final promotions = context.watch<PromotionProvider>();
    final competitor = context.watch<CompetitorProvider>();
    final products = inventory.products;
    final isLoading =
        inventory.isLoading || promotions.isLoading || competitor.isLoading;
    final errorMessage =
        inventory.errorMessage ??
        promotions.errorMessage ??
        competitor.errorMessage;
    final activeOffers = promotions.activePromotionsFor(products).length;
    final byId = {for (final product in products) product.id: product};
    final priceGaps = competitor.observations.where((observation) {
      final product = byId[observation.productId];
      return product != null && observation.price < product.sellingPrice;
    }).length;
    final suggestions = products.where((product) {
      if (product.isExpired) return false;
      final discount = DiscountService.recommendedDiscount(
        daysLeft: product.daysUntilExpiry,
        peakSeason: product.season,
        today: DateTime.now(),
      );
      return discount > 0 &&
          !inventory.isSuggestionHandled(product.id, discount);
    }).length;

    final expiringSoon = products
        .where((product) => product.isExpiringSoon)
        .toList();

    final attentionProducts = products
        .where((product) => product.isExpired || product.isExpiringSoon)
        .toList();

    attentionProducts.sort(
      (a, b) => a.expirationDate.compareTo(b.expirationDate),
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: isLoading
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    TextButton(
                      onPressed: widget.onProfile,
                      child: const Text('Profile & settings'),
                    ),
                  ],
                ),
              )
            : errorMessage != null
            ? _buildErrorView(errorMessage)
            : RefreshIndicator(
                onRefresh: _loadProducts,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildHeader(),

                    const SizedBox(height: 8),

                    Text(
                      'Your store at a glance',
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 30),

                    Row(
                      children: [
                        Expanded(
                          child: _summaryCard(
                            'Expiring soon',
                            '${expiringSoon.length}',
                            Icons.access_time,
                            onTap: widget.onExpiringSoon,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _summaryCard(
                            'Active offers',
                            '$activeOffers',
                            Icons.local_offer_outlined,
                            onTap: widget.onActiveOffers,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _summaryCard(
                            'Price gaps',
                            '$priceGaps',
                            Icons.compare_arrows,
                            onTap: widget.onPriceGaps,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _summaryCard(
                            'Suggestions',
                            '$suggestions',
                            Icons.lightbulb_outline,
                            onTap: widget.onSuggestions,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    Text(
                      'Needs attention',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 14),

                    if (attentionProducts.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: _boxDecoration(),
                        child: Text(
                          'No products need attention.',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...attentionProducts.map(
                        (product) => _attentionCard(product),
                      ),

                    const SizedBox(height: 30),

                    Text(
                      'Quick actions',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: widget.onAddProduct,
                            icon: const Icon(Icons.add),
                            label: const Text('Add product'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .primary,
                              foregroundColor: Theme.of(context)
                                  .colorScheme
                                  .onPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: OutlinedButton(
                            onPressed: widget.onViewPricing,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Theme.of(context)
                                  .colorScheme
                                  .onSurface,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('View pricing'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildErrorView(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(errorMessage, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadProducts,
              child: const Text('Try again'),
            ),
            TextButton(
              onPressed: widget.onProfile,
              child: const Text('Profile & settings'),
            ),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _buildHeader() {
    final ownerName = context.watch<AuthProvider>().profile?.ownerName ?? '';
    final title = ownerName.isEmpty
        ? '${_greeting()}!'
        : '${_greeting()}, $ownerName';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: widget.onProfile,
          icon: const Icon(Icons.settings_outlined),
          label: const Text('Profile'),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        IconButton(
          tooltip: 'Refresh',
          onPressed: _loadProducts,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Widget _summaryCard(
    String title,
    String value,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          height: 115,
          padding: const EdgeInsets.all(15),
          decoration: _boxDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 17,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _attentionCard(Product product) {
    final expired = product.isExpired;
    final days = product.daysUntilExpiry;

    final String status;

    if (expired) {
      status = 'Expired';
    } else if (days == 0) {
      status = 'Expires today';
    } else if (days == 1) {
      status = '1 day left';
    } else {
      status = '$days days left';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _boxDecoration(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: expired
                  ? Theme.of(context).colorScheme.errorContainer
                  : Theme.of(context).colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: expired
                    ? Theme.of(context).colorScheme.onErrorContainer
                    : Theme.of(context).colorScheme.onTertiaryContainer,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              '${product.name} · '
              '${product.stockQuantity} units',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    final colors = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: colors.outlineVariant),
    );
  }
}
