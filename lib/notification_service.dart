import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';
import 'hicri_takvim.dart';
import 'languages.dart';
import 'prayer_service.dart';
import 'saat_format.dart';
import 'storage_service.dart';
import 'timezone_service.dart';
import 'vakit_anahtarlari.dart';
import 'vakit_bildirim_metni.dart';

final FlutterLocalNotificationsPlugin _plugin =
    FlutterLocalNotificationsPlugin();

const int _hatirlatmaIdBaslangic = 20;

const int _sahurId = 40;

const int _gununDuasiId = 50;

const int _cumaId = 60;

const int _ogleHaftalikIdBaslangic = 70;

const int _cokGunlukIdBaslangic = 1000;

const int _cokGunlukGunAdimi = 20;

const int _maksimumCokGunlukSayi = 14;

const String _arkaPlanGoreviAdi = 'vakit_bildirim_yenileme';

const String _arkaPlanGoreviTekilAdi = 'vakit_bildirim_yenileme_periyodik';

@pragma('vm:entry-point')
void bildirimArkaPlanYenilemeGorevi() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await StorageService.init();
      await StorageService.reload();
      final dispatcher = PlatformDispatcher.instance;
      final dil = arkaPlanDiliSec(
        kayitliDil: StorageService.loadAllSync()['language'] as String?,
        sistemLocale: dispatcher.locale,
        sistemLokalleri: dispatcher.locales,
      );
      LanguageManager.init(dil);
      await NotificationService.init();
      final sehir =
          (StorageService.loadAllSync()['city'] as String?)?.trim() ?? '';
      if (sehir.isEmpty || sehir == StorageService.varsayilanSehir) {
        return true;
      }
      Map<String, dynamic>? vakitler;
      try {
        vakitler = await PrayerService.fetchPrayerTimes(sehir);
      } catch (e) {
        debugPrint('Arka plan vakit yenileme başarısız: $e');
      }
      vakitler ??= await PrayerService.cachedPrayerTimes(
        sehir,
        anyDate: true,
      );
      if (vakitler == null || vakitler.isEmpty) return true;
      if ((await PrayerService.cachedUpcomingPrayerDays(sehir, gunSayisi: 2))
              .length <
          2) {
        try {
          await PrayerService.fetchMonthlyPrayerTimes(sehir);
        } catch (e) {
          debugPrint('Arka plan aylık vakit önbelleği hazırlanamadı: $e');
        }
      }
      await NotificationService.schedulePrayerNotifications(vakitler);
      return true;
    } catch (e) {
      debugPrint('Arka plan bildirim yenileme hatası: $e');
      return false;
    }
  });
}

@visibleForTesting
({int index, String? hedefIso})? bildirimPayloadCoz(String? payload) {
  final temiz = payload?.trim() ?? '';
  if (temiz.isEmpty) return null;
  final parca = temiz.split(':');
  if (parca.length != 2 && parca.length != 3) return null;
  if (parca[0] != 'vakit') return null;
  final index = int.tryParse(parca[1]);
  if (index == null || index < 0 || index >= vakitAnahtarlari.length) {
    return null;
  }
  String? hedefIso;
  if (parca.length == 3) {
    final aday = parca[2].trim();
    if (aday.length == 10 && aday[4] == '-' && aday[7] == '-') {
      hedefIso = aday;
    } else {
      return null;
    }
  }
  return (index: index, hedefIso: hedefIso);
}

@pragma('vm:entry-point')
void bildirimAksiyonu(NotificationResponse response) {
  if (response.actionId != 'sessize_al') return;
  final cozulmus = bildirimPayloadCoz(response.payload);
  if (cozulmus == null) return;
  unawaited(
    _arkaPlanSessizeAl(
      cozulmus.index,
      hedefIso: cozulmus.hedefIso,
    ).catchError((Object _) {}),
  );
}

@visibleForTesting
String arkaPlanDiliSec({
  String? kayitliDil,
  Locale? sistemLocale,
  Iterable<Locale>? sistemLokalleri,
}) {
  return LanguageManager.baslangicDiliBelirle(
    kayitliDil: kayitliDil,
    sistemLocale: sistemLocale,
    sistemLokalleri: sistemLokalleri,
  );
}

@visibleForTesting
Future<Map<String, dynamic>?> arkaPlanVakitleriniOku() async {
  final kayitliSehir =
      (StorageService.loadAllSync()['city'] as String?)?.trim() ?? '';
  if (kayitliSehir.isEmpty ||
      kayitliSehir == StorageService.varsayilanSehir) {
    return null;
  }
  final vakitler = await PrayerService.cachedPrayerTimes(
    kayitliSehir,
    anyDate: true,
  );
  if (vakitler == null || vakitler.isEmpty) return null;
  return vakitler;
}

Future<void> _arkaPlanSessizeAl(int index, {String? hedefIso}) async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await StorageService.init();
    await StorageService.reload();
    final dispatcher = PlatformDispatcher.instance;
    final dil = arkaPlanDiliSec(
      kayitliDil: StorageService.loadAllSync()['language'] as String?,
      sistemLocale: dispatcher.locale,
      sistemLokalleri: dispatcher.locales,
    );
    LanguageManager.init(dil);
    await NotificationService.init();
    final vakitler = await arkaPlanVakitleriniOku();
    String? konumBugunIso = hedefIso;
    if (konumBugunIso == null && vakitler != null) {
      final konumSimdi = tz.TZDateTime.now(
        NotificationService._vakitKonumu(vakitler),
      );
      konumBugunIso =
          '${konumSimdi.year.toString().padLeft(4, '0')}-'
          '${konumSimdi.month.toString().padLeft(2, '0')}-'
          '${konumSimdi.day.toString().padLeft(2, '0')}';
    }
    await StorageService.vakitSessizeAl(index, gunIso: konumBugunIso);
    if (vakitler != null) {
      try {
        await NotificationService.schedulePrayerNotifications(
          vakitler,
          force: true,
        );
        return;
      } catch (e) {
        debugPrint('Sessize alma sonrası yeniden planlama hatası: $e');
      }
    }
    await NotificationService.cancelVakitNotification(index);
  } catch (e) {
    debugPrint('Arka plan sessize alma hatası: $e');
  }
}

enum IzinDurumu { tamam, bildirimYok, tamAlarmYok }

enum _PlanlamaSonucu { planlandi, atlandi, basarisiz }

class NotificationService {
  static const DarwinNotificationDetails _iosDetails =
      DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

  static String _kanalId() => 'ezan_vakitleri_kanal';

  static String _kanalAdi() => ceviri('kanal_ezan_adi');

  static NotificationDetails _detaylar({
    bool aksiyonlar = false,
    int? timeoutAfterMs,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _kanalId(),
        _kanalAdi(),
        channelDescription: ceviri('kanal_ezan_aciklama'),
        icon: 'ic_notification',
        color: const Color(0xFFD4A853),
        largeIcon: const DrawableResourceAndroidBitmap('ic_notification_large'),
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        playSound: true,
        enableVibration: true,
        silent: false,
        timeoutAfter: timeoutAfterMs,
        actions: aksiyonlar
            ? [
                AndroidNotificationAction(
                  'sessize_al',
                  ceviri('sessize_al'),
                  showsUserInterface: false,
                  cancelNotification: true,
                ),
              ]
            : null,
      ),
      iOS: _iosDetails,
    );
  }

  @visibleForTesting
  static NotificationDetails detaylar({
    bool aksiyonlar = false,
    int? timeoutAfterMs,
  }) => _detaylar(aksiyonlar: aksiyonlar, timeoutAfterMs: timeoutAfterMs);

  static NotificationDetails _hatirlatmaDetaylari({int? hatirlatmaDk}) =>
      _detaylar(
        aksiyonlar: true,
        timeoutAfterMs: (hatirlatmaDk != null && hatirlatmaDk > 0)
            ? hatirlatmaDk * 60 * 1000
            : null,
      );

  @visibleForTesting
  static NotificationDetails hatirlatmaDetaylari({int? hatirlatmaDk}) =>
      _hatirlatmaDetaylari(hatirlatmaDk: hatirlatmaDk);

  static Future<void>? _initFuture;
  static Future<void> _planlamaSirasi = Future<void>.value();

  static DateTime? _sonAlarmDogrulama;
  static const Duration _dogrulamaAraligi = Duration(minutes: 30);

  static Future<void> init() {
    return _initFuture ??= _initialize().catchError((Object e, StackTrace st) {
      _initFuture = null;
      Error.throwWithStackTrace(e, st);
    });
  }

  static Future<void> _initialize() async {
    await initLocalTimezone();

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        );

    await _plugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: bildirimAksiyonu,
      onDidReceiveBackgroundNotificationResponse: bildirimAksiyonu,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          AndroidNotificationChannel(
            'ezan_vakitleri_kanal',
            ceviri('kanal_ezan_adi'),
            description: ceviri('kanal_ezan_kisa_aciklama'),
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
          ),
        );
  }

  static Future<void> requestPermissions() async {
    await init();
    await _requestPermission();
  }

  static Future<void> _requestPermission() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) {
        await Permission.notification.request();
      }
    } catch (e) {
      debugPrint('Bildirim izni alınamadı: $e');
    }
  }

  @visibleForTesting
  static Future<IzinDurumu> Function()? debugIzinDurumuGetir;

  @visibleForTesting
  static Future<bool> Function()? debugTamAlarmIzniIste;

  @visibleForTesting
  static Future<bool> Function()? debugAyarlariAc;

  @visibleForTesting
  static void debugResetIzinKancalari() {
    debugIzinDurumuGetir = null;
    debugTamAlarmIzniIste = null;
    debugAyarlariAc = null;
  }

  static Future<bool> ayarlariAc() {
    return debugAyarlariAc?.call() ?? openAppSettings();
  }

  static Future<IzinDurumu> izinDurumu() async {
    final ozel = debugIzinDurumuGetir;
    if (ozel != null) return ozel();
    try {
      final bildirim = await Permission.notification.status;
      if (!bildirim.isGranted) return IzinDurumu.bildirimYok;

      if (defaultTargetPlatform == TargetPlatform.android) {
        final tamAlarm = await Permission.scheduleExactAlarm.status;
        if (!tamAlarm.isGranted) return IzinDurumu.tamAlarmYok;
      }
      return IzinDurumu.tamam;
    } catch (e) {
      debugPrint('İzin durumu okunamadı: $e');
      return IzinDurumu.bildirimYok;
    }
  }

  static Future<bool> tamAlarmIzniIste() async {
    final ozel = debugTamAlarmIzniIste;
    if (ozel != null) return ozel();
    if (defaultTargetPlatform != TargetPlatform.android) return true;

    try {
      final mevcut = await Permission.scheduleExactAlarm.status;
      if (mevcut.isGranted) return true;
      final sonuc = await Permission.scheduleExactAlarm.request();
      return sonuc.isGranted;
    } catch (_) {
      try {
        final izinVerildi = await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestExactAlarmsPermission();
        if (izinVerildi == true) return true;
      } catch (_) {}
      await ayarlariAc();
      return false;
    }
  }

  static Future<AndroidScheduleMode> _planlamaModu() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }
    try {
      final tamAlarmVar = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.canScheduleExactNotifications();
      return tamAlarmVar == true
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
    } catch (_) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
  }

  @visibleForTesting
  static Future<AndroidScheduleMode> planlamaModu() => _planlamaModu();

  static Future<({_PlanlamaSonucu durum, AndroidScheduleMode? mod})>
  _guvenliZonedScheduleSonuc({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
    Future<void> Function({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required NotificationDetails notificationDetails,
      required AndroidScheduleMode androidScheduleMode,
      String? payload,
      DateTimeComponents? matchDateTimeComponents,
    })?
    planlayici,
    DateTime Function()? simdiGetir,
  }) async {
    if (matchDateTimeComponents == null &&
        (planlayici == null || simdiGetir != null)) {
      final an = simdiGetir != null
          ? tz.TZDateTime.from(simdiGetir(), tz.local)
          : tz.TZDateTime.now(tz.local);
      if (!scheduledDate.isAfter(an)) {
        return (
          durum: _PlanlamaSonucu.atlandi,
          mod: androidScheduleMode,
        );
      }
    }

    Future<void> cagir(AndroidScheduleMode mod) {
      if (planlayici != null) {
        return planlayici(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: mod,
          payload: payload,
          matchDateTimeComponents: matchDateTimeComponents,
        );
      }
      return _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: mod,
        payload: payload,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    }

    try {
      await cagir(androidScheduleMode);
      return (
        durum: _PlanlamaSonucu.planlandi,
        mod: androidScheduleMode,
      );
    } catch (e) {
      if (androidScheduleMode == AndroidScheduleMode.exactAllowWhileIdle) {
        debugPrint('Tam alarm ($id) kurulamadı, inexact kipine düşülüyor: $e');
        try {
          await cagir(AndroidScheduleMode.inexactAllowWhileIdle);
          return (
            durum: _PlanlamaSonucu.planlandi,
            mod: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        } catch (yedekHata) {
          debugPrint('Yedek bildirim planlama hatası ($id): $yedekHata');
          return (
            durum: _PlanlamaSonucu.basarisiz,
            mod: null,
          );
        }
      }
      debugPrint('Bildirim planlama hatası ($id): $e');
      return (
        durum: _PlanlamaSonucu.basarisiz,
        mod: null,
      );
    }
  }

  @visibleForTesting
  static Future<AndroidScheduleMode?> guvenliZonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
    Future<void> Function({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required NotificationDetails notificationDetails,
      required AndroidScheduleMode androidScheduleMode,
      String? payload,
      DateTimeComponents? matchDateTimeComponents,
    })?
    planlayici,
    DateTime Function()? simdiGetir,
  }) async {
    final sonuc = await _guvenliZonedScheduleSonuc(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: notificationDetails,
      androidScheduleMode: androidScheduleMode,
      payload: payload,
      matchDateTimeComponents: matchDateTimeComponents,
      planlayici: planlayici,
      simdiGetir: simdiGetir,
    );
    return sonuc.durum == _PlanlamaSonucu.basarisiz ? null : sonuc.mod;
  }

  static Future<void> _siradaCalistir(Future<void> Function() islem) {
    final istek = _planlamaSirasi.catchError((_) {}).then((_) => islem());
    _planlamaSirasi = istek.catchError((_) {});
    return istek;
  }

  static Future<void> _bildirimImzasiniTemizle() async {
    _sonAlarmDogrulama = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('son_bildirim_imzasi');
      await prefs.remove('son_bildirim_tarihi');
    } catch (_) {}
  }

  static bool _arkaPlanGoreviHazir = false;

  @visibleForTesting
  static void debugResetArkaPlanGorevi() {
    _arkaPlanGoreviHazir = false;
  }

  @visibleForTesting
  static void debugReset() {
    _initFuture = null;
    _planlamaSirasi = Future<void>.value();
    _sonAlarmDogrulama = null;
    _arkaPlanGoreviHazir = false;
    debugResetIzinKancalari();
  }

  static Future<void> arkaPlanYenilemeGoreviniKaydet() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      if (!_arkaPlanGoreviHazir) {
        await Workmanager().initialize(bildirimArkaPlanYenilemeGorevi);
        _arkaPlanGoreviHazir = true;
      }
      await Workmanager().registerPeriodicTask(
        _arkaPlanGoreviTekilAdi,
        _arkaPlanGoreviAdi,
        frequency: const Duration(hours: 12),
        initialDelay: const Duration(hours: 2),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        constraints: Constraints(networkType: NetworkType.notRequired),
      );
    } catch (e) {
      debugPrint('Arka plan bildirim yenileme görevi kaydedilemedi: $e');
    }
  }

  static Future<void> cancelSahurNotification() {
    return _siradaCalistir(() async {
      await init();
      await _plugin.cancel(id: _sahurId);
      for (int gun = 0; gun < _maksimumCokGunlukSayi; gun++) {
        await _plugin.cancel(id: cokGunlukSahurId(gun));
      }
      await _bildirimImzasiniTemizle();
    });
  }

  static Future<void> cancelVakitNotification(int index) {
    return _siradaCalistir(() async {
      await init();
      await _plugin.cancel(id: index);
      await _plugin.cancel(id: _hatirlatmaIdBaslangic + index);
      if (index == 2) {
        await _plugin.cancel(id: _cumaId);
        for (int gun = 1; gun <= 7; gun++) {
          await _plugin.cancel(id: _ogleHaftalikIdBaslangic + gun);
        }
      }
      for (int gun = 0; gun < _maksimumCokGunlukSayi; gun++) {
        await _plugin.cancel(id: cokGunlukVakitId(gun, index));
        await _plugin.cancel(id: cokGunlukHatirlatmaId(gun, index));
        if (index == 2) {
          await _plugin.cancel(id: cokGunlukCumaId(gun));
        }
      }
      await _bildirimImzasiniTemizle();
    });
  }

  static Future<void> cancelHatirlatmaNotifications() {
    return _siradaCalistir(() async {
      await init();
      for (int i = 0; i < vakitAnahtarlari.length; i++) {
        await _plugin.cancel(id: _hatirlatmaIdBaslangic + i);
        for (int gun = 0; gun < _maksimumCokGunlukSayi; gun++) {
          await _plugin.cancel(id: cokGunlukHatirlatmaId(gun, i));
        }
      }
      await _bildirimImzasiniTemizle();
    });
  }

  static Future<void> _cancelPrayerNotificationsInternal() async {
    await init();
    bool bekleyenTemizlendi = false;
    try {
      final bekleyen = await _plugin.pendingNotificationRequests();
      for (final istek in bekleyen) {
        if (_yonetilenAlarmIdMi(istek.id)) {
          await _plugin.cancel(id: istek.id);
        }
      }
      bekleyenTemizlendi = true;
    } catch (_) {}

    if (!bekleyenTemizlendi) {
      for (int i = 0; i < vakitAnahtarlari.length; i++) {
        await _plugin.cancel(id: i);
        await _plugin.cancel(id: _hatirlatmaIdBaslangic + i);
      }
      await _plugin.cancel(id: _sahurId);
      await _plugin.cancel(id: _gununDuasiId);
      await _plugin.cancel(id: _cumaId);
      for (int gun = 1; gun <= 7; gun++) {
        await _plugin.cancel(id: _ogleHaftalikIdBaslangic + gun);
      }
      for (int gun = 0; gun < _maksimumCokGunlukSayi; gun++) {
        for (int i = 0; i < vakitAnahtarlari.length; i++) {
          await _plugin.cancel(id: cokGunlukVakitId(gun, i));
          await _plugin.cancel(id: cokGunlukHatirlatmaId(gun, i));
        }
        await _plugin.cancel(id: cokGunlukSahurId(gun));
        await _plugin.cancel(id: cokGunlukCumaId(gun));
      }
    }
    await _bildirimImzasiniTemizle();
  }

  static Future<void> cancelPrayerNotifications() {
    return _siradaCalistir(_cancelPrayerNotificationsInternal);
  }

  static Future<void> sendInstantNotification() async {
    await init();
    await _plugin.show(
      id: 888,
      title: ceviri('test_basarili'),
      body: ceviri('anlik_test'),
      notificationDetails: _detaylar(),
    );
  }

  static tz.Location _vakitKonumu(Map<String, dynamic> vakitler) {
    final zone = vakitler['_timezone']?.toString();
    if (zone != null &&
        zone.isNotEmpty &&
        tz.timeZoneDatabase.locations.containsKey(zone)) {
      return tz.getLocation(zone);
    }
    return tz.local;
  }

  static const List<String> _vakitAnahtarlari = vakitAnahtarlari;

  static bool _sessizAralikta(DateTime zaman) {
    if (!StorageService.sessizSaatlerAcik()) return false;
    final bas = StorageService.sessizBaslangicDakika();
    final bit = StorageService.sessizBitisDakika();
    if (bas == bit) return false;
    final dakika = zaman.hour * 60 + zaman.minute;
    if (bas < bit) return dakika >= bas && dakika < bit;
    return dakika >= bas || dakika < bit;
  }

  static Set<int> _kapaliVakitler() => StorageService.kapaliVakitlerSync();

  static const Set<int> _yonetilenAlarmIdleri = {
    0,
    1,
    2,
    3,
    4,
    5,
    20,
    21,
    22,
    23,
    24,
    25,
    _sahurId,
    _gununDuasiId,
    _cumaId,
    71,
    72,
    73,
    74,
    75,
    76,
    77,
  };

  static bool _yonetilenAlarmIdMi(int id) =>
      _yonetilenAlarmIdleri.contains(id) ||
      (id >= _cokGunlukIdBaslangic &&
          id <
              _cokGunlukIdBaslangic +
                  _maksimumCokGunlukSayi * _cokGunlukGunAdimi);

  @visibleForTesting
  static int cokGunlukVakitId(int gunIndeksi, int vakitIndeksi) =>
      _cokGunlukIdBaslangic +
      gunIndeksi * _cokGunlukGunAdimi +
      vakitIndeksi;

  @visibleForTesting
  static int cokGunlukHatirlatmaId(int gunIndeksi, int vakitIndeksi) =>
      _cokGunlukIdBaslangic +
      gunIndeksi * _cokGunlukGunAdimi +
      10 +
      vakitIndeksi;

  @visibleForTesting
  static int cokGunlukSahurId(int gunIndeksi) =>
      _cokGunlukIdBaslangic + gunIndeksi * _cokGunlukGunAdimi + 16;

  @visibleForTesting
  static int cokGunlukCumaId(int gunIndeksi) =>
      _cokGunlukIdBaslangic + gunIndeksi * _cokGunlukGunAdimi + 17;

  static int _varsayilanPlanGunSayisi() =>
      defaultTargetPlatform == TargetPlatform.iOS ? 4 : _maksimumCokGunlukSayi;

  static String _isoTarihMetni(DateTime tarih) =>
      '${tarih.year.toString().padLeft(4, '0')}-'
      '${tarih.month.toString().padLeft(2, '0')}-'
      '${tarih.day.toString().padLeft(2, '0')}';

  static String _bildirimImzasi(
    Map<String, dynamic> vakitler,
    tz.TZDateTime gun, {
    required AndroidScheduleMode planlamaModu,
    tz.TZDateTime? sahurZamani,
    String? cokGunlukImza,
  }) {
    final saatler = _vakitAnahtarlari
        .map((k) => vakitler[k]?.toString() ?? '')
        .join('|');
    final bolge = vakitler['_timezone']?.toString() ?? '';
    final yerelBolge = tz.local.name;
    final tarih = _isoTarihMetni(gun);
    final kapali = (_kapaliVakitler().toList()..sort()).join(',');
    final sessiz = StorageService.sessizSaatlerAcik()
        ? '${StorageService.sessizBaslangicDakika()}-'
              '${StorageService.sessizBitisDakika()}'
        : 'kapali';
    final hatirlatma = StorageService.vakitHatirlatmaDakika();
    final vakitHatirlatmalari =
        (StorageService.vakitHatirlatmalariSync().entries.toList()
              ..sort((a, b) => a.key.compareTo(b.key)))
            .map((e) => '${e.key}=${e.value}')
            .join(',');
    final bugunSessiz =
        (StorageService.bugunSessizVakitler(gunIso: tarih).toList()..sort())
            .join(',');
    final yarinGun = tz.TZDateTime(
      gun.location,
      gun.year,
      gun.month,
      gun.day + 1,
    );
    final yarinSessiz =
        (StorageService.bugunSessizVakitler(
              gunIso: _isoTarihMetni(yarinGun),
            ).toList()
              ..sort())
            .join(',');
    final yarinSessizEki = yarinSessiz.isNotEmpty ? '|y:$yarinSessiz' : '';
    final sahur = sahurZamani != null
        ? 'sahur:${_isoTarihMetni(sahurZamani)}'
        : 'yok';
    const ses = '0';
    final cuma = StorageService.cumaBildirimi() ? 'cuma' : 'yok';
    final modEtiketi = planlamaModu == AndroidScheduleMode.exactAllowWhileIdle
        ? 'exact'
        : 'inexact';
    final dil = LanguageManager.current;
    final cokGunluk =
        cokGunlukImza != null && cokGunlukImza.isNotEmpty
            ? '|$cokGunlukImza'
            : '';
    return 'v2|$tarih|$bolge|$yerelBolge|$saatler|$kapali|$sessiz|$hatirlatma|'
        '$vakitHatirlatmalari|$bugunSessiz$yarinSessizEki|$sahur|$ses|$cuma|'
        '$dil$cokGunluk|$modEtiketi';
  }

  @visibleForTesting
  static String bildirimImzasi(
    Map<String, dynamic> vakitler,
    tz.TZDateTime gun, {
    required AndroidScheduleMode planlamaModu,
    tz.TZDateTime? sahurZamani,
    String? cokGunlukImza,
  }) => _bildirimImzasi(
    vakitler,
    gun,
    planlamaModu: planlamaModu,
    sahurZamani: sahurZamani,
    cokGunlukImza: cokGunlukImza,
  );

  static Future<void> _eskiAlarmlariTemizle(Set<int> beklenenIdler) async {
    try {
      final bekleyen = await _plugin.pendingNotificationRequests();
      for (final istek in bekleyen) {
        if (_yonetilenAlarmIdMi(istek.id) &&
            !beklenenIdler.contains(istek.id)) {
          await _plugin.cancel(id: istek.id);
        }
      }
    } catch (e) {
      debugPrint('Eski vakit alarmları temizlenemedi: $e');
    }
  }

  static Future<bool> _planlarKuruluMu(Set<int> beklenenIdler) async {
    try {
      final bekleyen = await _plugin.pendingNotificationRequests();
      final idler = bekleyen.map((e) => e.id).toSet();
      return beklenenIdler.every(idler.contains) &&
          idler
              .where(_yonetilenAlarmIdMi)
              .every(beklenenIdler.contains);
    } catch (e) {
      debugPrint('Bekleyen bildirimler okunamadı: $e');
      return false;
    }
  }

  static Future<void> schedulePrayerNotifications(
    Map<String, dynamic> vakitler, {
    bool force = false,
    bool tarihiKaydet = true,
    List<Map<String, dynamic>>? gunlukVakitler,
  }) {
    if (vakitler.isEmpty) return Future<void>.value();

    return _siradaCalistir(
      () => _schedulePrayerNotificationsInternal(
        vakitler,
        force: force,
        tarihiKaydet: tarihiKaydet,
        gunlukVakitler: gunlukVakitler,
      ),
    );
  }

  static bool _gunlerTutarliMi(
    Map<String, dynamic> bugunVakitler,
    List<Map<String, dynamic>> gunler,
    String konumBugunIso,
  ) {
    if (gunler.length < 2) return false;
    final ilk = gunler.first;
    final ilkIso = ilk['iso']?.toString().trim() ?? '';
    if (ilkIso != konumBugunIso) return false;
    final bImsak =
        _saatDakikaCoz(bugunVakitler['Fajr']) ??
        _saatDakikaCoz(bugunVakitler['imsak']);
    final gImsak =
        _saatDakikaCoz(ilk['Fajr']) ?? _saatDakikaCoz(ilk['imsak']);
    final bOgle =
        _saatDakikaCoz(bugunVakitler['Dhuhr']) ??
        _saatDakikaCoz(bugunVakitler['ogle']);
    final gOgle =
        _saatDakikaCoz(ilk['Dhuhr']) ?? _saatDakikaCoz(ilk['ogle']);
    return bImsak != null &&
        bOgle != null &&
        bImsak == gImsak &&
        bOgle == gOgle;
  }

  static String? _vakitHaritaIsoCoz(Map<String, dynamic> vakitler) {
    final iso = vakitler['iso']?.toString().trim() ?? '';
    if (iso.length == 10 && iso[4] == '-' && iso[7] == '-') {
      return iso;
    }
    final tarih = vakitler['tarih']?.toString().trim() ?? '';
    final parca = tarih.split('.');
    if (parca.length == 3 &&
        parca[0].length == 2 &&
        parca[1].length == 2 &&
        parca[2].length == 4) {
      return '${parca[2]}-${parca[1]}-${parca[0]}';
    }
    return null;
  }

  @visibleForTesting
  static List<Map<String, dynamic>> bugunuCokGunlukListeyeEkle(
    Map<String, dynamic> bugunVakitler,
    List<Map<String, dynamic>> gunler,
    String konumBugunIso,
  ) {
    if (gunler.isEmpty) return gunler;
    final ilkIso = gunler.first['iso']?.toString().trim() ?? '';
    if (ilkIso.isEmpty || ilkIso.compareTo(konumBugunIso) <= 0) {
      return gunler;
    }
    final vakitIso = _vakitHaritaIsoCoz(bugunVakitler);
    if (vakitIso != null && vakitIso != konumBugunIso) {
      return gunler;
    }
    return <Map<String, dynamic>>[
      <String, dynamic>{...bugunVakitler, 'iso': konumBugunIso},
      ...gunler,
    ];
  }

  static int? _hatirlatmaVakitIndeksi(int id) {
    if (id >= _hatirlatmaIdBaslangic &&
        id < _hatirlatmaIdBaslangic + _vakitAnahtarlari.length) {
      return id - _hatirlatmaIdBaslangic;
    }
    if (id < _cokGunlukIdBaslangic ||
        id >=
            _cokGunlukIdBaslangic +
                _maksimumCokGunlukSayi * _cokGunlukGunAdimi) {
      return null;
    }
    final ofset = (id - _cokGunlukIdBaslangic) % _cokGunlukGunAdimi;
    if (ofset >= 10 && ofset < 10 + _vakitAnahtarlari.length) {
      return ofset - 10;
    }
    return null;
  }

  @visibleForTesting
  static bool aktifHatirlatmaSilinmeliMi({
    required int id,
    required Map<String, dynamic> vakitler,
    required tz.Location konum,
    required tz.TZDateTime konumSimdi,
    required tz.TZDateTime simdi,
    int? hatirlatmaDakika,
  }) {
    final vakitIndeksi = _hatirlatmaVakitIndeksi(id);
    if (vakitIndeksi == null) return false;
    final hatirlatmaDk =
        hatirlatmaDakika ?? StorageService.vakitHatirlatmaDakikaFor(vakitIndeksi);
    if (hatirlatmaDk <= 0) return true;
    final birincil = vakitler[_vakitAnahtarlari[vakitIndeksi]];
    final yedek = vakitler[vakitYedekAnahtarlari[vakitIndeksi]];
    final cozulmus = _saatDakikaCoz(birincil) ?? _saatDakikaCoz(yedek);
    if (cozulmus == null) return false;
    for (var gunFarki = 0; gunFarki <= 1; gunFarki++) {
      final vakitKaynak = tz.TZDateTime(
        konum,
        konumSimdi.year,
        konumSimdi.month,
        konumSimdi.day + gunFarki,
        cozulmus.saat,
        cozulmus.dakika,
      );
      final vakitYerel = tz.TZDateTime.from(vakitKaynak, tz.local);
      final baslangic = vakitYerel.subtract(Duration(minutes: hatirlatmaDk));
      if (!simdi.isBefore(baslangic) && simdi.isBefore(vakitYerel)) {
        return false;
      }
    }
    return true;
  }

  static Future<void> _gecmisHatirlatmalariTemizle(
    Map<String, dynamic> vakitler,
    tz.Location konum,
    tz.TZDateTime konumSimdi,
    tz.TZDateTime simdi,
  ) async {
    try {
      final aktifler = await _plugin.getActiveNotifications();
      for (final n in aktifler) {
        final id = n.id;
        if (id == null) continue;
        if (aktifHatirlatmaSilinmeliMi(
          id: id,
          vakitler: vakitler,
          konum: konum,
          konumSimdi: konumSimdi,
          simdi: simdi,
        )) {
          await _plugin.cancel(id: id);
        }
      }
    } catch (_) {}
  }

  static Future<void> _schedulePrayerNotificationsInternal(
    Map<String, dynamic> vakitler, {
    bool force = false,
    bool tarihiKaydet = true,
    List<Map<String, dynamic>>? gunlukVakitler,
  }) async {
    await init();

    final konum = _vakitKonumu(vakitler);
    final konumSimdi = tz.TZDateTime.now(konum);
    final simdi = tz.TZDateTime.now(tz.local);
    await _gecmisHatirlatmalariTemizle(vakitler, konum, konumSimdi, simdi);
    final kapali = _kapaliVakitler();
    final konumBugunIso = _isoTarihMetni(konumSimdi);
    final bugunSessiz = StorageService.bugunSessizVakitler(
      gunIso: konumBugunIso,
    );
    final konumYarin = tz.TZDateTime(
      konum,
      konumSimdi.year,
      konumSimdi.month,
      konumSimdi.day + 1,
    );
    final yarinSessiz = StorageService.bugunSessizVakitler(
      gunIso: _isoTarihMetni(konumYarin),
    );

    final planGunSayisi = _varsayilanPlanGunSayisi();
    var adayGunler = gunlukVakitler;
    if (adayGunler == null) {
      final kayitliSehir =
          (StorageService.loadAllSync()['city'] as String?)?.trim() ?? '';
      if (kayitliSehir.isNotEmpty &&
          kayitliSehir != StorageService.varsayilanSehir) {
        adayGunler = await PrayerService.cachedUpcomingPrayerDays(
          kayitliSehir,
          gunSayisi: planGunSayisi,
          baslangicIso: konumBugunIso,
        );
      }
    }

    if (adayGunler != null && adayGunler.isNotEmpty) {
      adayGunler = bugunuCokGunlukListeyeEkle(
        vakitler,
        adayGunler,
        konumBugunIso,
      );
    }

    final cokGunlukKullan =
        adayGunler != null &&
        _gunlerTutarliMi(vakitler, adayGunler, konumBugunIso);

    if (cokGunlukKullan) {
      final cokGunlukPlan = cokGunlukBildirimPlaniniHesapla(
        adayGunler,
        konum: konum,
        konumSimdi: konumSimdi,
        simdi: simdi,
        kapali: kapali,
        maksGun: planGunSayisi,
      );

      final prefs = await SharedPreferences.getInstance();
      var aktifMod = await _planlamaModu();
      final imza = _bildirimImzasi(
        vakitler,
        konumSimdi,
        planlamaModu: aktifMod,
        cokGunlukImza: cokGunlukPlan.gunlukImza,
      );
      if (!force && prefs.getString('son_bildirim_imzasi') == imza) {
        final simdiKontrol = DateTime.now();
        final son = _sonAlarmDogrulama;
        final fark = son == null ? null : simdiKontrol.difference(son);
        final yeniDogrulandi =
            fark != null && !fark.isNegative && fark < _dogrulamaAraligi;
        if (yeniDogrulandi ||
            await _planlarKuruluMu(cokGunlukPlan.beklenenIdler)) {
          if (!yeniDogrulandi) {
            _sonAlarmDogrulama = simdiKontrol;
          }
          if (tarihiKaydet) {
            try {
              await prefs.setString('son_bildirim_tarihi', konumBugunIso);
            } catch (_) {}
          }
          return;
        }
        debugPrint('Çok günlük vakit alarmları eksik, yeniden kuruluyor.');
      }

      final toplamPlan = cokGunlukPlan.alarmlar.length;
      var planlananSayisi = 0;
      var hepsiBasarili = true;
      for (final alarm in cokGunlukPlan.alarmlar) {
        final sonuc = await _guvenliZonedScheduleSonuc(
          id: alarm.id,
          title: alarm.title,
          body: alarm.body,
          scheduledDate: alarm.zaman,
          notificationDetails: alarm.aksiyonlu
              ? _hatirlatmaDetaylari(hatirlatmaDk: alarm.hatirlatmaDakika)
              : _detaylar(),
          androidScheduleMode: aktifMod,
          payload: alarm.payload,
          matchDateTimeComponents: alarm.tekrar,
        );
        if (sonuc.durum == _PlanlamaSonucu.basarisiz) {
          hepsiBasarili = false;
        } else {
          if (sonuc.durum == _PlanlamaSonucu.planlandi) {
            planlananSayisi++;
          }
          if (sonuc.mod != null && sonuc.mod != aktifMod) {
            aktifMod = sonuc.mod!;
          }
        }
      }

      final imzaKaydedilebilir =
          hepsiBasarili && (toplamPlan == 0 || planlananSayisi > 0);
      if (imzaKaydedilebilir) {
        await _eskiAlarmlariTemizle(cokGunlukPlan.beklenenIdler);
      }

      try {
        if (imzaKaydedilebilir) {
          final kaydedilenImza = _bildirimImzasi(
            vakitler,
            konumSimdi,
            planlamaModu: aktifMod,
            cokGunlukImza: cokGunlukPlan.gunlukImza,
          );
          await prefs.setString('son_bildirim_imzasi', kaydedilenImza);
          if (tarihiKaydet) {
            await prefs.setString('son_bildirim_tarihi', konumBugunIso);
          }
          _sonAlarmDogrulama = DateTime.now();
        } else {
          await prefs.remove('son_bildirim_imzasi');
        }
      } catch (_) {}
      return;
    }

    final bildirimPlani = bildirimPlaniniHesapla(
      vakitler,
      konum: konum,
      konumSimdi: konumSimdi,
      simdi: simdi,
      kapali: kapali,
      bugunSessiz: bugunSessiz,
      yarinSessiz: yarinSessiz,
    );

    final prefs = await SharedPreferences.getInstance();
    var aktifMod = await _planlamaModu();
    final imza = _bildirimImzasi(
      vakitler,
      konumSimdi,
      planlamaModu: aktifMod,
      sahurZamani: bildirimPlani.sahurZamani,
    );
    if (!force && prefs.getString('son_bildirim_imzasi') == imza) {
      final simdiKontrol = DateTime.now();
      final son = _sonAlarmDogrulama;
      final fark = son == null ? null : simdiKontrol.difference(son);
      final yeniDogrulandi =
          fark != null && !fark.isNegative && fark < _dogrulamaAraligi;
      if (yeniDogrulandi ||
          await _planlarKuruluMu(bildirimPlani.beklenenIdler)) {
        if (!yeniDogrulandi) {
          _sonAlarmDogrulama = simdiKontrol;
        }
        if (tarihiKaydet) {
          try {
            await prefs.setString('son_bildirim_tarihi', konumBugunIso);
          } catch (_) {}
        }
        return;
      }
      debugPrint('Vakit alarmları eksik, yeniden kuruluyor.');
    }

    var toplamPlan = 0;
    var planlananSayisi = 0;
    var hepsiBasarili = true;
    Future<void> planla({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required NotificationDetails notificationDetails,
      String? payload,
      DateTimeComponents? matchDateTimeComponents,
    }) async {
      toplamPlan++;
      final sonuc = await _guvenliZonedScheduleSonuc(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: aktifMod,
        payload: payload,
        matchDateTimeComponents: matchDateTimeComponents,
      );
      if (sonuc.durum == _PlanlamaSonucu.basarisiz) {
        hepsiBasarili = false;
      } else {
        if (sonuc.durum == _PlanlamaSonucu.planlandi) {
          planlananSayisi++;
        }
        if (sonuc.mod != null && sonuc.mod != aktifMod) {
          aktifMod = sonuc.mod!;
        }
      }
    }

    final cumaZamani = bildirimPlani.cumaZamani;
    final tekSeferlik = bildirimPlani.tekSeferlikIdler;

    for (final plan in bildirimPlani.vakitPlanlari) {
      if (plan.index == 2 && cumaZamani != null) {
        for (final entry in bildirimPlani.ogleHaftalikPlanlar.entries) {
          await planla(
            id: entry.key,
            title: vakitBildirimBasligi(plan.index),
            body: vakitBildirimGovdesi(plan.index, plan.saat),
            scheduledDate: entry.value,
            notificationDetails: _detaylar(),
            matchDateTimeComponents: tekSeferlik.contains(entry.key)
                ? null
                : DateTimeComponents.dayOfWeekAndTime,
          );
        }
      } else {
        await planla(
          id: plan.index,
          title: vakitBildirimBasligi(plan.index),
          body: vakitBildirimGovdesi(plan.index, plan.saat),
          scheduledDate: plan.zaman,
          notificationDetails: _detaylar(),
          matchDateTimeComponents: tekSeferlik.contains(plan.index)
              ? null
              : DateTimeComponents.time,
        );
      }
    }

    for (final entry in bildirimPlani.hatirlatmaZamanlari.entries) {
      final index = entry.key;
      final hatirlatmaZamani = entry.value;
      final hatirlatmaDk = bildirimPlani.hatirlatmalar[index] ?? 0;
      final hatirlatmaId = _hatirlatmaIdBaslangic + index;
      final saatMetni = bildirimPlani.hatirlatmaSaatleri[index] ?? '';
      final hedefIso = bildirimPlani.hatirlatmaHedefIsolari[index];
      await planla(
        id: hatirlatmaId,
        title: vakitHatirlatmaBasligi(index),
        body:
            '$hatirlatmaDk ${ceviri('dk_once')} • '
            '\u2066${saatGoster(saatMetni)}\u2069',
        scheduledDate: hatirlatmaZamani,
        notificationDetails: _hatirlatmaDetaylari(hatirlatmaDk: hatirlatmaDk),
        payload: hedefIso != null ? 'vakit:$index:$hedefIso' : 'vakit:$index',
        matchDateTimeComponents: tekSeferlik.contains(hatirlatmaId)
            ? null
            : DateTimeComponents.time,
      );
    }

    final sahurZamani = bildirimPlani.sahurZamani;
    if (sahurZamani != null) {
      await planla(
        id: _sahurId,
        title: ceviri('sahur'),
        body: ceviri('sahur_hatirlatma'),
        scheduledDate: sahurZamani,
        notificationDetails: _detaylar(),
        matchDateTimeComponents:
            bildirimPlani.sahurTekrarlanir &&
                !tekSeferlik.contains(_sahurId)
            ? DateTimeComponents.time
            : null,
      );
    }

    if (cumaZamani != null) {
      await planla(
        id: _cumaId,
        title: ceviri('cuma_bildirim_baslik'),
        body: ceviri('cuma_bildirim_metni'),
        scheduledDate: cumaZamani,
        notificationDetails: _detaylar(),
        matchDateTimeComponents: tekSeferlik.contains(_cumaId)
            ? null
            : DateTimeComponents.dayOfWeekAndTime,
      );
    }

    final imzaKaydedilebilir =
        hepsiBasarili && (toplamPlan == 0 || planlananSayisi > 0);
    if (imzaKaydedilebilir) {
      await _eskiAlarmlariTemizle(bildirimPlani.beklenenIdler);
    }

    try {
      if (imzaKaydedilebilir) {
        final kaydedilenImza = _bildirimImzasi(
          vakitler,
          konumSimdi,
          planlamaModu: aktifMod,
          sahurZamani: bildirimPlani.sahurZamani,
        );
        await prefs.setString('son_bildirim_imzasi', kaydedilenImza);
        if (tarihiKaydet) {
          await prefs.setString('son_bildirim_tarihi', konumBugunIso);
        }
        _sonAlarmDogrulama = DateTime.now();
      } else {
        await prefs.remove('son_bildirim_imzasi');
      }
    } catch (_) {}
  }

  @visibleForTesting
  static BildirimPlani bildirimPlaniniHesapla(
    Map<String, dynamic> vakitler, {
    required tz.Location konum,
    required tz.TZDateTime konumSimdi,
    required tz.TZDateTime simdi,
    Set<int>? kapali,
    Set<int>? bugunSessiz,
    Set<int>? yarinSessiz,
  }) {
    final kapaliVakitler = kapali ?? _kapaliVakitler();
    final konumBugunIso = _isoTarihMetni(konumSimdi);
    final konumYarin = tz.TZDateTime(
      konum,
      konumSimdi.year,
      konumSimdi.month,
      konumSimdi.day + 1,
    );
    final konumYarinIso = _isoTarihMetni(konumYarin);
    final sessizVakitler =
        bugunSessiz ??
        StorageService.bugunSessizVakitler(gunIso: konumBugunIso);
    final yarinSessizVakitler =
        yarinSessiz ??
        (bugunSessiz == null
            ? StorageService.bugunSessizVakitler(gunIso: konumYarinIso)
            : const <int>{});

    final vakitIso = _vakitHaritaIsoCoz(vakitler);
    final veriBayat = vakitIso != null && vakitIso != konumBugunIso;
    final planlar = vakitPlanlariniHesapla(
      vakitler,
      konum: konum,
      konumSimdi: konumSimdi,
      simdi: simdi,
      bugunSessiz: sessizVakitler,
      yarinSessiz: yarinSessizVakitler,
    );

    final hatirlatmalar = {
      for (final plan in planlar)
        plan.index: StorageService.vakitHatirlatmaDakikaFor(plan.index),
    };
    final kurulacaklar = planlar
        .where(
          (p) => !kapaliVakitler.contains(p.index) && !_sessizAralikta(p.zaman),
        )
        .toList(growable: false);

    tz.TZDateTime? sahurZamani;
    var sahurTekrarlanir = false;
    if (StorageService.sahurAlarmi()) {
      final imsakSaat =
          _saatDakikaCoz(vakitler['Fajr']) ?? _saatDakikaCoz(vakitler['imsak']);
      if (imsakSaat != null) {
        try {
          final saat = imsakSaat.saat;
          final dakika = imsakSaat.dakika;
          var kaynakImsak = tz.TZDateTime(
            konum,
            konumSimdi.year,
            konumSimdi.month,
            konumSimdi.day,
            saat,
            dakika,
          );
          var kaynak = kaynakImsak.subtract(const Duration(minutes: 30));
          var zaman = tz.TZDateTime.from(kaynak, tz.local);
          if (!zaman.isAfter(simdi)) {
            kaynakImsak = tz.TZDateTime(
              konum,
              konumSimdi.year,
              konumSimdi.month,
              konumSimdi.day + 1,
              saat,
              dakika,
            );
            kaynak = kaynakImsak.subtract(const Duration(minutes: 30));
            zaman = tz.TZDateTime.from(kaynak, tz.local);
          }
          final imsakTarihi = DateTime(
            kaynakImsak.year,
            kaynakImsak.month,
            kaynakImsak.day,
          );
          final bugunTarihi = DateTime(
            konumSimdi.year,
            konumSimdi.month,
            konumSimdi.day,
          );
          final bugunMu = imsakTarihi == bugunTarihi;
          final ramazanMi = _ramazanGunuMu(
            imsakTarihi,
            bugunMu ? vakitler['hicri'] : null,
          );
          final yarinTarihi = DateTime(
            imsakTarihi.year,
            imsakTarihi.month,
            imsakTarihi.day + 1,
          );
          final yarinRamazanMi = _ramazanGunuMu(yarinTarihi, null);
          if (ramazanMi && !_sessizAralikta(zaman)) {
            sahurZamani = zaman;
            sahurTekrarlanir = !veriBayat && yarinRamazanMi;
          }
        } catch (e) {
          debugPrint('Sahur alarmı hesaplanamadı: $e');
        }
      }
    }

    tz.TZDateTime? cumaZamani;
    if (StorageService.cumaBildirimi() && !kapaliVakitler.contains(2)) {
      final ogle = planlar.where((p) => p.index == 2).toList();
      if (ogle.isNotEmpty) {
        final aday = cumaBildirimZamaniHesapla(
          konum: konum,
          konumSimdi: konumSimdi,
          simdi: simdi,
          kaynakSaat: ogle.first.kaynakSaat,
          kaynakDakika: ogle.first.kaynakDakika,
          bugunOgleSessiz: sessizVakitler.contains(2),
          yarinOgleSessiz: yarinSessizVakitler.contains(2),
        );
        if (aday != null && !_sessizAralikta(aday)) {
          cumaZamani = aday;
        }
      }
    }

    final vakitPlanlari = <VakitPlani>[];
    final hatirlatmaZamanlari = <int, tz.TZDateTime>{};
    final hatirlatmaSaatleri = <int, String>{};
    final hatirlatmaHedefIsolari = <int, String>{};
    for (final plan in kurulacaklar) {
      final planKaynak = tz.TZDateTime.from(plan.zaman, konum);
      if (plan.index == 2 &&
          cumaZamani != null &&
          plan.zaman.isAtSameMomentAs(cumaZamani)) {
        final ertesiKaynak = tz.TZDateTime(
          konum,
          planKaynak.year,
          planKaynak.month,
          planKaynak.day + 1,
          plan.kaynakSaat,
          plan.kaynakDakika,
        );
        final ertesiYerel = tz.TZDateTime.from(ertesiKaynak, tz.local);
        if (!_sessizAralikta(ertesiYerel)) {
          vakitPlanlari.add(
            VakitPlani(
              index: plan.index,
              saat: plan.saat,
              zaman: ertesiYerel,
              kaynakSaat: plan.kaynakSaat,
              kaynakDakika: plan.kaynakDakika,
            ),
          );
        }
      } else {
        vakitPlanlari.add(plan);
      }

      final hatirlatmaDk = hatirlatmalar[plan.index] ?? 0;
      if (hatirlatmaDk > 0) {
        var hedefKaynak = tz.TZDateTime(
          konum,
          planKaynak.year,
          planKaynak.month,
          planKaynak.day,
          plan.kaynakSaat,
          plan.kaynakDakika,
        );
        var hatirlatmaKaynak = hedefKaynak.subtract(
          Duration(minutes: hatirlatmaDk),
        );
        var hatirlatmaZamani = tz.TZDateTime.from(hatirlatmaKaynak, tz.local);
        if (!hatirlatmaZamani.isAfter(simdi)) {
          hedefKaynak = tz.TZDateTime(
            konum,
            planKaynak.year,
            planKaynak.month,
            planKaynak.day + 1,
            plan.kaynakSaat,
            plan.kaynakDakika,
          );
          hatirlatmaKaynak = hedefKaynak.subtract(
            Duration(minutes: hatirlatmaDk),
          );
          hatirlatmaZamani = tz.TZDateTime.from(hatirlatmaKaynak, tz.local);
        }
        if (!_sessizAralikta(hatirlatmaZamani)) {
          hatirlatmaZamanlari[plan.index] = hatirlatmaZamani;
          hatirlatmaSaatleri[plan.index] = plan.saat;
          hatirlatmaHedefIsolari[plan.index] = _isoTarihMetni(hedefKaynak);
        }
      }
    }

    final ogleHaftalikPlanlar = <int, tz.TZDateTime>{};
    final tekSeferlikIdler = <int>{};
    if (cumaZamani != null) {
      final oglePlanlari = vakitPlanlari.where((p) => p.index == 2);
      if (oglePlanlari.isNotEmpty) {
        final oglePlani = oglePlanlari.first;
        final ogleKaynak = tz.TZDateTime.from(oglePlani.zaman, konum);
        for (var gunFarki = 0; gunFarki < 7; gunFarki++) {
          final hedefKaynak = tz.TZDateTime(
            konum,
            ogleKaynak.year,
            ogleKaynak.month,
            ogleKaynak.day + gunFarki,
            oglePlani.kaynakSaat,
            oglePlani.kaynakDakika,
          );
          if (hedefKaynak.weekday == DateTime.friday) continue;
          final hedefYerel = tz.TZDateTime.from(hedefKaynak, tz.local);
          if (_sessizAralikta(hedefYerel)) continue;
          final hedefId = gunFarki == 0
              ? oglePlani.index
              : _ogleHaftalikIdBaslangic + hedefKaynak.weekday;
          ogleHaftalikPlanlar[hedefId] = hedefYerel;
          if ((sessizVakitler.contains(2) &&
                  hedefKaynak.weekday == konumSimdi.weekday) ||
              (yarinSessizVakitler.contains(2) &&
                  hedefKaynak.year == konumYarin.year &&
                  hedefKaynak.month == konumYarin.month &&
                  hedefKaynak.day == konumYarin.day)) {
            tekSeferlikIdler.add(hedefId);
          }
        }
      }
    }

    if (veriBayat) {
      for (final plan in vakitPlanlari) {
        tekSeferlikIdler.add(plan.index);
      }
      for (final index in hatirlatmaZamanlari.keys) {
        tekSeferlikIdler.add(_hatirlatmaIdBaslangic + index);
      }
      tekSeferlikIdler.addAll(ogleHaftalikPlanlar.keys);
      if (cumaZamani != null) tekSeferlikIdler.add(_cumaId);
      tekSeferlikIdler.add(_sahurId);
    }
    for (final plan in vakitPlanlari) {
      final sessiz =
          sessizVakitler.contains(plan.index) ||
          yarinSessizVakitler.contains(plan.index);
      if (!veriBayat && !sessiz) continue;
      if (!(plan.index == 2 && cumaZamani != null)) {
        tekSeferlikIdler.add(plan.index);
      }
      if (hatirlatmaZamanlari.containsKey(plan.index)) {
        tekSeferlikIdler.add(_hatirlatmaIdBaslangic + plan.index);
      }
    }
    if (cumaZamani != null &&
        ((sessizVakitler.contains(2) &&
                konumSimdi.weekday == DateTime.friday) ||
            (yarinSessizVakitler.contains(2) &&
                konumYarin.weekday == DateTime.friday))) {
      tekSeferlikIdler.add(_cumaId);
    }

    final beklenenIdler = <int>{
      for (final plan in vakitPlanlari)
        if (!(plan.index == 2 && cumaZamani != null)) plan.index,
      ...ogleHaftalikPlanlar.keys,
      ...hatirlatmaZamanlari.keys.map((i) => _hatirlatmaIdBaslangic + i),
      if (sahurZamani != null) _sahurId,
      if (cumaZamani != null) _cumaId,
    };

    return BildirimPlani(
      vakitPlanlari: vakitPlanlari,
      hatirlatmalar: hatirlatmalar,
      hatirlatmaZamanlari: hatirlatmaZamanlari,
      sahurZamani: sahurZamani,
      cumaZamani: cumaZamani,
      beklenenIdler: beklenenIdler,
      ogleHaftalikPlanlar: ogleHaftalikPlanlar,
      hatirlatmaSaatleri: hatirlatmaSaatleri,
      hatirlatmaHedefIsolari: hatirlatmaHedefIsolari,
      tekSeferlikIdler: tekSeferlikIdler,
      sahurTekrarlanir: sahurTekrarlanir,
    );
  }

  static DateTime? _isoTarihCoz(String? iso) {
    if (iso == null) return null;
    final temiz = iso.trim();
    final parca = temiz.split('-');
    if (parca.length != 3) return null;
    final yil = int.tryParse(parca[0]);
    final ay = int.tryParse(parca[1]);
    final gun = int.tryParse(parca[2]);
    if (yil == null || ay == null || gun == null) return null;
    final tarih = DateTime(yil, ay, gun);
    if (tarih.year != yil || tarih.month != ay || tarih.day != gun) {
      return null;
    }
    return tarih;
  }

  static bool _ramazanGunuMu(DateTime tarih, dynamic hicriHam) {
    final metin = hicriHam?.toString().trim() ?? '';
    if (metin.isNotEmpty) {
      final parca = metin.split('.');
      if (parca.length == 3) {
        final ay = int.tryParse(parca[1]);
        if (ay != null && ay >= 1 && ay <= 12) {
          return ay == 9;
        }
      }
    }
    return kaydirmaliHicriTariheCevir(tarih).ay == 9;
  }

  @visibleForTesting
  static CokGunlukBildirimPlani cokGunlukBildirimPlaniniHesapla(
    List<Map<String, dynamic>> gunlukVakitler, {
    required tz.Location konum,
    required tz.TZDateTime konumSimdi,
    required tz.TZDateTime simdi,
    Set<int>? kapali,
    Set<int>? bugunSessiz,
    int maksGun = 7,
  }) {
    final kapaliVakitler = kapali ?? _kapaliVakitler();
    final cumaAcik =
        StorageService.cumaBildirimi() && !kapaliVakitler.contains(2);
    final sahurAcik = StorageService.sahurAlarmi();
    final hatirlatmalar = {
      for (var i = 0; i < _vakitAnahtarlari.length; i++)
        i: StorageService.vakitHatirlatmaDakikaFor(i),
    };

    final konumBugun = DateTime(
      konumSimdi.year,
      konumSimdi.month,
      konumSimdi.day,
    );
    final tekilGunler = <String, ({DateTime tarih, Map<String, dynamic> veri})>{};
    for (final gunMap in gunlukVakitler) {
      final iso = gunMap['iso']?.toString().trim() ?? '';
      final tarih = _isoTarihCoz(iso);
      if (tarih == null || tarih.isBefore(konumBugun)) continue;
      tekilGunler.putIfAbsent(iso, () => (tarih: tarih, veri: gunMap));
    }

    final siraliIsolar = tekilGunler.keys.toList()..sort();
    final sinir = maksGun.clamp(1, _maksimumCokGunlukSayi);
    final secilenIsolar = siraliIsolar.take(sinir).toList(growable: false);

    final alarmlar = <PlanliAlarm>[];
    final imzaParcalari = <String>[];

    for (var g = 0; g < secilenIsolar.length; g++) {
      final iso = secilenIsolar[g];
      final kayit = tekilGunler[iso]!;
      final tarih = kayit.tarih;
      final gunMap = kayit.veri;
      final bugunMu =
          tarih.year == konumSimdi.year &&
          tarih.month == konumSimdi.month &&
          tarih.day == konumSimdi.day;
      final gunSessiz = bugunSessiz != null
          ? (bugunMu ? bugunSessiz : const <int>{})
          : StorageService.bugunSessizVakitler(gunIso: iso);
      final gunSaatleri = <String>[];

      for (var i = 0; i < _vakitAnahtarlari.length; i++) {
        final birincil = gunMap[_vakitAnahtarlari[i]];
        final yedek = gunMap[vakitYedekAnahtarlari[i]];
        final cozulmusBirincil = _saatDakikaCoz(birincil);
        final cozulmus = cozulmusBirincil ?? _saatDakikaCoz(yedek);
        if (cozulmus == null) {
          gunSaatleri.add('');
          continue;
        }
        final saatMetni = (cozulmusBirincil != null ? birincil : yedek)
            .toString();
        gunSaatleri.add(saatMetni);

        if (kapaliVakitler.contains(i) || gunSessiz.contains(i)) {
          continue;
        }

        final kaynakZaman = tz.TZDateTime(
          konum,
          tarih.year,
          tarih.month,
          tarih.day,
          cozulmus.saat,
          cozulmus.dakika,
        );
        final yerelZaman = tz.TZDateTime.from(kaynakZaman, tz.local);

        if (yerelZaman.isAfter(simdi) && !_sessizAralikta(yerelZaman)) {
          if (i == 2 && cumaAcik && kaynakZaman.weekday == DateTime.friday) {
            alarmlar.add(
              PlanliAlarm(
                id: cokGunlukCumaId(g),
                vakitIndeksi: 2,
                title: ceviri('cuma_bildirim_baslik'),
                body: ceviri('cuma_bildirim_metni'),
                zaman: yerelZaman,
                aksiyonlu: false,
                cumaMi: true,
                kaynakHaftaGunu: kaynakZaman.weekday,
              ),
            );
          } else {
            alarmlar.add(
              PlanliAlarm(
                id: cokGunlukVakitId(g, i),
                vakitIndeksi: i,
                title: vakitBildirimBasligi(i),
                body: vakitBildirimGovdesi(i, saatMetni),
                zaman: yerelZaman,
                aksiyonlu: false,
                kaynakHaftaGunu: kaynakZaman.weekday,
              ),
            );
          }
        }

        final hatirlatmaDk = hatirlatmalar[i] ?? 0;
        if (hatirlatmaDk > 0) {
          final hatirlatmaYerel = tz.TZDateTime.from(
            kaynakZaman.subtract(Duration(minutes: hatirlatmaDk)),
            tz.local,
          );
          if (hatirlatmaYerel.isAfter(simdi) &&
              !_sessizAralikta(hatirlatmaYerel)) {
            alarmlar.add(
              PlanliAlarm(
                id: cokGunlukHatirlatmaId(g, i),
                vakitIndeksi: i,
                title: vakitHatirlatmaBasligi(i),
                body:
                    '$hatirlatmaDk ${ceviri('dk_once')} • '
                    '\u2066${saatGoster(saatMetni)}\u2069',
                zaman: hatirlatmaYerel,
                aksiyonlu: true,
                payload: 'vakit:$i:$iso',
                hatirlatmaMi: true,
                kaynakHaftaGunu: kaynakZaman.weekday,
                hatirlatmaDakika: hatirlatmaDk,
              ),
            );
          }
        }
      }

      var ramazanGunu = false;
      if (sahurAcik) {
        final imsakSaat =
            _saatDakikaCoz(gunMap['Fajr']) ?? _saatDakikaCoz(gunMap['imsak']);
        if (imsakSaat != null) {
          ramazanGunu = _ramazanGunuMu(tarih, gunMap['hicri']);
          if (ramazanGunu) {
            final kaynakImsak = tz.TZDateTime(
              konum,
              tarih.year,
              tarih.month,
              tarih.day,
              imsakSaat.saat,
              imsakSaat.dakika,
            );
            final sahurYerel = tz.TZDateTime.from(
              kaynakImsak.subtract(const Duration(minutes: 30)),
              tz.local,
            );
            if (sahurYerel.isAfter(simdi) && !_sessizAralikta(sahurYerel)) {
              alarmlar.add(
                PlanliAlarm(
                  id: cokGunlukSahurId(g),
                  vakitIndeksi: 0,
                  title: ceviri('sahur'),
                  body: ceviri('sahur_hatirlatma'),
                  zaman: sahurYerel,
                  aksiyonlu: false,
                  sahurMu: true,
                  kaynakHaftaGunu: kaynakImsak.weekday,
                ),
              );
            }
          }
        }
      }

      final sessizEki = gunSessiz.isEmpty
          ? ''
          : ':s${(gunSessiz.toList()..sort()).join(",")}';
      imzaParcalari.add(
        '$iso:${gunSaatleri.join(",")}'
        '${sahurAcik ? ":r${ramazanGunu ? 1 : 0}" : ""}'
        '$sessizEki',
      );
    }

    final beklenenIdler = {for (final alarm in alarmlar) alarm.id};
    final gunlukImza =
        'multi2:${secilenIsolar.length}:${sahurAcik ? 1 : 0}|'
        '${imzaParcalari.join(";")}';

    return CokGunlukBildirimPlani(
      alarmlar: alarmlar,
      beklenenIdler: beklenenIdler,
      gunlukImza: gunlukImza,
    );
  }

  static final RegExp _saatRegex = RegExp(
    r'^(\d{1,2})\s*:\s*(\d{1,2})(?=$|\s|\(|:)',
  );

  static ({int saat, int dakika})? _saatDakikaCoz(dynamic ham) {
    if (ham == null) return null;
    final eslesme = _saatRegex.firstMatch(ham.toString().trim());
    if (eslesme == null) return null;
    final saat = int.tryParse(eslesme.group(1)!);
    final dakika = int.tryParse(eslesme.group(2)!);
    if (saat == null || dakika == null) return null;
    if (saat < 0 || saat > 23 || dakika < 0 || dakika > 59) return null;
    return (saat: saat, dakika: dakika);
  }

  @visibleForTesting
  static List<VakitPlani> vakitPlanlariniHesapla(
    Map<String, dynamic> vakitler, {
    required tz.Location konum,
    required tz.TZDateTime konumSimdi,
    required tz.TZDateTime simdi,
    Set<int> bugunSessiz = const {},
    Set<int> yarinSessiz = const {},
  }) {
    final planlar = <VakitPlani>[];
    for (var i = 0; i < _vakitAnahtarlari.length; i++) {
      final birincil = vakitler[_vakitAnahtarlari[i]];
      final yedek = vakitler[vakitYedekAnahtarlari[i]];
      final cozulmusBirincil = _saatDakikaCoz(birincil);
      final cozulmus = cozulmusBirincil ?? _saatDakikaCoz(yedek);
      if (cozulmus == null) continue;
      final saatMetni = (cozulmusBirincil != null ? birincil : yedek)
          .toString();

      try {
        final saat = cozulmus.saat;
        final dakika = cozulmus.dakika;

        final kaynakZaman = tz.TZDateTime(
          konum,
          konumSimdi.year,
          konumSimdi.month,
          konumSimdi.day,
          saat,
          dakika,
        );
        var planlananVakit = tz.TZDateTime.from(kaynakZaman, tz.local);

        if (!planlananVakit.isAfter(simdi) || bugunSessiz.contains(i)) {
          final hedefGunOfset = yarinSessiz.contains(i) ? 2 : 1;
          final hedefKaynak = tz.TZDateTime(
            konum,
            konumSimdi.year,
            konumSimdi.month,
            konumSimdi.day + hedefGunOfset,
            saat,
            dakika,
          );
          planlananVakit = tz.TZDateTime.from(hedefKaynak, tz.local);
        }

        planlar.add(
          VakitPlani(
            index: i,
            saat: saatMetni,
            zaman: planlananVakit,
            kaynakSaat: saat,
            kaynakDakika: dakika,
          ),
        );
      } catch (e) {
        debugPrint("Bildirim planlama hatası ($i): $e");
      }
    }
    return planlar;
  }

  @visibleForTesting
  static tz.TZDateTime? cumaBildirimZamaniHesapla({
    required tz.Location konum,
    required tz.TZDateTime konumSimdi,
    required tz.TZDateTime simdi,
    required int kaynakSaat,
    required int kaynakDakika,
    bool bugunOgleSessiz = false,
    bool yarinOgleSessiz = false,
  }) {
    try {
      final yarinKaynak = tz.TZDateTime(
        konum,
        konumSimdi.year,
        konumSimdi.month,
        konumSimdi.day + 1,
      );
      var kaynak = tz.TZDateTime(
        konum,
        konumSimdi.year,
        konumSimdi.month,
        konumSimdi.day,
        kaynakSaat,
        kaynakDakika,
      );
      var zaman = tz.TZDateTime.from(kaynak, tz.local);
      var deneme = 0;
      while ((kaynak.weekday != DateTime.friday ||
              !zaman.isAfter(simdi) ||
              (bugunOgleSessiz &&
                  kaynak.year == konumSimdi.year &&
                  kaynak.month == konumSimdi.month &&
                  kaynak.day == konumSimdi.day) ||
              (yarinOgleSessiz &&
                  kaynak.year == yarinKaynak.year &&
                  kaynak.month == yarinKaynak.month &&
                  kaynak.day == yarinKaynak.day)) &&
          deneme < 8) {
        kaynak = tz.TZDateTime(
          konum,
          kaynak.year,
          kaynak.month,
          kaynak.day + 1,
          kaynakSaat,
          kaynakDakika,
        );
        zaman = tz.TZDateTime.from(kaynak, tz.local);
        deneme++;
      }
      return zaman;
    } catch (e) {
      debugPrint('Cuma bildirimi hesaplanamadı: $e');
      return null;
    }
  }

  static Future<bool> shouldRefreshNotifications({
    Map<String, dynamic>? vakitler,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sonTarih = prefs.getString('son_bildirim_tarihi');
      DateTime referans = DateTime.now();
      if (vakitler != null &&
          vakitler.isNotEmpty &&
          tz.timeZoneDatabase.isInitialized) {
        referans = tz.TZDateTime.now(_vakitKonumu(vakitler));
      }
      final bugun =
          '${referans.year.toString().padLeft(4, '0')}-'
          '${referans.month.toString().padLeft(2, '0')}-'
          '${referans.day.toString().padLeft(2, '0')}';
      return sonTarih != bugun;
    } catch (_) {
      return true;
    }
  }
}

@visibleForTesting
class VakitPlani {
  final int index;
  final String saat;
  final tz.TZDateTime zaman;
  final int kaynakSaat;
  final int kaynakDakika;

  const VakitPlani({
    required this.index,
    required this.saat,
    required this.zaman,
    required this.kaynakSaat,
    required this.kaynakDakika,
  });
}

@visibleForTesting
class BildirimPlani {
  final List<VakitPlani> vakitPlanlari;
  final Map<int, int> hatirlatmalar;
  final Map<int, tz.TZDateTime> hatirlatmaZamanlari;
  final tz.TZDateTime? sahurZamani;
  final tz.TZDateTime? cumaZamani;
  final Set<int> beklenenIdler;
  final Map<int, tz.TZDateTime> ogleHaftalikPlanlar;
  final Map<int, String> hatirlatmaSaatleri;
  final Map<int, String> hatirlatmaHedefIsolari;
  final Set<int> tekSeferlikIdler;
  final bool sahurTekrarlanir;

  const BildirimPlani({
    required this.vakitPlanlari,
    required this.hatirlatmalar,
    required this.hatirlatmaZamanlari,
    required this.sahurZamani,
    required this.cumaZamani,
    required this.beklenenIdler,
    this.ogleHaftalikPlanlar = const {},
    this.hatirlatmaSaatleri = const {},
    this.hatirlatmaHedefIsolari = const {},
    this.tekSeferlikIdler = const {},
    this.sahurTekrarlanir = false,
  });
}

@visibleForTesting
class PlanliAlarm {
  final int id;
  final int vakitIndeksi;
  final String title;
  final String body;
  final tz.TZDateTime zaman;
  final bool aksiyonlu;
  final String? payload;
  final DateTimeComponents? tekrar;
  final bool cumaMi;
  final bool hatirlatmaMi;
  final bool sahurMu;
  final int kaynakHaftaGunu;
  final int? hatirlatmaDakika;

  const PlanliAlarm({
    required this.id,
    required this.vakitIndeksi,
    required this.title,
    required this.body,
    required this.zaman,
    required this.aksiyonlu,
    this.payload,
    this.tekrar,
    this.cumaMi = false,
    this.hatirlatmaMi = false,
    this.sahurMu = false,
    this.kaynakHaftaGunu = 1,
    this.hatirlatmaDakika,
  });
}

@visibleForTesting
class CokGunlukBildirimPlani {
  final List<PlanliAlarm> alarmlar;
  final Set<int> beklenenIdler;
  final String gunlukImza;

  const CokGunlukBildirimPlani({
    required this.alarmlar,
    required this.beklenenIdler,
    required this.gunlukImza,
  });
}
