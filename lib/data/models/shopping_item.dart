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
      addedAt: map['addedAt']?.toDate() ?? DateTime.now(),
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
      'addedAt': addedAt,
    };
  }

  ShoppingItem copyWith({bool? checked}) {
    return ShoppingItem(
      id: id,
      name: name,
      quantity: quantity,
      unit: unit,
      category: category,
      checked: checked ?? this.checked,
      source: source,
      addedAt: addedAt,
    );
  }
}