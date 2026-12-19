import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

Future<void>? _initFuture;

const Map<String, String> _aliasHaritasi = {
  'Asia/Calcutta': 'Asia/Kolkata',
  'Asia/Katmandu': 'Asia/Kathmandu',
  'Asia/Saigon': 'Asia/Ho_Chi_Minh',
  'Europe/Kiev': 'Europe/Kyiv',
  'Asia/Rangoon': 'Asia/Yangon',
  'US/Eastern': 'America/New_York',
  'US/Central': 'America/Chicago',
  'US/Mountain': 'America/Denver',
  'US/Pacific': 'America/Los_Angeles',
  'GMT': 'Etc/UTC',
};

const Map<int, String> _ofsetTercihleri = {
  3 * 3600000: 'Europe/Istanbul',
  2 * 3600000: 'Europe/Athens',
  1 * 3600000: 'Europe/Berlin',
  -5 * 3600000: 'America/New_York',
  4 * 3600000: 'Asia/Dubai',
  5 * 3600000: 'Asia/Karachi',
  (5 * 3600000) + (30 * 60000): 'Asia/Kolkata',
  7 * 3600000: 'Asia/Jakarta',
  8 * 3600000: 'Asia/Kuala_Lumpur',
};

String _cozulmusBolgeAdi(String ham) => _aliasHaritasi[ham] ?? ham;

Future<void> initLocalTimezone() {
  if (!tz.timeZoneDatabase.isInitialized) {
    tz.initializeTimeZones();
  }
  return _initFuture ??= _initLocalTimezone();
}

Future<void> refreshLocalTimezone() async {
  if (!tz.timeZoneDatabase.isInitialized) {
    tz.initializeTimeZones();
  }
  try {
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    final name = _cozulmusBolgeAdi(timezoneInfo.identifier);
    if (tz.timeZoneDatabase.locations.containsKey(name) &&
        tz.local.name != name) {
      tz.setLocalLocation(tz.getLocation(name));
    }
  } catch (e) {
    debugPrint("Saat dilimi yenilenemedi: $e");
  }
}

Future<void> _initLocalTimezone() async {
  try {
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    final name = _cozulmusBolgeAdi(timezoneInfo.identifier);
    if (tz.timeZoneDatabase.locations.containsKey(name)) {
      tz.setLocalLocation(tz.getLocation(name));
      return;
    }
    debugPrint(
        "Bilinmeyen saat dilimi adı, offset eşleştirmesine geçiliyor: $name");
  } catch (e) {
    debugPrint("Saat dilimi adı alınamadı: $e");
  }

  try {
    final now = DateTime.now();
    final offsetMs = now.timeZoneOffset.inMilliseconds;

    if (offsetMs == 0) {
      final utcLocation = tz.timeZoneDatabase.locations['Etc/UTC'] ??
          tz.timeZoneDatabase.locations['UTC'] ??
          tz.UTC;
      tz.setLocalLocation(utcLocation);
      return;
    }

    final tercih = _ofsetTercihleri[offsetMs];
    if (tercih != null && tz.timeZoneDatabase.locations.containsKey(tercih)) {
      final loc = tz.getLocation(tercih);
      if (loc.currentTimeZone.offset.inMilliseconds == offsetMs) {
        tz.setLocalLocation(loc);
        return;
      }
    }

    final matchingLocations = tz.timeZoneDatabase.locations.values
        .where((loc) => loc.currentTimeZone.offset.inMilliseconds == offsetMs)
        .toList();

    if (matchingLocations.isNotEmpty) {
      tz.setLocalLocation(matchingLocations.first);
    } else if (tz.timeZoneDatabase.locations.containsKey('Europe/Istanbul')) {
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    } else {
      tz.setLocalLocation(tz.UTC);
    }
  } catch (e) {
    debugPrint("Timezone ayarlama hatası: $e");
  }
}
