class CompetitorObservation {
  final String id;
  final String userId;
  final String productId;
  final String store;
  final double price;
  final DateTime date;

  CompetitorObservation({
    required this.id,
    this.userId = '',
    required this.productId,
    required this.store,
    required this.price,
    required this.date,
  });

  factory CompetitorObservation.fromMap(Map<String, dynamic> map) {
    return CompetitorObservation(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      productId: map['product_id']?.toString() ?? '',
      store: map['store']?.toString() ?? 'Unknown store',
      price: double.tryParse(map['price']?.toString() ?? '') ?? 0,
      date: DateTime.tryParse(map['date']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'product_id': productId,
      'store': store,
      'price': price,
      'date': date.toIso8601String(),
    };
  }
}
