import 'package:provider/provider.dart';

import '../../providers/product_provider.dart';

import 'package:flutter/material.dart';
import 'package:wholemarket/models/promotion.dart';
import 'package:wholemarket/providers/promotion_provider.dart';

import 'create_promotion_screen.dart';

import 'package:wholemarket/models/product.dart';

class PromotionPlannerScreen extends StatefulWidget {
  final bool initialShowActiveOnly;

  const PromotionPlannerScreen({super.key, this.initialShowActiveOnly = false});

  @override
  State<PromotionPlannerScreen> createState() => _PromotionPlannerScreenState();
}

class _PromotionPlannerScreenState extends State<PromotionPlannerScreen> {
  DateTime displayedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  late bool showActiveOnly;

  PromotionProvider get _promotionProvider => context.read<PromotionProvider>();
  List<Promotion> get promotions => _promotionProvider.promotions;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    showActiveOnly = widget.initialShowActiveOnly;
    _loadFilterPreference();
  }

  @override
  void didUpdateWidget(covariant PromotionPlannerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialShowActiveOnly != widget.initialShowActiveOnly) {
      if (widget.initialShowActiveOnly) {
        showActiveOnly = true;
      } else {
        _loadFilterPreference();
      }
    }
  }

  int _filterRevision = 0;

  Future<void> _loadFilterPreference() async {
    final revision = ++_filterRevision;
    final saved = await _promotionProvider.loadActiveOnlyPreference();

    if (!mounted || revision != _filterRevision) return;
    if (widget.initialShowActiveOnly) return;

    setState(() => showActiveOnly = saved);
  }

  Future<void> _changeFilter(bool value) async {
    _filterRevision++;

    setState(() => showActiveOnly = value);

    final success = await _promotionProvider.saveActiveOnlyPreference(value);

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save filter preference.')),
      );
    }
  }

  Future<void> _savePromotion(Promotion promotion, String message) async {
    setState(() => _isSaving = true);
    final success = await _promotionProvider.savePromotion(promotion);
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? message : 'Could not save promotion.')),
    );
  }

  Future<void> _deletePromotion(String id) async {
    setState(() => _isSaving = true);
    final success = await _promotionProvider.deletePromotion(id);
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Promotion deleted.' : 'Could not delete promotion.',
        ),
      ),
    );
  }

  void _previousMonth() {
    setState(() {
      displayedMonth = DateTime(displayedMonth.year, displayedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      displayedMonth = DateTime(displayedMonth.year, displayedMonth.month + 1);
    });
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }

  Widget _buildCalendar(List<Product> products) {
    final firstDay = DateTime(displayedMonth.year, displayedMonth.month, 1);

    final daysInMonth = DateTime(
      displayedMonth.year,
      displayedMonth.month + 1,
      0,
    ).day;

    // Monday = 1, Sunday = 7
    final emptyDays = firstDay.weekday - 1;
    final totalCells = emptyDays + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: _previousMonth,
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '${_monthName(displayedMonth.month)} '
              '${displayedMonth.year}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: _nextMonth,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
              Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 8),

        // Calendar day grid
        Column(
          children: List.generate(rowCount, (rowIndex) {
            return Row(
              children: List.generate(7, (columnIndex) {
                final cellIndex = rowIndex * 7 + columnIndex;
                final dayNumber = cellIndex - emptyDays + 1;

                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const Expanded(child: SizedBox(height: 44));
                }

                final date = DateTime(
                  displayedMonth.year,
                  displayedMonth.month,
                  dayNumber,
                );

                final today = DateTime.now();
                final isToday =
                    date.year == today.year &&
                    date.month == today.month &&
                    date.day == today.day;

                final hasPromotion = promotions.any((promotion) {
                  if (!_promotionProvider.hasValidTarget(promotion, products)) {
                    return false;
                  }
                  final start = promotion.startDate;
                  final end = promotion.endDate;

                  return !date.isBefore(start) && !date.isAfter(end);
                });

                return Expanded(
                  child: Container(
                    height: 44,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: hasPromotion
                          ? Theme.of(context).colorScheme.primary
                          : isToday
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$dayNumber',
                      style: TextStyle(
                        fontWeight: isToday
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: hasPromotion
                            ? Theme.of(context).colorScheme.onPrimary
                            : isToday
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<PromotionProvider>();
    final inventory = context.watch<ProductProvider>();
    final products = inventory.products;
    final visiblePromotions = showActiveOnly
        ? _promotionProvider.activePromotionsFor(products)
        : promotions;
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
                      if (Navigator.of(context).canPop())
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new),
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      Expanded(
                        child: Text(
                          'Promotion planner',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  const Text('Plan and manage your promotions'),

                  const SizedBox(height: 24),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _buildCalendar(products),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          showActiveOnly
                              ? 'Active offers'
                              : 'Scheduled promotions',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () => _changeFilter(!showActiveOnly),
                        child: Text(
                          showActiveOnly ? 'Show all' : 'Active only',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: inventory.isLoading || _promotionProvider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : (inventory.errorMessage ??
                                  _promotionProvider.errorMessage) !=
                              null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  (inventory.errorMessage ??
                                      _promotionProvider.errorMessage)!,
                                ),
                                TextButton(
                                  onPressed: () {
                                    inventory.loadProducts();
                                    _promotionProvider.loadPromotions();
                                  },
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : visiblePromotions.isEmpty
                        ? Center(
                            child: Text(
                              showActiveOnly ? 'No active promotions today.' : 'No promotions scheduled yet.\nCreate your first promotion!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: visiblePromotions.length,
                            itemBuilder: (context, index) {
                              final promotion = visiblePromotions[index];

                              return Card(
                                child: ListTile(
                                  title: Text(
                                    promotion.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(promotion.dates),

                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          '${promotion.discount.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')}% OFF',
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),

                                      IconButton(
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                        tooltip: 'Edit promotion',
                                        onPressed:
                                            _isSaving ||
                                                inventory.isLoading ||
                                                inventory.errorMessage !=
                                                    null ||
                                                _promotionProvider.isLoading ||
                                                _promotionProvider
                                                        .errorMessage !=
                                                    null
                                            ? null
                                            : () async {
                                                final updatedPromotion =
                                                    await Navigator.push<
                                                      Promotion
                                                    >(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            CreatePromotionScreen(
                                                              products:
                                                                  products,
                                                              existingPromotion:
                                                                  promotion,
                                                              existingPromotions:
                                                                  promotions,
                                                            ),
                                                      ),
                                                    );

                                                if (!context.mounted) return;

                                                if (updatedPromotion != null) {
                                                  await _savePromotion(
                                                    updatedPromotion,
                                                    'Promotion updated successfully!',
                                                  );
                                                }
                                              },
                                      ),

                                      IconButton(
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                        ),
                                        tooltip: 'Delete promotion',
                                        onPressed:
                                            _isSaving ||
                                                inventory.isLoading ||
                                                inventory.errorMessage !=
                                                    null ||
                                                _promotionProvider.isLoading ||
                                                _promotionProvider
                                                        .errorMessage !=
                                                    null
                                            ? null
                                            : () async {
                                                final shouldDelete = await showDialog<bool>(
                                                  context: context,
                                                  builder: (dialogContext) =>
                                                      AlertDialog(
                                                        title: const Text(
                                                          'Delete promotion?',
                                                        ),
                                                        content: const Text(
                                                          'Are you sure you want to delete this promotion?',
                                                        ),
                                                        actions: [
                                                          TextButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                  dialogContext,
                                                                  false,
                                                                ),
                                                            child: const Text(
                                                              'Cancel',
                                                            ),
                                                          ),
                                                          TextButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                  dialogContext,
                                                                  true,
                                                                ),
                                                            child: const Text(
                                                              'Delete',
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                );

                                                if (!mounted) return;

                                                if (shouldDelete == true) {
                                                  await _deletePromotion(
                                                    promotion.id,
                                                  );
                                                }
                                              },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed:
                        _isSaving ||
                            inventory.isLoading ||
                            inventory.errorMessage != null ||
                            _promotionProvider.isLoading ||
                            _promotionProvider.errorMessage != null
                        ? null
                        : () async {
                            final promotion = await Navigator.push<Promotion>(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CreatePromotionScreen(
                                  products: products,
                                  existingPromotions: promotions,
                                ),
                              ),
                            );

                            if (!context.mounted) return;

                            if (promotion != null) {
                              await _savePromotion(
                                promotion,
                                'Promotion added to planner!',
                              );
                            }
                          },
                    icon: const Icon(Icons.add),
                    label: const Text('Create promotion'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
