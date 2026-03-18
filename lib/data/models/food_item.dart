class FoodItem {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final String category;
  final Nutrients nutrients;
  final String? barcode;
  final DateTime? expiryDate;
  final DateTime addedAt;

  FoodItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
    required this.nutrients,
    this.barcode,
    this.expiryDate,
    required this.addedAt,
  });

  factory FoodItem.fromMap(Map<String, dynamic> map, String id) {
    return FoodItem(
      id: id,
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0).toDouble(),
      unit: map['unit'] ?? 'g',
      category: map['category'] ?? 'Altro',
      nutrients: Nutrients.fromMap(
          (map['nutrients'] as Map?)?.cast<String, dynamic>() ?? {}),
      barcode: map['barcode'],
      expiryDate: _parseDateNullable(map['expiryDate']),
      addedAt: _parseDate(map['addedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'category': category,
      'nutrients': nutrients.toMap(),
      'barcode': barcode,
      'expiryDate': expiryDate?.toIso8601String(),
      'addedAt': addedAt.toIso8601String(),
    };
  }

  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    return DateTime.now();
  }

  static DateTime? _parseDateNullable(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }

  FoodItem copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    String? category,
    Nutrients? nutrients,
    String? barcode,
    DateTime? expiryDate,
    DateTime? addedAt,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      nutrients: nutrients ?? this.nutrients,
      barcode: barcode ?? this.barcode,
      expiryDate: expiryDate ?? this.expiryDate,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}

class Nutrients {
  final double calories;
  final double proteins;
  final double carbs;
  final double fats;
  final double fiber;

  Nutrients({
    required this.calories,
    required this.proteins,
    required this.carbs,
    required this.fats,
    required this.fiber,
  });

  factory Nutrients.fromMap(Map<String, dynamic> map) {
    return Nutrients(
      calories: (map['calories'] ?? 0).toDouble(),
      proteins: (map['proteins'] ?? 0).toDouble(),
      carbs: (map['carbs'] ?? 0).toDouble(),
      fats: (map['fats'] ?? 0).toDouble(),
      fiber: (map['fiber'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'calories': calories,
      'proteins': proteins,
      'carbs': carbs,
      'fats': fats,
      'fiber': fiber,
    };
  }
}
