import 'package:timezone/timezone.dart' as tz;

class KerahatVakitleri {
  final String sabahBitis;
  final String ogleBaslangic;
  final String aksamBaslangic;

  const KerahatVakitleri({
    required this.sabahBitis,
    required this.ogleBaslangic,
    required this.aksamBaslangic,
  });

  factory KerahatVakitleri.bos() {
    return const KerahatVakitleri(
      sabahBitis: "--:--",
      ogleBaslangic: "--:--",
      aksamBaslangic: "--:--",
    );
  }

  bool get bosMu =>
      sabahBitis == "--:--" &&
      ogleBaslangic == "--:--" &&
      aksamBaslangic == "--:--";

  factory KerahatVakitleri.hesapla(Map<String, dynamic> vakitler) {
    try {
      final gunesStr = _ilkDolu(vakitler['Sunrise'], vakitler['gunes']);
      final ogleStr = _ilkDolu(vakitler['Dhuhr'], vakitler['ogle']);
      final aksamStr = _ilkDolu(vakitler['Maghrib'], vakitler['aksam']);

      if (gunesStr == null || ogleStr == null || aksamStr == null) {
        return KerahatVakitleri.bos();
      }

      final konum = _konumCoz(vakitler);
      final tarih = konum == null ? null : _tarihCoz(vakitler, konum);

      return KerahatVakitleri(
        sabahBitis: _bolgeliSaatEkle(gunesStr, 45, konum: konum, tarih: tarih),
        ogleBaslangic: _bolgeliSaatEkle(ogleStr, -45, konum: konum, tarih: tarih),
        aksamBaslangic:
            _bolgeliSaatEkle(aksamStr, -45, konum: konum, tarih: tarih),
      );
    } catch (_) {
      return KerahatVakitleri.bos();
    }
  }

  static String? _ilkDolu(dynamic birincil, dynamic yedek) {
    final a = birincil?.toString().trim() ?? '';
    if (a.isNotEmpty) return a;
    final b = yedek?.toString().trim() ?? '';
    return b.isNotEmpty ? b : null;
  }

  static final RegExp _saatRegex =
      RegExp(r'^(\d{1,2})\s*:\s*(\d{1,2})(?=$|\s|\(|:)');
  static final RegExp _isoRegex = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})');
  static final RegExp _dmyRegex = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4})$');

  static tz.Location? _konumCoz(Map<String, dynamic> vakitler) {
    if (!tz.timeZoneDatabase.isInitialized) return null;
    final zone = vakitler['_timezone']?.toString().trim() ?? '';
    if (zone.isEmpty || !tz.timeZoneDatabase.locations.containsKey(zone)) {
      return null;
    }
    return tz.getLocation(zone);
  }

  static ({int yil, int ay, int gun}) _tarihCoz(
    Map<String, dynamic> vakitler,
    tz.Location konum,
  ) {
    final iso = vakitler['iso']?.toString().trim() ?? '';
    final mIso = _isoRegex.firstMatch(iso);
    if (mIso != null) {
      final yil = int.tryParse(mIso.group(1)!);
      final ay = int.tryParse(mIso.group(2)!);
      final gun = int.tryParse(mIso.group(3)!);
      if (yil != null && ay != null && gun != null && _gecerliTarih(yil, ay, gun)) {
        return (yil: yil, ay: ay, gun: gun);
      }
    }
    final tarih = vakitler['tarih']?.toString().trim() ?? '';
    final mDmy = _dmyRegex.firstMatch(tarih);
    if (mDmy != null) {
      final gun = int.tryParse(mDmy.group(1)!);
      final ay = int.tryParse(mDmy.group(2)!);
      final yil = int.tryParse(mDmy.group(3)!);
      if (yil != null && ay != null && gun != null && _gecerliTarih(yil, ay, gun)) {
        return (yil: yil, ay: ay, gun: gun);
      }
    }
    final simdi = tz.TZDateTime.now(konum);
    return (yil: simdi.year, ay: simdi.month, gun: simdi.day);
  }

  static bool _gecerliTarih(int yil, int ay, int gun) {
    if (ay < 1 || ay > 12 || gun < 1 || gun > 31) return false;
    final kontrol = DateTime.utc(yil, ay, gun);
    return kontrol.year == yil && kontrol.month == ay && kontrol.day == gun;
  }

  static ({int saat, int dakika}) _saatParcala(String saat) {
    final eslesme = _saatRegex.firstMatch(saat.trim());
    if (eslesme == null) {
      throw const FormatException('Geçersiz saat biçimi');
    }
    final saatDegeri = int.parse(eslesme.group(1)!);
    final dakikaDegeri = int.parse(eslesme.group(2)!);
    if (saatDegeri < 0 ||
        saatDegeri > 23 ||
        dakikaDegeri < 0 ||
        dakikaDegeri > 59) {
      throw const FormatException('Geçersiz saat aralığı');
    }
    return (saat: saatDegeri, dakika: dakikaDegeri);
  }

  static String _bolgeliSaatEkle(
    String saat,
    int dakika, {
    tz.Location? konum,
    ({int yil, int ay, int gun})? tarih,
  }) {
    final parca = _saatParcala(saat);
    if (konum != null && tarih != null) {
      final taban = tz.TZDateTime(
        konum,
        tarih.yil,
        tarih.ay,
        tarih.gun,
        parca.saat,
        parca.dakika,
      );
      final sonuc = taban.add(Duration(minutes: dakika));
      final yeniSaat = sonuc.hour.toString().padLeft(2, '0');
      final yeniDakika = sonuc.minute.toString().padLeft(2, '0');
      return '$yeniSaat:$yeniDakika';
    }
    return saatEkle(saat, dakika);
  }

  static String saatEkle(String saat, int dakika) {
    final parca = _saatParcala(saat);
    final toplamDakika =
        (((parca.saat * 60 + parca.dakika + dakika) % (24 * 60)) + (24 * 60)) %
            (24 * 60);

    final yeniSaat = (toplamDakika ~/ 60).toString().padLeft(2, '0');
    final yeniDakika = (toplamDakika % 60).toString().padLeft(2, '0');
    return '$yeniSaat:$yeniDakika';
  }
}
