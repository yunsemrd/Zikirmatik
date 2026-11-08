import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'app.dart';
import 'notification_service.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Timezone başlatma (cihazın yerel saat dilimine göre)
  tz.initializeTimeZones();
  _initLocalTimezone();

  // Android ve iOS başlatma ayarları
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/launcher_icon');

  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (details) {
      // Bildirime tıklandığında yapılacak işlemler
    },
  );

  // Android bildirim kanalı oluştur
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(
        const AndroidNotificationChannel(
          'ezan_vakitleri_kanal',
          'Ezan Hatırlatıcı',
          description: 'Ezan vakti ve zikir bildirimleri',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );

  // Bildirim ve alarm izinlerini iste
  await NotificationService.requestPermission();

  runApp(const MyApp());
}

/// Cihazın yerel saat dilimini dinamik olarak ayarlar (Hardcoded değil)
void _initLocalTimezone() {
  try {
    final now = DateTime.now();
    final offsetMs = now.timeZoneOffset.inMilliseconds;
    final name = now.timeZoneName;

    if (tz.timeZoneDatabase.locations.containsKey(name)) {
      tz.setLocalLocation(tz.getLocation(name));
    } else {
      // Cihazın UTC ofsetine uyan ilk konumu eşleştir
      final matchingLocation = tz.timeZoneDatabase.locations.values.firstWhere(
        (loc) => loc.currentTimeZone.offset == offsetMs,
        orElse: () => tz.getLocation('Europe/Istanbul'),
      );
      tz.setLocalLocation(matchingLocation);
    }
  } catch (e) {
    debugPrint("Timezone ayarlama hatası: $e");
  }
}
