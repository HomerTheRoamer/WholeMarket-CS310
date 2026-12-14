class Product {
  final String id;
  final String userId;
  final String name;
  final String category;
  final double sellingPrice;
  final double unitCost;
  final int stockQuantity;
  final DateTime expirationDate;
  final String season;

  Product({
    required this.id,
    this.userId = '',
    required this.name,
    required this.category,
    required this.sellingPrice,
    required this.unitCost,
    required this.stockQuantity,
    required this.expirationDate,
    this.season = 'All Year',
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      name: _readString(map['name'], 'Unnamed product'),
      category: _readString(map['category'], 'Other'),
      sellingPrice: _readDouble(map['selling_price']),
      unitCost: _readDouble(map['unit_cost']),
      stockQuantity: _readInt(map['stock_quantity']),
      expirationDate:
      DateTime.tryParse(map['expiration_date']?.toString() ?? '') ??
          DateTime.now(),
      season: _readString(map['season'], 'All Year'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'category': category,
      'selling_price': sellingPrice,
      'unit_cost': unitCost,
      'stock_quantity': stockQuantity,
      'expiration_date': expirationDate.toIso8601String(),
      'season': season,
    };
  }

  Product copyWith({
    String? id,
    String? userId,
    String? name,
    String? category,
    double? sellingPrice,
    double? unitCost,
    int? stockQuantity,
    DateTime? expirationDate,
    String? season,
  }) {
    return Product(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      category: category ?? this.category,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      unitCost: unitCost ?? this.unitCost,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      expirationDate: expirationDate ?? this.expirationDate,
      season: season ?? this.season,
    );
  }

  static String _readString(dynamic value, String defaultValue) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return defaultValue;
    return text;
  }

  static double _readDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _readInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  int get daysUntilExpiry {
    final today = DateTime.now();
    final currentDate = DateTime(today.year, today.month, today.day);
    final expiry = DateTime(
      expirationDate.year,
      expirationDate.month,
      expirationDate.day,
    );

    return expiry.difference(currentDate).inDays;
  }

  bool get isExpiringSoon => daysUntilExpiry >= 0 && daysUntilExpiry <= 7;

  bool get isExpired => daysUntilExpiry < 0;
  String get peakSeason => season;

  int get daysUntilExpiration => daysUntilExpiry;
}