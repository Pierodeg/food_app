class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final NutritionalGoals goals;
  final bool isPremium;
  final DateTime createdAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.goals,
    required this.isPremium,
    required this.createdAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map, String id) {
    return UserProfile(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      goals: NutritionalGoals.fromMap(map['goals'] ?? {}),
      isPremium: map['isPremium'] ?? false,
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'goals': goals.toMap(),
      'isPremium': isPremium,
      'createdAt': createdAt,
    };
  }

  UserProfile copyWith({
    String? name,
    String? photoUrl,
    NutritionalGoals? goals,
    bool? isPremium,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      goals: goals ?? this.goals,
      isPremium: isPremium ?? this.isPremium,
      createdAt: createdAt,
    );
  }
}

class NutritionalGoals {
  final double calories;
  final double proteins;
  final double carbs;
  final double fats;

  NutritionalGoals({
    required this.calories,
    required this.proteins,
    required this.carbs,
    required this.fats,
  });

  // Valori di default
  factory NutritionalGoals.defaults() {
    return NutritionalGoals(
      calories: 2000,
      proteins: 150,
      carbs: 250,
      fats: 65,
    );
  }

  factory NutritionalGoals.fromMap(Map<String, dynamic> map) {
    return NutritionalGoals(
      calories: (map['calories'] ?? 2000).toDouble(),
      proteins: (map['proteins'] ?? 150).toDouble(),
      carbs: (map['carbs'] ?? 250).toDouble(),
      fats: (map['fats'] ?? 65).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'calories': calories,
      'proteins': proteins,
      'carbs': carbs,
      'fats': fats,
    };
  }
}