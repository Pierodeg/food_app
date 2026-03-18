import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile.dart';

class ProfileRepository {
  final String _userId;
  static const String _profileKey = 'data';

  ProfileRepository(this._userId);

  Box<String> get _box => Hive.box<String>('profile_$_userId');

  Stream<UserProfile?> watchProfile() async* {
    yield _readProfile();
    await for (final event in _box.watch(key: _profileKey)) {
      final value = event.value as String?;
      if (value == null) {
        yield null;
      } else {
        final map = jsonDecode(value) as Map<String, dynamic>;
        yield UserProfile.fromMap(map, _profileKey);
      }
    }
  }

  UserProfile? _readProfile() {
    final json = _box.get(_profileKey);
    if (json == null) return null;
    final map = jsonDecode(json) as Map<String, dynamic>;
    return UserProfile.fromMap(map, _profileKey);
  }

  Future<void> createProfile(UserProfile profile) async {
    await _box.put(_profileKey, jsonEncode(profile.toMap()));
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _box.put(_profileKey, jsonEncode(profile.toMap()));
  }

  Future<void> updateGoals(NutritionalGoals goals) async {
    final existing = _readProfile();
    if (existing == null) return;
    final updated = existing.copyWith(goals: goals);
    await _box.put(_profileKey, jsonEncode(updated.toMap()));
  }

  Future<UserProfile?> getProfile() async => _readProfile();

  Future<bool> profileExists() async {
    return _box.containsKey(_profileKey);
  }
}
