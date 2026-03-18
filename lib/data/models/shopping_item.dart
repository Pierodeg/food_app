class ShoppingItem {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final String category;
  final bool checked;
  final String source; // "manual" | "mealPlan" | "barcode"
  final DateTime addedAt;

  ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
    required this.checked,
    this.source = 'manual',
    required this.addedAt,
  });

  factory ShoppingItem.fromMap(Map<String, dynamic> map, String id) {
    return ShoppingItem(
      id: id,
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0).toDouble(),
      unit: map['unit'] ?? 'pz',
      category: map['category'] ?? 'Altro',
      checked: map['checked'] ?? false,
      source: map['source'] ?? 'manual',
      addedAt: _parseDate(map['addedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'category': category,
      'checked': checked,
      'source': source,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  ShoppingItem copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    String? category,
    bool? checked,
    String? source,
    DateTime? addedAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      checked: checked ?? this.checked,
      source: source ?? this.source,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    return DateTime.now();
  }
}
