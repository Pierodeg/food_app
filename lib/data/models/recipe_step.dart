class RecipeStep {
  final String id;
  final String name;
  final String description;
  final int durationMinutes;
  final StepType type;
  final int order;

  RecipeStep({
    required this.id,
    required this.name,
    required this.description,
    required this.durationMinutes,
    required this.type,
    required this.order,
  });

  factory RecipeStep.fromMap(Map<String, dynamic> map) {
    return RecipeStep(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      durationMinutes: map['durationMinutes'] ?? 0,
      type: StepType.fromString(map['type'] ?? 'preparation'),
      order: map['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'durationMinutes': durationMinutes,
      'type': type.value,
      'order': order,
    };
  }

  RecipeStep copyWith({
    String? name,
    String? description,
    int? durationMinutes,
    StepType? type,
    int? order,
  }) {
    return RecipeStep(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      type: type ?? this.type,
      order: order ?? this.order,
    );
  }
}

// Tipi di step disponibili
enum StepType {
  preparation('preparation', 'Preparazione'),
  cooking('cooking', 'Cottura'),
  rest('rest', 'Riposo'),
  other('other', 'Altro');

  final String value;
  final String label;

  const StepType(this.value, this.label);

  static StepType fromString(String value) {
    return StepType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => StepType.preparation,
    );
  }
}