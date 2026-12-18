class Promotion {
  final String id;
  final String userId;
  final String type;
  final String? productId;
  final String? category;
  final String name;
  final double discount;
  final DateTime startDate;
  final DateTime endDate;

  Promotion({
    required this.id,
    this.userId = '',
    required this.type,
    this.productId,
    this.category,
    required this.name,
    required this.discount,
    required this.startDate,
    required this.endDate,
  });

  factory Promotion.fromMap(Map<String, dynamic> map) {
    return Promotion(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      type: map['type']?.toString() ?? 'Product',
      productId: map['product_id']?.toString(),
      category: map['category']?.toString(),
      name: map['name']?.toString() ?? 'Unnamed promotion',
      discount: double.tryParse(map['discount']?.toString() ?? '') ?? 0,
      startDate:
          DateTime.tryParse(map['start_date']?.toString() ?? '') ??
          DateTime.now(),
      endDate:
          DateTime.tryParse(map['end_date']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'product_id': productId,
      'category': category,
      'name': name,
      'discount': discount,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
    };
  }

  bool get isActive {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final start = DateTime(startDate.year, startDate.month, startDate.day);

    final end = DateTime(endDate.year, endDate.month, endDate.day);

    return !today.isBefore(start) && !today.isAfter(end);
  }

  String get dates {
    return '${startDate.day}/${startDate.month}/${startDate.year}'
        ' - '
        '${endDate.day}/${endDate.month}/${endDate.year}';
  }
}
