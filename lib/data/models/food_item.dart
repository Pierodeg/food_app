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

  // Converti da/per Firestore
  factory FoodItem.fromMap(Map<String, dynamic> map, String id) {
    return FoodItem(
      id: id,
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0).toDouble(),
      unit: map['unit'] ?? 'g',
      category: map['category'] ?? 'Altro',
      nutrients: Nutrients.fromMap(map['nutrients'] ?? {}),
      barcode: map['barcode'],
      expiryDate: map['expiryDate']?.toDate(),
      addedAt: map['addedAt']?.toDate() ?? DateTime.now(),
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
      'expiryDate': expiryDate,
      'addedAt': addedAt,
    };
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