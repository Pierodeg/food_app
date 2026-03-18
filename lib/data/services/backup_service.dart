import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackupService {
  static const int _backupVersion = 2;
  static const String _lastBackupKey = 'last_backup_date';

  // ─── EXPORT ─────────────────────────────────────────────────────────────────

  static Future<void> exportData(String userId) async {
    final pantryBox = Hive.box<String>('pantry_$userId');
    final recipesBox = Hive.box<String>('recipes_$userId');
    final shoppingBox = Hive.box<String>('shopping_$userId');
    final mealPlanBox = Hive.box<String>('meal_plan_$userId');
    final profileBox = Hive.box<String>('profile_$userId');
    final limitsBox = Hive.isBoxOpen('limits_$userId')
        ? Hive.box<String>('limits_$userId')
        : null;

    final backup = {
      'version': _backupVersion,
      'userId': userId,
      'exportedAt': DateTime.now().toIso8601String(),
      'pantry': _boxToList(pantryBox),
      'recipes': _boxToList(recipesBox),
      'shopping': _boxToList(shoppingBox),
      'meal_plan': _boxToMap(mealPlanBox),
      'profile': profileBox.get('data'),
      'limits': limitsBox != null ? _boxToRaw(limitsBox) : null,
    };

    final jsonData = const JsonEncoder.withIndent('  ').convert(backup);

    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyy-MM-dd_HH-mm').format(DateTime.now());
    final file = File('${dir.path}/backup_$timestamp.json');
    await file.writeAsString(jsonData, encoding: utf8);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'Backup FoodApp $timestamp',
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastBackupKey, DateTime.now().toIso8601String());
  }

  // ─── IMPORT ─────────────────────────────────────────────────────────────────

  static Future<String?> importData(String userId) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) return null;

    final path = result.files.single.path;
    if (path == null) return 'Impossibile leggere il file selezionato.';

    try {
      final content = await File(path).readAsString(encoding: utf8);
      final data = jsonDecode(content) as Map<String, dynamic>;

      if (!data.containsKey('version') || !data.containsKey('exportedAt')) {
        return 'File non valido: struttura backup non riconosciuta.';
      }

      final version = data['version'] as int? ?? 0;
      if (version > _backupVersion) {
        return 'Versione backup ($version) non supportata. Aggiorna l\'app.';
      }

      _validateBackupData(data);

      await _restoreBox('pantry_$userId', data['pantry']);
      await _restoreBox('recipes_$userId', data['recipes']);
      await _restoreBox('shopping_$userId', data['shopping']);
      await _restoreMealPlanBox('meal_plan_$userId', data['meal_plan']);
      await _restoreProfile('profile_$userId', data['profile']);
      if (data['limits'] != null) {
        await _restoreRawBox('limits_$userId', data['limits']);
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastBackupKey, DateTime.now().toIso8601String());

      return '';
    } on FormatException {
      return 'Il file selezionato non è un JSON valido.';
    } catch (e) {
      return 'Errore durante l\'importazione: $e';
    }
  }

  // ─── ULTIMO BACKUP ──────────────────────────────────────────────────────────

  static Future<DateTime?> getLastBackupDate() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastBackupKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  // ─── VALIDAZIONE ────────────────────────────────────────────────────────────

  static void _validateBackupData(Map<String, dynamic> data) {
    const required = ['pantry', 'recipes', 'shopping', 'meal_plan', 'profile'];
    for (final key in required) {
      if (!data.containsKey(key)) {
        throw FormatException('Backup non valido: chiave "$key" mancante');
      }
    }
  }

  // ─── HELPER PRIVATI ─────────────────────────────────────────────────────────

  static List<Map<String, dynamic>> _boxToList(Box<String> box) {
    return box.keys.map((key) {
      final json = box.get(key as String) ?? '{}';
      final map = jsonDecode(json) as Map<String, dynamic>;
      map['_id'] = key;
      return map;
    }).toList();
  }

  static Map<String, dynamic> _boxToMap(Box<String> box) {
    final result = <String, dynamic>{};
    for (final key in box.keys) {
      final json = box.get(key as String);
      if (json != null) {
        result[key] = jsonDecode(json);
      }
    }
    return result;
  }

  static Map<String, dynamic> _boxToRaw(Box<String> box) {
    final result = <String, dynamic>{};
    for (final key in box.keys) {
      result[key as String] = box.get(key);
    }
    return result;
  }

  static Future<void> _restoreBox(String boxName, dynamic rawList) async {
    if (!Hive.isBoxOpen(boxName)) return;
    final box = Hive.box<String>(boxName);
    await box.clear();
    if (rawList is! List) return;

    for (final item in rawList) {
      if (item is Map<String, dynamic>) {
        final id = item.remove('_id') as String?;
        if (id != null) {
          await box.put(id, jsonEncode(item));
        }
      }
    }
  }

  static Future<void> _restoreMealPlanBox(
      String boxName, dynamic rawMap) async {
    if (!Hive.isBoxOpen(boxName)) return;
    final box = Hive.box<String>(boxName);
    await box.clear();
    if (rawMap is! Map<String, dynamic>) return;

    for (final entry in rawMap.entries) {
      await box.put(entry.key, jsonEncode(entry.value));
    }
  }

  static Future<void> _restoreProfile(
      String boxName, dynamic rawProfile) async {
    if (!Hive.isBoxOpen(boxName)) return;
    final box = Hive.box<String>(boxName);
    await box.clear();
    if (rawProfile == null) return;
    if (rawProfile is String) {
      await box.put('data', rawProfile);
    } else if (rawProfile is Map<String, dynamic>) {
      await box.put('data', jsonEncode(rawProfile));
    }
  }

  static Future<void> _restoreRawBox(
      String boxName, dynamic rawMap) async {
    if (!Hive.isBoxOpen(boxName)) return;
    final box = Hive.box<String>(boxName);
    await box.clear();
    if (rawMap is! Map<String, dynamic>) return;
    for (final entry in rawMap.entries) {
      if (entry.value is String) {
        await box.put(entry.key, entry.value as String);
      }
    }
  }
}
