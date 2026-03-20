import '../../core/constants/app_icons.dart';

class MealSlot {
  final String id;
  final String label;
  final bool isCustom;

  const MealSlot({
    required this.id,
    required this.label,
    this.isCustom = false,
  });

  MealSlot copyWith({String? label}) => MealSlot(
        id: id,
        label: label ?? this.label,
        isCustom: isCustom,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'isCustom': isCustom,
      };

  factory MealSlot.fromMap(Map<String, dynamic> map) => MealSlot(
        id: map['id'] as String,
        label: map['label'] as String,
        isCustom: map['isCustom'] as bool? ?? false,
      );

  String get icon => AppIcons.mealType(id);
}

const List<MealSlot> kDefaultMealSlots = [
  MealSlot(id: 'breakfast', label: 'Colazione'),
  MealSlot(id: 'morning_snack', label: 'Spuntino mattina'),
  MealSlot(id: 'lunch', label: 'Pranzo'),
  MealSlot(id: 'afternoon_snack', label: 'Spuntino pomeriggio'),
  MealSlot(id: 'dinner', label: 'Cena'),
];
