class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final NutritionalGoals goals;
  final bool isPremium;
  final DateTime createdAt;
  final int avatarIndex;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.goals,
    required this.isPremium,
    required this.createdAt,
    this.avatarIndex = 0,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map, String fallbackId) {
    return UserProfile(
      id: map['id'] ?? fallbackId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      goals: NutritionalGoals.fromMap(
          (map['goals'] as Map?)?.cast<String, dynamic>() ?? {}),
      isPremium: map['isPremium'] ?? false,
      createdAt: _parseDate(map['createdAt']),
      avatarIndex: (map['avatarIndex'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'goals': goals.toMap(),
      'isPremium': isPremium,
      'createdAt': createdAt.toIso8601String(),
      'avatarIndex': avatarIndex,
    };
  }

  UserProfile copyWith({
    String? name,
    String? photoUrl,
    NutritionalGoals? goals,
    bool? isPremium,
    int? avatarIndex,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      goals: goals ?? this.goals,
      isPremium: isPremium ?? this.isPremium,
      createdAt: createdAt,
      avatarIndex: avatarIndex ?? this.avatarIndex,
    );
  }

  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    return DateTime.now();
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
