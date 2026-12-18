import 'package:provider/provider.dart';

import '../../providers/product_provider.dart';

import 'package:flutter/material.dart';

import 'add_competitor_price_screen.dart';

import 'package:wholemarket/models/competitor_observation.dart';
import 'package:wholemarket/providers/competitor_provider.dart';

class CompetitorComparisonScreen extends StatefulWidget {
  const CompetitorComparisonScreen({super.key});

  @override
  State<CompetitorComparisonScreen> createState() =>
      _CompetitorComparisonScreenState();
}

class _CompetitorComparisonScreenState
    extends State<CompetitorComparisonScreen> {
  CompetitorProvider get _competitorProvider =>
      context.read<CompetitorProvider>();
  List<CompetitorObservation> get observations =>
      _competitorProvider.observations;
  bool _isSaving = false;

  Future<void> _deleteObservation(CompetitorObservation observation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete observation?'),
        content: Text('Remove the price recorded for ${observation.store}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _isSaving = true);
    final deleted = await _competitorProvider.deleteObservation(observation.id);
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted ? 'Observation deleted.' : 'Could not delete observation.',
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<ProductProvider>();
    final products = inventory.products;
    context.watch<CompetitorProvider>();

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
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new),
                        tooltip: 'Back to recommendations',
                      ),
                      Expanded(
                        child: Text(
                          'Price comparison',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  const Text('Manual observations'),

                  const SizedBox(height: 24),

                  // Pricing tabs
                  Row(
                    children: [
                      Expanded(
                        child: ActionChip(
                          label: const Text('Recommendations'),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Chip(
                          label: const Text('Compare prices'),
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primaryContainer,
                          side: BorderSide.none,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    '${observations.length} price observations',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),

                  const SizedBox(height: 12),

                  // Scrollable competitor observations
                  Expanded(
                    child: inventory.isLoading || _competitorProvider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : (inventory.errorMessage ??
                                  _competitorProvider.errorMessage) !=
                              null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  (inventory.errorMessage ??
                                      _competitorProvider.errorMessage)!,
                                ),
                                TextButton(
                                  onPressed: () {
                                    inventory.loadProducts();
                                    _competitorProvider.loadObservations();
                                  },
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : observations.isEmpty
                        ? Center(
                            child: Text(
                              'No competitor prices yet.\n'
                              'Add your first observation!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: observations.length,
                            itemBuilder: (context, index) {
                              final observation = observations[index];

                              final matchingProducts = products.where(
                                (item) => item.id == observation.productId,
                              );
                              final product = matchingProducts.isEmpty
                                  ? null
                                  : matchingProducts.first;
                              final competitorPrice = observation.price;
                              final difference = product == null
                                  ? null
                                  : product.sellingPrice - competitorPrice;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product?.name ??
                                              'Product unavailable',
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Text(
                                          observation.store,
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                            fontSize: 12,
                                          ),
                                        ),

                                        const SizedBox(height: 18),

                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text('Your price'),
                                            Text(
                                              product == null
                                                  ? 'Unavailable'
                                                  : '${product.sellingPrice.toStringAsFixed(2)} TL',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 12),

                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text('Competitor price'),
                                            Text(
                                              '${competitorPrice.toStringAsFixed(2)} TL',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 12),

                                        const Divider(),

                                        const SizedBox(height: 8),

                                        Text(
                                          difference == null
                                              ? 'Price comparison unavailable.'
                                              : difference > 0
                                              ? 'Your price is ${difference.toStringAsFixed(2)} TL higher.'
                                              : difference < 0
                                              ? 'Your price is ${difference.abs().toStringAsFixed(2)} TL lower.'
                                              : 'Both prices are equal.',
                                          style: const TextStyle(fontSize: 13),
                                        ),

                                        const SizedBox(height: 8),

                                        Text(
                                          'Observed on ${_formatDate(observation.date)}',
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                            fontSize: 12,
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton.icon(
                                            onPressed: _isSaving
                                                ? null
                                                : () => _deleteObservation(
                                                    observation,
                                                  ),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                            ),
                                            label: const Text('Delete'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Values are manually entered and dated.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed:
                        _isSaving ||
                            inventory.isLoading ||
                            inventory.errorMessage != null ||
                            products.isEmpty ||
                            _competitorProvider.isLoading ||
                            _competitorProvider.errorMessage != null
                        ? null
                        : () async {
                            final observation =
                                await Navigator.push<CompetitorObservation>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AddCompetitorPriceScreen(
                                          products: products,
                                        ),
                                  ),
                                );

                            if (!context.mounted) return;

                            if (observation != null) {
                              setState(() => _isSaving = true);
                              final success = await _competitorProvider
                                  .saveObservation(observation);
                              if (!mounted) return;
                              setState(() => _isSaving = false);
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    success
                                        ? 'Competitor price added successfully!'
                                        : 'Could not save competitor price.',
                                  ),
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.add),
                    label: const Text('Add competitor price'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
