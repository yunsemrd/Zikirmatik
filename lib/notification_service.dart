import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'main.dart';
import 'languages.dart';

class NotificationService {
  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'ezan_vakitleri_kanal',
    'Ezan Hatırlatıcı',
    channelDescription: 'Ezan vakti hatırlatmaları ve zikir bildirimleri',
    importance: Importance.max,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
  );

  static const DarwinNotificationDetails _iosDetails =
      DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  static const NotificationDetails _platformDetails = NotificationDetails(
    android: _androidDetails,
    iOS: _iosDetails,
  );

  /// İzinleri iste (bildirim + tam alarm)
  static Future<void> requestPermission() async {
    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }

    final canSchedule = await androidPlugin?.canScheduleExactNotifications();
    debugPrint('CAN SCHEDULE EXACT: $canSchedule');

    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
  }

  /// Mevcut ezan bildirimlerini (0-5) iptal et
  static Future<void> cancelPrayerNotifications() async {
    for (int i = 0; i < 6; i++) {
      await flutterLocalNotificationsPlugin.cancel(i);
    }
  }

  /// Anlık test bildirimi
  static Future<void> sendInstantNotification() async {
    await flutterLocalNotificationsPlugin.show(
      888,
      ceviri('test_basarili'),
      ceviri('anlik_test'),
      _platformDetails,
    );
  }

  /// 10 saniye sonra test bildirimi
  static Future<void> scheduleTestNotification() async {
    try {
      final planlananVakit =
          tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10));

      await flutterLocalNotificationsPlugin.zonedSchedule(
        999,
        ceviri('test_basarili'),
        ceviri('test_alt'),
        planlananVakit,
        _platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('ZonedSchedule hatası: $e');
    }
  }

  /// Ezan vakitleri için bildirimleri kur (Eskileri temizleyip bugünün saatlerine göre kurar)
  static Future<void> schedulePrayerNotifications(
      Map<String, dynamic> vakitler) async {
    // Önceki eski vakit bildirimlerini iptal et
    await cancelPrayerNotifications();

    final simdi = tz.TZDateTime.now(tz.local);
    final anahtarlar = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    final vakitIsimleri = [
      ceviri('v_imsak'),
      ceviri('v_gunes'),
      ceviri('v_ogle'),
      ceviri('v_ikindi'),
      ceviri('v_aksam'),
      ceviri('v_yatsi')
    ];

    for (int i = 0; i < anahtarlar.length; i++) {
      String? vakitStr = vakitler[anahtarlar[i]];
      if (vakitStr == null) continue;
      try {
        final saatDakika = vakitStr.split(':');
        final saat = int.parse(saatDakika[0].trim());
        final dakika = int.parse(saatDakika[1].trim());

        var planlananVakit = tz.TZDateTime(
          tz.local,
          simdi.year,
          simdi.month,
          simdi.day,
          saat,
          dakika,
        );

        // Eğer vakit geçmişse yarına kur
        if (planlananVakit.isBefore(simdi)) {
          planlananVakit = planlananVakit.add(const Duration(days: 1));
        }

        await flutterLocalNotificationsPlugin.zonedSchedule(
          i,
          '${vakitIsimleri[i]} ${ceviri('v_geldi')}',
          '${vakitIsimleri[i]} vakti girdi.',
          planlananVakit,
          _platformDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          // Kullanıcı uzun süre uygulamayı açmazsa en azından aynı saatte devam etsin
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (e) {
        debugPrint("Bildirim planlama hatası ($i): $e");
      }
    }

    // Bugünün tarihiyle kaydedildiğini işaretle
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'son_bildirim_tarihi', DateTime.now().toIso8601String().substring(0, 10));
    } catch (_) {}
  }

  /// Bildirimlerin güncellenmesi gerekiyor mu kontrolü (Günde en az 1 kez)
  static Future<bool> shouldRefreshNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sonTarih = prefs.getString('son_bildirim_tarihi');
      final bugun = DateTime.now().toIso8601String().substring(0, 10);
      return sonTarih != bugun;
    } catch (_) {
      return true;
    }
  }

  /// Test amaçlı ezan bildirimi
  static Future<void> testPrayerNotifications() async {
    final now = tz.TZDateTime.now(tz.local);
    String fmt(Duration d) {
      final t = now.add(d);
      return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }

    final fakeVakitler = {
      'Fajr': fmt(const Duration(minutes: 1)),
      'Sunrise': fmt(const Duration(minutes: 2)),
      'Dhuhr': fmt(const Duration(minutes: 3)),
      'Asr': fmt(const Duration(minutes: 4)),
      'Maghrib': fmt(const Duration(minutes: 5)),
      'Isha': fmt(const Duration(minutes: 6)),
    };

    await schedulePrayerNotifications(fakeVakitler);
  }
}
