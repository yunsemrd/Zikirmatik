import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../languages.dart';
import '../../saat_format.dart';
import '../../vakit_anahtarlari.dart';

export '../../vakit_anahtarlari.dart';

const List<IconData> vakitIkonlari = [
  Icons.nightlight_round,
  Icons.wb_sunny_outlined,
  Icons.wb_sunny_rounded,
  Icons.wb_twilight_rounded,
  Icons.nights_stay_outlined,
  Icons.dark_mode_outlined,
];

String vakitSaat(Map<String, dynamic> vakitler, int index) {
  final deger = vakitler[vakitAnahtarlari[index]] ??
      vakitler[vakitYedekAnahtarlari[index]] ??
      '--:--';
  return saatGoster(deger.toString());
}

String vakitEtiketi(int index, {required bool cuma}) {
  if (index == 2 && cuma) return ceviri('v_cuma');
  return ceviri(vakitCeviriAnahtarlari[index]);
}

bool cumaMi(Map<String, dynamic> vakitler) {
  try {
    final zone = vakitler['_timezone']?.toString();
    final now = (zone != null &&
            zone.isNotEmpty &&
            tz.timeZoneDatabase.locations.containsKey(zone))
        ? tz.TZDateTime.now(tz.getLocation(zone))
        : tz.TZDateTime.now(tz.local);
    return now.weekday == DateTime.friday;
  } catch (_) {
    return DateTime.now().weekday == DateTime.friday;
  }
}

String ikiHane(int deger) => deger.toString().padLeft(2, '0');
