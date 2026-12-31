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
  -8 * 3600000: 'America/Los_Angeles',
  -7 * 3600000: 'America/Denver',
  -6 * 3600000: 'America/Chicago',
  -5 * 3600000: 'America/New_York',
  (-4 * 3600000): 'America/Halifax',
  (-3 * 3600000): 'America/Sao_Paulo',
  (-3 * 3600000) - (30 * 60000): 'America/St_Johns',
  0: 'Europe/London',
  1 * 3600000: 'Europe/Berlin',
  2 * 3600000: 'Europe/Athens',
  3 * 3600000: 'Europe/Istanbul',
  (3 * 3600000) + (30 * 60000): 'Asia/Tehran',
  4 * 3600000: 'Asia/Dubai',
  (4 * 3600000) + (30 * 60000): 'Asia/Kabul',
  5 * 3600000: 'Asia/Karachi',
  (5 * 3600000) + (30 * 60000): 'Asia/Kolkata',
  (5 * 3600000) + (45 * 60000): 'Asia/Kathmandu',
  6 * 3600000: 'Asia/Dhaka',
  (6 * 3600000) + (30 * 60000): 'Asia/Yangon',
  7 * 3600000: 'Asia/Jakarta',
  8 * 3600000: 'Asia/Kuala_Lumpur',
  9 * 3600000: 'Asia/Tokyo',
  (9 * 3600000) + (30 * 60000): 'Australia/Darwin',
  10 * 3600000: 'Australia/Brisbane',
  11 * 3600000: 'Pacific/Noumea',
  12 * 3600000: 'Pacific/Auckland',
  13 * 3600000: 'Pacific/Tongatapu',
};

String _cozulmusBolgeAdi(String ham) => _aliasHaritasi[ham] ?? ham;

bool _dstKullanabilir(tz.Location konum) => konum.zones.length > 1;

tz.Location? _offsetIcinKonumSec(int offsetMs) {
  final tercih = _ofsetTercihleri[offsetMs];
  if (tercih != null) {
    final aday = tz.timeZoneDatabase.locations[tercih];
    if (aday != null &&
        aday.currentTimeZone.offset.inMilliseconds == offsetMs) {
      return aday;
    }
  }
  final eslesenler = tz.timeZoneDatabase.locations.values
      .where((loc) => loc.currentTimeZone.offset.inMilliseconds == offsetMs)
      .toList();
  if (eslesenler.isEmpty) return null;
  eslesenler.sort((a, b) {
    final aDst = _dstKullanabilir(a) ? 0 : 1;
    final bDst = _dstKullanabilir(b) ? 0 : 1;
    if (aDst != bDst) return aDst.compareTo(bDst);
    final aEtc = a.name.startsWith('Etc/') ? 1 : 0;
    final bEtc = b.name.startsWith('Etc/') ? 1 : 0;
    if (aEtc != bEtc) return aEtc.compareTo(bEtc);
    return a.name.compareTo(b.name);
  });
  return eslesenler.first;
}

void _yerelBolgeyiUygula(String? bolgeAdi, {int? offsetMs}) {
  if (bolgeAdi != null && bolgeAdi.isNotEmpty) {
    final ad = _cozulmusBolgeAdi(bolgeAdi);
    if (tz.timeZoneDatabase.locations.containsKey(ad)) {
      tz.setLocalLocation(tz.getLocation(ad));
      return;
    }
    debugPrint("Bilinmeyen saat dilimi adı, offset eşleştirmesine geçiliyor: $ad");
  }
  final ofset = offsetMs ?? DateTime.now().timeZoneOffset.inMilliseconds;
  final konum = _offsetIcinKonumSec(ofset);
  if (konum != null) {
    tz.setLocalLocation(konum);
    return;
  }
  final gecerliYedek = _ofsetTercihleri[ofset];
  if (gecerliYedek != null &&
      tz.timeZoneDatabase.locations.containsKey(gecerliYedek)) {
    tz.setLocalLocation(tz.getLocation(gecerliYedek));
  } else if (tz.timeZoneDatabase.locations.containsKey('Europe/Istanbul')) {
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  } else {
    tz.setLocalLocation(tz.UTC);
  }
}

Future<void> initLocalTimezone() {
  if (!tz.timeZoneDatabase.isInitialized) {
    tz.initializeTimeZones();
  }
  return _initFuture ??= _initLocalTimezone();
}

@visibleForTesting
void debugResetLocalTimezone() {
  _initFuture = null;
}

Future<void> refreshLocalTimezone() async {
  if (!tz.timeZoneDatabase.isInitialized) {
    tz.initializeTimeZones();
  }
  try {
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    _yerelBolgeyiUygula(timezoneInfo.identifier);
  } catch (e) {
    debugPrint("Saat dilimi yenilenemedi: $e");
    _yerelBolgeyiUygula(null);
  }
}

Future<void> _initLocalTimezone() async {
  try {
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    _yerelBolgeyiUygula(timezoneInfo.identifier);
  } catch (e) {
    debugPrint("Saat dilimi adı alınamadı: $e");
    _yerelBolgeyiUygula(null);
  }
}
