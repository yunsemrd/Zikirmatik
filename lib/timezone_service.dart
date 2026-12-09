import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

Future<void>? _initFuture;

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
    final name = timezoneInfo.identifier;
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
    final name = timezoneInfo.identifier;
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
