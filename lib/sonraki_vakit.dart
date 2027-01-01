import 'package:timezone/timezone.dart' as tz;

import 'vakit_anahtarlari.dart';

class SonrakiVakit {
  final int index;

  final DateTime zaman;

  const SonrakiVakit({required this.index, required this.zaman});

  String get anahtar => vakitCeviriAnahtarlari[index];
}

tz.Location? _sehirKonumu(Map<String, dynamic> vakitler) {
  final zone = vakitler['_timezone']?.toString().trim();
  if (zone != null &&
      zone.isNotEmpty &&
      tz.timeZoneDatabase.locations.containsKey(zone)) {
    return tz.getLocation(zone);
  }
  return null;
}

DateTime sehirDuvarSaati(Map<String, dynamic> vakitler, {DateTime? simdi}) {
  final location = _sehirKonumu(vakitler);
  if (location != null) {
    final t = simdi == null
        ? tz.TZDateTime.now(location)
        : tz.TZDateTime.from(simdi, location);
    return t.subtract(
      Duration(milliseconds: t.millisecond, microseconds: t.microsecond),
    );
  }

  final n = simdi ?? DateTime.now();
  return DateTime(n.year, n.month, n.day, n.hour, n.minute, n.second);
}

tz.TZDateTime _enErkenSonrakiOlusum(
  tz.Location konum,
  int yil,
  int ay,
  int gun,
  int saat,
  int dakika,
  tz.TZDateTime referans,
) {
  final aday = tz.TZDateTime(konum, yil, ay, gun, saat, dakika);
  final onceki = aday.subtract(const Duration(hours: 1));
  if (onceki.year == aday.year &&
      onceki.month == aday.month &&
      onceki.day == aday.day &&
      onceki.hour == aday.hour &&
      onceki.minute == aday.minute &&
      onceki.isAfter(referans)) {
    return onceki;
  }
  if (aday.isAfter(referans)) return aday;
  final sonraki = aday.add(const Duration(hours: 1));
  if (sonraki.year == aday.year &&
      sonraki.month == aday.month &&
      sonraki.day == aday.day &&
      sonraki.hour == aday.hour &&
      sonraki.minute == aday.minute &&
      sonraki.isAfter(referans)) {
    return sonraki;
  }
  return tz.TZDateTime(konum, yil, ay, gun + 1, saat, dakika);
}

SonrakiVakit? sonrakiVakitHesapla(
  Map<String, dynamic> vakitler,
  DateTime simdi,
) {
  SonrakiVakit? enYakin;
  final konum = _sehirKonumu(vakitler);

  for (var i = 0; i < vakitAnahtarlari.length; i++) {
    final toplamDakika = _saatDakika(vakitler[vakitAnahtarlari[i]]) ??
        _saatDakika(vakitler[vakitYedekAnahtarlari[i]]);
    if (toplamDakika == null) continue;

    final saat = toplamDakika ~/ 60;
    final dakika = toplamDakika % 60;
    final DateTime zaman;

    if (simdi is tz.TZDateTime) {
      final hedefKonum = konum ?? simdi.location;
      final referans = konum != null
          ? tz.TZDateTime.from(simdi, konum)
          : simdi;
      zaman = _enErkenSonrakiOlusum(
        hedefKonum,
        referans.year,
        referans.month,
        referans.day,
        saat,
        dakika,
        referans,
      );
    } else if (simdi.isUtc) {
      if (konum != null) {
        final referans = tz.TZDateTime.from(simdi, konum);
        zaman = _enErkenSonrakiOlusum(
          konum,
          referans.year,
          referans.month,
          referans.day,
          saat,
          dakika,
          referans,
        );
      } else {
        var aday = DateTime.utc(
          simdi.year,
          simdi.month,
          simdi.day,
          saat,
          dakika,
        );
        if (!aday.isAfter(simdi)) {
          aday = DateTime.utc(
            simdi.year,
            simdi.month,
            simdi.day + 1,
            saat,
            dakika,
          );
        }
        zaman = aday;
      }
    } else if (konum != null) {
      final sehirSimdi = tz.TZDateTime(
        konum,
        simdi.year,
        simdi.month,
        simdi.day,
        simdi.hour,
        simdi.minute,
        simdi.second,
        simdi.millisecond,
        simdi.microsecond,
      );
      final sehirAday = _enErkenSonrakiOlusum(
        konum,
        simdi.year,
        simdi.month,
        simdi.day,
        saat,
        dakika,
        sehirSimdi,
      );
      final fark = sehirAday.difference(sehirSimdi);
      final yerelAday = DateTime(
        sehirAday.year,
        sehirAday.month,
        sehirAday.day,
        sehirAday.hour,
        sehirAday.minute,
      );
      zaman = yerelAday.difference(simdi) == fark
          ? yerelAday
          : _DuvarZamani(
              duvar: DateTime.utc(
                sehirAday.year,
                sehirAday.month,
                sehirAday.day,
                sehirAday.hour,
                sehirAday.minute,
              ),
              an: simdi.add(fark),
            );
    } else {
      final simdiUtc = DateTime.utc(
        simdi.year,
        simdi.month,
        simdi.day,
        simdi.hour,
        simdi.minute,
        simdi.second,
        simdi.millisecond,
        simdi.microsecond,
      );
      var adayUtc = DateTime.utc(
        simdi.year,
        simdi.month,
        simdi.day,
        saat,
        dakika,
      );
      if (!adayUtc.isAfter(simdiUtc)) {
        adayUtc = DateTime.utc(
          simdi.year,
          simdi.month,
          simdi.day + 1,
          saat,
          dakika,
        );
      }
      zaman = DateTime(
        adayUtc.year,
        adayUtc.month,
        adayUtc.day,
        adayUtc.hour,
        adayUtc.minute,
      );
    }

    if (enYakin == null || zaman.isBefore(enYakin.zaman)) {
      enYakin = SonrakiVakit(index: i, zaman: zaman);
    }
  }

  return enYakin;
}

class _DuvarZamani implements DateTime {
  final DateTime _duvar;
  final DateTime _an;

  const _DuvarZamani({required DateTime duvar, required DateTime an})
      : _duvar = duvar,
        _an = an;

  @override
  bool get isUtc => false;

  @override
  int get year => _duvar.year;

  @override
  int get month => _duvar.month;

  @override
  int get day => _duvar.day;

  @override
  int get hour => _duvar.hour;

  @override
  int get minute => _duvar.minute;

  @override
  int get second => _duvar.second;

  @override
  int get millisecond => _duvar.millisecond;

  @override
  int get microsecond => _duvar.microsecond;

  @override
  int get weekday => _duvar.weekday;

  @override
  int get millisecondsSinceEpoch => _an.millisecondsSinceEpoch;

  @override
  int get microsecondsSinceEpoch => _an.microsecondsSinceEpoch;

  @override
  String get timeZoneName => _an.timeZoneName;

  @override
  Duration get timeZoneOffset => _an.timeZoneOffset;

  @override
  DateTime add(Duration duration) => _an.add(duration);

  @override
  DateTime subtract(Duration duration) => _an.subtract(duration);

  @override
  Duration difference(DateTime other) => _an.difference(other);

  @override
  bool isBefore(DateTime other) => _an.isBefore(other);

  @override
  bool isAfter(DateTime other) => _an.isAfter(other);

  @override
  bool isAtSameMomentAs(DateTime other) => _an.isAtSameMomentAs(other);

  @override
  int compareTo(DateTime other) => _an.compareTo(other);

  @override
  DateTime toLocal() => _an.toLocal();

  @override
  DateTime toUtc() => _an.toUtc();

  @override
  String toIso8601String() => _duvar.toIso8601String().replaceFirst('Z', '');

  @override
  String toString() => _duvar.toString().replaceFirst('Z', '');

  DateTime copyWith({
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    int? second,
    int? millisecond,
    int? microsecond,
    bool? isUtc,
  }) =>
      ((isUtc ?? this.isUtc) ? DateTime.utc : DateTime.new)(
        year ?? this.year,
        month ?? this.month,
        day ?? this.day,
        hour ?? this.hour,
        minute ?? this.minute,
        second ?? this.second,
        millisecond ?? this.millisecond,
        microsecond ?? this.microsecond,
      );

  @override
  bool operator ==(Object other) =>
      other is DateTime &&
      microsecondsSinceEpoch == other.microsecondsSinceEpoch &&
      isUtc == other.isUtc;

  @override
  int get hashCode => _an.hashCode;
}

final RegExp _saatRegex = RegExp(r'^(\d{1,2})\s*:\s*(\d{1,2})(?=$|\s|\(|:)');

int? _saatDakika(dynamic ham) {
  if (ham == null) return null;
  final eslesme = _saatRegex.firstMatch(ham.toString().trim());
  if (eslesme == null) return null;

  final saat = int.tryParse(eslesme.group(1)!);
  final dakika = int.tryParse(eslesme.group(2)!);
  if (saat == null || dakika == null) return null;
  if (saat < 0 || saat > 23 || dakika < 0 || dakika > 59) return null;

  return saat * 60 + dakika;
}
