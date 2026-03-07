import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/food_item.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const int _dailySummaryId = 1;

  static Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    _initialized = true;
  }

  // Aggiorna la notifica riassuntiva giornaliera
  // Chiamala ogni volta che aggiungi/elimini un alimento
  static Future<void> scheduleDailySummary(List<FoodItem> allItems) async {
    // Cancella la vecchia notifica
    await _plugin.cancel(_dailySummaryId);

    // Trova alimenti in scadenza nei prossimi 3 giorni
    final now = DateTime.now();
    final expiring = allItems.where((item) {
      if (item.expiryDate == null) return false;
      final daysLeft = item.expiryDate!.difference(now).inDays;
      return daysLeft <= 3 && daysLeft >= 0;
    }).toList();

    // Trova alimenti già scaduti
    final expired = allItems.where((item) {
      if (item.expiryDate == null) return false;
      return item.expiryDate!.isBefore(now);
    }).toList();

    // Se non c'è nulla di urgente, non schedula nulla
    if (expiring.isEmpty && expired.isEmpty) return;

    // Costruisci il messaggio
    String title;
    String body;

    if (expired.isNotEmpty && expiring.isNotEmpty) {
      title = '⚠️ Attenzione alla dispensa!';
      final expiredNames = expired.map((e) => e.name).take(2).join(', ');
      final expiringNames = expiring.map((e) => e.name).take(2).join(', ');
      body = '🔴 Scaduti: $expiredNames\n🟡 In scadenza: $expiringNames';
    } else if (expired.isNotEmpty) {
      title = '🔴 ${expired.length} aliment${expired.length == 1 ? 'o scaduto' : 'i scaduti'}!';
      final names = expired.map((e) => e.name).take(3).join(', ');
      body = 'Controlla la dispensa: $names';
    } else {
      title = '🟡 ${expiring.length} aliment${expiring.length == 1 ? 'o in scadenza' : 'i in scadenza'}';
      final names = expiring.map((e) => e.name).take(3).join(', ');
      body = 'Usa presto: $names';
    }

    // Schedula per domani alle 9:00
    // (se sono già le 9:00 passate di oggi, la prossima è domani)
    final now2 = DateTime.now();
    var scheduledDate = DateTime(
      now2.year,
      now2.month,
      now2.day,
      9, 0, 0,
    );
    if (scheduledDate.isBefore(now2)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _dailySummaryId,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'expiry_summary_channel',
          'Riepilogo Scadenze',
          channelDescription: 'Notifica giornaliera sugli alimenti in scadenza',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFF4ECDC4),
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // Cancella tutto
  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}