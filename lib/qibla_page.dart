import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:geomag/geomag.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'cities.dart';
import 'languages.dart';
import 'location_service.dart';
import 'prayer_service.dart';
import 'storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common/app_background.dart';
import 'widgets/common/app_card.dart';
import 'widgets/common/kavram_bilgi_sheet.dart';

const double _kabeEnlem = 21.4225;
const double _kabeBoylam = 39.8262;
const int _accelOlayMinAralikMs = 16;
const int _magOlayMinAralikMs = 16;
const int _metinGuncellemeMinAralikMs = 80;
const double _gurultuEsigiDerece = 0.15;
const double _durmaEsigiDerece = 0.05;
const double _yumusatmaHizi = 14.0;

@visibleForTesting
({double? yon, bool yEkseniModu}) pusulaYonuVeModHesapla({
  required double ax,
  required double ay,
  required double az,
  required double mx,
  required double my,
  required double mz,
  bool yEkseniModu = false,
}) {
  if (!ax.isFinite ||
      !ay.isFinite ||
      !az.isFinite ||
      !mx.isFinite ||
      !my.isFinite ||
      !mz.isFinite) {
    return (yon: null, yEkseniModu: yEkseniModu);
  }
  final double norm = math.sqrt(ax * ax + ay * ay + az * az);
  if (!norm.isFinite) return (yon: null, yEkseniModu: yEkseniModu);
  if (norm < 0.1) {
    final double magHoriz = math.sqrt(mx * mx + my * my);
    if (!magHoriz.isFinite || magHoriz < 0.1) {
      return (yon: null, yEkseniModu: yEkseniModu);
    }
    final double raw = math.atan2(-mx, my) * 180 / math.pi;
    if (!raw.isFinite) return (yon: null, yEkseniModu: yEkseniModu);
    return (yon: (raw + 360) % 360, yEkseniModu: yEkseniModu);
  }

  final double ux = ax / norm;
  final double uy = ay / norm;
  final double uz = az / norm;

  final double dot = mx * ux + my * uy + mz * uz;
  final double hx = mx - dot * ux;
  final double hy = my - dot * uy;
  final double hz = mz - dot * uz;
  final double hNorm = math.sqrt(hx * hx + hy * hy + hz * hz);
  if (!hNorm.isFinite || hNorm < 0.1) {
    return (yon: null, yEkseniModu: yEkseniModu);
  }

  final double nx = hx / hNorm;
  final double ny = hy / hNorm;
  final double nz = hz / hNorm;

  final double ex = ny * uz - nz * uy;
  final double ey = nz * ux - nx * uz;
  final double ez = nx * uy - ny * ux;

  final double yhx = -uy * ux;
  final double yhy = 1 - uy * uy;
  final double yhz = -uy * uz;
  final double yHorizNorm = math.sqrt(yhx * yhx + yhy * yhy + yhz * yhz);

  final double zhx = uz * ux;
  final double zhy = uz * uy;
  final double zhz = uz * uz - 1;
  final double zHorizNorm = math.sqrt(zhx * zhx + zhy * zhy + zhz * zhz);

  final bool yeniYModu = yEkseniModu
      ? (yHorizNorm.isFinite && yHorizNorm > 0.20)
      : (yHorizNorm.isFinite && yHorizNorm >= 0.30);

  final double kuzeyBilesen;
  final double doguBilesen;
  if (yeniYModu) {
    kuzeyBilesen = yhx * nx + yhy * ny + yhz * nz;
    doguBilesen = yhx * ex + yhy * ey + yhz * ez;
  } else if (zHorizNorm.isFinite && zHorizNorm >= 0.1) {
    kuzeyBilesen = zhx * nx + zhy * ny + zhz * nz;
    doguBilesen = zhx * ex + zhy * ey + zhz * ez;
  } else {
    return (yon: null, yEkseniModu: yeniYModu);
  }

  final double heading = math.atan2(doguBilesen, kuzeyBilesen) * 180 / math.pi;
  if (!heading.isFinite) return (yon: null, yEkseniModu: yeniYModu);
  return (yon: (heading + 360) % 360, yEkseniModu: yeniYModu);
}

@visibleForTesting
double? pusulaYonuHesapla({
  required double ax,
  required double ay,
  required double az,
  required double mx,
  required double my,
  required double mz,
  bool yEkseniModu = false,
}) {
  return pusulaYonuVeModHesapla(
    ax: ax,
    ay: ay,
    az: az,
    mx: mx,
    my: my,
    mz: mz,
    yEkseniModu: yEkseniModu,
  ).yon;
}

double kisaAciFarki(double hedef, double mevcut) {
  if (!hedef.isFinite || !mevcut.isFinite) return 0.0;
  double fark = (hedef - mevcut) % 360.0;
  if (fark <= -180.0) fark += 360.0;
  if (fark > 180.0) fark -= 360.0;
  return fark;
}

double kibleAcisiHesapla(double enlem, double boylam) {
  final double lat1 = enlem * math.pi / 180.0;
  final double lon1 = boylam * math.pi / 180.0;
  const double lat2 = _kabeEnlem * math.pi / 180.0;
  const double lon2 = _kabeBoylam * math.pi / 180.0;

  final double dLon = lon2 - lon1;
  final double y = math.sin(dLon) * math.cos(lat2);
  final double x = math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
  final double derece = math.atan2(y, x) * 180.0 / math.pi;
  return (derece + 360.0) % 360.0;
}

double kabeMesafesiKmHesapla(double enlem, double boylam) {
  const double dunyaYaricapiKm = 6371.0;
  double rad(double derece) => derece * math.pi / 180.0;

  final double dLat = rad(_kabeEnlem - enlem);
  final double dLon = rad(_kabeBoylam - boylam);
  final double lat1 = rad(enlem);
  const double lat2 = _kabeEnlem * math.pi / 180.0;

  final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1) *
          math.cos(lat2) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  final double c =
      2 * math.atan2(math.sqrt(a), math.sqrt(math.max(0.0, 1.0 - a)));
  return dunyaYaricapiKm * c;
}

String _sehirAnahtarNormalize(String metin) {
  return metin
      .replaceAll('İ', 'I')
      .replaceAll('ı', 'I')
      .replaceAll('Ş', 'S')
      .replaceAll('ş', 'S')
      .replaceAll('Ğ', 'G')
      .replaceAll('ğ', 'G')
      .replaceAll('Ü', 'U')
      .replaceAll('ü', 'U')
      .replaceAll('Ö', 'O')
      .replaceAll('ö', 'O')
      .replaceAll('Ç', 'C')
      .replaceAll('ç', 'C')
      .replaceAll('Â', 'A')
      .replaceAll('â', 'A')
      .replaceAll('Î', 'I')
      .replaceAll('î', 'I')
      .replaceAll('Û', 'U')
      .replaceAll('û', 'U')
      .toUpperCase()
      .trim();
}

const Map<String, ({double lat, double lon})> _sehirKoordinatlari = {
  'ADANA': (lat: 37.0000, lon: 35.3213),
  'ADIYAMAN': (lat: 37.7648, lon: 38.2786),
  'AFYONKARAHISAR': (lat: 38.7507, lon: 30.5567),
  'AFYON': (lat: 38.7507, lon: 30.5567),
  'AGRI': (lat: 39.7191, lon: 43.0503),
  'AKSARAY': (lat: 38.3687, lon: 34.0370),
  'AMASYA': (lat: 40.6499, lon: 35.8353),
  'ANKARA': (lat: 39.9334, lon: 32.8597),
  'ANTALYA': (lat: 36.8969, lon: 30.7133),
  'ARDAHAN': (lat: 41.1105, lon: 42.7022),
  'ARTVIN': (lat: 41.1828, lon: 41.8183),
  'AYDIN': (lat: 37.8560, lon: 27.8416),
  'BALIKESIR': (lat: 39.6484, lon: 27.8826),
  'BARTIN': (lat: 41.6344, lon: 32.3375),
  'BATMAN': (lat: 37.8812, lon: 41.1351),
  'BAYBURT': (lat: 40.2552, lon: 40.2249),
  'BILECIK': (lat: 40.1451, lon: 29.9799),
  'BINGOL': (lat: 38.8855, lon: 40.4966),
  'BITLIS': (lat: 38.4006, lon: 42.1095),
  'BOLU': (lat: 40.7350, lon: 31.6061),
  'BURDUR': (lat: 37.7203, lon: 30.2908),
  'BURSA': (lat: 40.1885, lon: 29.0610),
  'CANAKKALE': (lat: 40.1553, lon: 26.4142),
  'CANKIRI': (lat: 40.6013, lon: 33.6134),
  'CORUM': (lat: 40.5506, lon: 34.9556),
  'DENIZLI': (lat: 37.7765, lon: 29.0864),
  'DIYARBAKIR': (lat: 37.9144, lon: 40.2306),
  'DUZCE': (lat: 40.8438, lon: 31.1565),
  'EDIRNE': (lat: 41.6818, lon: 26.5623),
  'ELAZIG': (lat: 38.6810, lon: 39.2264),
  'ERZINCAN': (lat: 39.7500, lon: 39.5000),
  'ERZURUM': (lat: 39.9000, lon: 41.2700),
  'ESKISEHIR': (lat: 39.7767, lon: 30.5206),
  'GAZIANTEP': (lat: 37.0662, lon: 37.3833),
  'GIRESUN': (lat: 40.9128, lon: 38.3895),
  'GUMUSHANE': (lat: 40.4603, lon: 39.4814),
  'HAKKARI': (lat: 37.5744, lon: 43.7408),
  'HATAY': (lat: 36.2021, lon: 36.1604),
  'IGDIR': (lat: 39.9167, lon: 44.0333),
  'ISPARTA': (lat: 37.7648, lon: 30.5566),
  'ISTANBUL': (lat: 41.0082, lon: 28.9784),
  'IZMIR': (lat: 38.4237, lon: 27.1428),
  'KAHRAMANMARAS': (lat: 37.5858, lon: 36.9371),
  'KARABUK': (lat: 41.2061, lon: 32.6204),
  'KARAMAN': (lat: 37.1759, lon: 33.2287),
  'KARS': (lat: 40.6013, lon: 43.0975),
  'KASTAMONU': (lat: 41.3887, lon: 33.7827),
  'KAYSERI': (lat: 38.7312, lon: 35.4787),
  'KIRIKKALE': (lat: 39.8468, lon: 33.5153),
  'KIRKLARELI': (lat: 41.7333, lon: 27.2167),
  'KIRSEHIR': (lat: 39.1425, lon: 34.1709),
  'KILIS': (lat: 36.7184, lon: 37.1212),
  'KOCAELI': (lat: 40.7654, lon: 29.9408),
  'KONYA': (lat: 37.8667, lon: 32.4833),
  'KUTAHYA': (lat: 39.4167, lon: 29.9833),
  'MALATYA': (lat: 38.3552, lon: 38.3095),
  'MANISA': (lat: 38.6191, lon: 27.4289),
  'MARDIN': (lat: 37.3212, lon: 40.7245),
  'MERSIN': (lat: 36.8121, lon: 34.6415),
  'MUGLA': (lat: 37.2153, lon: 28.3636),
  'MUS': (lat: 38.7432, lon: 41.5064),
  'NEVSEHIR': (lat: 38.6244, lon: 34.7239),
  'NIGDE': (lat: 37.9667, lon: 34.6833),
  'ORDU': (lat: 40.9839, lon: 37.8764),
  'OSMANIYE': (lat: 37.0742, lon: 36.2478),
  'RIZE': (lat: 41.0201, lon: 40.5234),
  'SAKARYA': (lat: 40.7569, lon: 30.3783),
  'SAMSUN': (lat: 41.2867, lon: 36.3300),
  'SIIRT': (lat: 37.9333, lon: 41.9500),
  'SINOP': (lat: 42.0231, lon: 35.1531),
  'SIVAS': (lat: 39.7477, lon: 37.0179),
  'SANLIURFA': (lat: 37.1591, lon: 38.7969),
  'SIRNAK': (lat: 37.5164, lon: 42.4611),
  'TEKIRDAG': (lat: 40.9833, lon: 27.5167),
  'TOKAT': (lat: 40.3167, lon: 36.5500),
  'TRABZON': (lat: 41.0015, lon: 39.7178),
  'TUNCELI': (lat: 39.1079, lon: 39.5401),
  'USAK': (lat: 38.6823, lon: 29.4082),
  'VAN': (lat: 38.4891, lon: 43.4089),
  'YALOVA': (lat: 40.6500, lon: 29.2667),
  'YOZGAT': (lat: 39.8181, lon: 34.8147),
  'ZONGULDAK': (lat: 41.4564, lon: 31.7987),

  'BERLIN': (lat: 52.5200, lon: 13.4050),
  'KOLN': (lat: 50.9375, lon: 6.9603),
  'COLOGNE': (lat: 50.9375, lon: 6.9603),
  'FRANKFURT': (lat: 50.1109, lon: 8.6821),
  'MUNIH': (lat: 48.1351, lon: 11.5820),
  'MUNICH': (lat: 48.1351, lon: 11.5820),
  'TIRAN': (lat: 41.3275, lon: 19.8187),
  'TIRANA': (lat: 41.3275, lon: 19.8187),
  'VIYANA': (lat: 48.2082, lon: 16.3738),
  'VIENNA': (lat: 48.2082, lon: 16.3738),
  'BRUKSEL': (lat: 50.8503, lon: 4.3517),
  'BRUSSELS': (lat: 50.8503, lon: 4.3517),
  'SARAYBOSNA': (lat: 43.8563, lon: 18.4131),
  'SARAJEVO': (lat: 43.8563, lon: 18.4131),
  'HELSINKI': (lat: 60.1699, lon: 24.9384),
  'PARIS': (lat: 48.8566, lon: 2.3522),
  'AMSTERDAM': (lat: 52.3676, lon: 4.9041),
  'LONDRA': (lat: 51.5074, lon: -0.1278),
  'LONDON': (lat: 51.5074, lon: -0.1278),
  'MADRID': (lat: 40.4168, lon: -3.7038),
  'STOCKHOLM': (lat: 59.3293, lon: 18.0686),
  'ROMA': (lat: 41.9028, lon: 12.4964),
  'ROME': (lat: 41.9028, lon: 12.4964),
  'USKUP': (lat: 41.9973, lon: 21.4280),
  'SKOPJE': (lat: 41.9973, lon: 21.4280),
  'OSLO': (lat: 59.9139, lon: 10.7522),
  'VARSOVA': (lat: 52.2297, lon: 21.0122),
  'WARSAW': (lat: 52.2297, lon: 21.0122),
  'MOSKOVA': (lat: 55.7558, lon: 37.6173),
  'MOSCOW': (lat: 55.7558, lon: 37.6173),
  'DUBAI': (lat: 25.2048, lon: 55.2708),
  'KUDUS': (lat: 31.7683, lon: 35.2137),
  'JERUSALEM': (lat: 31.7683, lon: 35.2137),
  'BAGDAT': (lat: 33.3152, lon: 44.3661),
  'BAGHDAD': (lat: 33.3152, lon: 44.3661),
  'DOHA': (lat: 25.2854, lon: 51.5310),
  'KUVEYT': (lat: 29.3759, lon: 47.9774),
  'KUWAIT': (lat: 29.3759, lon: 47.9774),
  'MEKKE': (lat: 21.4225, lon: 39.8262),
  'MECCA': (lat: 21.4225, lon: 39.8262),
  'MEDINE': (lat: 24.5247, lon: 39.5692),
  'MEDINA': (lat: 24.5247, lon: 39.5692),
  'RIYAD': (lat: 24.7136, lon: 46.6753),
  'RIYADH': (lat: 24.7136, lon: 46.6753),
  'SAM': (lat: 33.5138, lon: 36.2765),
  'DAMASCUS': (lat: 33.5138, lon: 36.2765),
  'KABIL': (lat: 34.5553, lon: 69.2075),
  'KABUL': (lat: 34.5553, lon: 69.2075),
  'BAKU': (lat: 40.4093, lon: 49.8671),
  'PEKIN': (lat: 39.9042, lon: 116.4074),
  'BEIJING': (lat: 39.9042, lon: 116.4074),
  'CAKARTA': (lat: -6.2088, lon: 106.8456),
  'JAKARTA': (lat: -6.2088, lon: 106.8456),
  'TOKYO': (lat: 35.6762, lon: 139.6503),
  'ALMATI': (lat: 43.2220, lon: 76.8512),
  'ALMATY': (lat: 43.2220, lon: 76.8512),
  'BISKEK': (lat: 42.8746, lon: 74.5698),
  'BISHKEK': (lat: 42.8746, lon: 74.5698),
  'KUALA LUMPUR': (lat: 3.1390, lon: 101.6869),
  'TASKENT': (lat: 41.2995, lon: 69.2401),
  'TASHKENT': (lat: 41.2995, lon: 69.2401),
  'ISLAMABAD': (lat: 33.6844, lon: 73.0479),
  'SINGAPUR': (lat: 1.3521, lon: 103.8198),
  'SINGAPORE': (lat: 1.3521, lon: 103.8198),
  'ASKABAT': (lat: 37.9601, lon: 58.3261),
  'ASHGABAT': (lat: 37.9601, lon: 58.3261),
  'KAHIRE': (lat: 30.0444, lon: 31.2357),
  'CAIRO': (lat: 30.0444, lon: 31.2357),
  'NEW YORK': (lat: 40.7128, lon: -74.0060),
  'LOS ANGELES': (lat: 34.0522, lon: -118.2437),
  'CHICAGO': (lat: 41.8781, lon: -87.6298),
  'TORONTO': (lat: 43.6532, lon: -79.3832),
};

({double lat, double lon})? sehirKoordinatiBul(String sehir) {
  final String temiz = _sehirAnahtarNormalize(sehir);
  if (temiz.isEmpty) return null;

  final direct = _sehirKoordinatlari[temiz];
  if (direct != null) return direct;

  final int ac = temiz.indexOf('(');
  final int kapa = temiz.lastIndexOf(')');
  if (ac != -1 && kapa > ac + 1) {
    final String parantezDisi = temiz.substring(0, ac).trim();
    if (parantezDisi.isNotEmpty && _sehirKoordinatlari.containsKey(parantezDisi)) {
      return _sehirKoordinatlari[parantezDisi];
    }
    final String parantezIci = temiz.substring(ac + 1, kapa).trim();
    if (parantezIci.isNotEmpty && _sehirKoordinatlari.containsKey(parantezIci)) {
      return _sehirKoordinatlari[parantezIci];
    }
  }

  if (sehir.contains(',')) {
    final List<String> parcalar = sehir.split(',');
    if (parcalar.length == 2) {
      final double? lat = double.tryParse(parcalar[0].trim());
      final double? lon = double.tryParse(parcalar[1].trim());
      if (lat != null &&
          lon != null &&
          lat.isFinite &&
          lon.isFinite &&
          lat >= -90 &&
          lat <= 90 &&
          lon >= -180 &&
          lon <= 180) {
        return (lat: lat, lon: lon);
      }
    }
  }

  return null;
}

class QiblaPage extends StatefulWidget {
  final Future<({double lat, double lon, bool sehirYedegi})> Function()?
      konumSaglayici;
  final bool sensorleriBaslat;

  const QiblaPage({
    super.key,
    this.konumSaglayici,
    this.sensorleriBaslat = true,
  });

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  bool _izinVerildi = false;
  bool _yukleniyor = true;
  double _qiblaAcisi = 0.0;
  double _kabeMesafeKm = 0.0;
  String _durumMesaji = "";
  bool _sehirYedegiKullanildi = false;
  String _aktifSehirAdi = '';

  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<MagnetometerEvent>? _magSub;
  Timer? _sensorZamanAsimi;
  double _ax = 0.0;
  double _ay = 0.0;
  double _az = 9.8;
  bool _ivmeIlkVeri = false;

  double _smoothHeading = 0.0;
  double _hedefYon = 0.0;
  double _gorunenYon = 0.0;
  bool _ilkYonAlindi = false;

  double _declination = 0.0;
  bool _sapmaHatasi = false;
  bool _yEkseniModu = false;

  final ValueNotifier<double> _gercekYon = ValueNotifier<double>(0.0);

  final ValueNotifier<String> _pusulaAciMetni = ValueNotifier<String>('0.0°');

  final ValueNotifier<bool> _tamUstunde = ValueNotifier<bool>(false);

  final Stopwatch _sensorSaat = Stopwatch()..start();
  late final Ticker _yonTicker;
  Duration _sonTickZamani = Duration.zero;

  bool _sensorHatasi = false;
  bool _sensorVerisiGeldi = false;
  int _sonAccelIslenmeMs = 0;
  int _sonMagIslenmeMs = 0;
  int _sonMetinGuncellemeMs = 0;
  String _sonMetin = '0.0°';

  @override
  void initState() {
    super.initState();
    unawaited(
      SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.portraitUp,
      ]).catchError((Object _) {}),
    );
    WidgetsBinding.instance.addObserver(this);
    _yonTicker = createTicker(_onYonTick);
    _durumMesaji = ceviri('yukleniyor');
    _konumVeKibleHesapla();
  }

  void _startSensors() {
    if (!widget.sensorleriBaslat) return;

    _accelSub ??= accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(
      _accelOlay,
      onError: (e) {
        debugPrint("İvmeölçer hatası: $e");
      },
    );

    _magSub ??= magnetometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(
      _magOlay,
      onError: (e) {
        debugPrint("Manyetometre hatası: $e");
        _sensorZamanAsimi?.cancel();
        _sensorZamanAsimi = null;
        if (mounted) setState(() => _sensorHatasi = true);
      },
      onDone: () {
        _sensorZamanAsimi?.cancel();
        _sensorZamanAsimi = null;
        if (mounted && !_sensorVerisiGeldi) {
          setState(() => _sensorHatasi = true);
        }
      },
    );

    if (!_sensorVerisiGeldi && _sensorZamanAsimi == null) {
      _sensorZamanAsimi = Timer(const Duration(seconds: 4), () {
        if (mounted && !_sensorVerisiGeldi) {
          setState(() => _sensorHatasi = true);
        }
      });
    }
  }

  void _stopSensors() {
    _sensorZamanAsimi?.cancel();
    _sensorZamanAsimi = null;
    _accelSub?.cancel();
    _accelSub = null;
    _magSub?.cancel();
    _magSub = null;
    _ivmeIlkVeri = false;
    _yEkseniModu = false;
    if (_yonTicker.isActive) {
      _yonTicker.stop();
    }
    _sonTickZamani = Duration.zero;
    _sonAccelIslenmeMs = 0;
    _sonMagIslenmeMs = 0;
  }

  @override
  void dispose() {
    unawaited(
      SystemChrome.setPreferredOrientations(const []).catchError((Object _) {}),
    );
    WidgetsBinding.instance.removeObserver(this);
    _stopSensors();
    _yonTicker.dispose();
    _sensorSaat.stop();
    _gercekYon.dispose();
    _pusulaAciMetni.dispose();
    _tamUstunde.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_izinVerildi) _startSensors();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _stopSensors();
    }
  }

  void _accelOlay(AccelerometerEvent event) {
    if (!event.x.isFinite || !event.y.isFinite || !event.z.isFinite) return;
    final int simdiMs = _sensorSaat.elapsedMilliseconds;
    if (_sonAccelIslenmeMs != 0 &&
        simdiMs - _sonAccelIslenmeMs < _accelOlayMinAralikMs) {
      return;
    }
    _sonAccelIslenmeMs = simdiMs;
    if (!_ivmeIlkVeri) {
      _ivmeIlkVeri = true;
      _ax = event.x;
      _ay = event.y;
      _az = event.z;
      return;
    }
    const double alpha = 0.2;
    _ax = _ax + alpha * (event.x - _ax);
    _ay = _ay + alpha * (event.y - _ay);
    _az = _az + alpha * (event.z - _az);
  }

  void _magOlay(MagnetometerEvent event) {
    if (!_izinVerildi) return;
    if (!event.x.isFinite || !event.y.isFinite || !event.z.isFinite) return;

    final int simdiMs = _sensorSaat.elapsedMilliseconds;
    if (_sonMagIslenmeMs != 0 && simdiMs - _sonMagIslenmeMs < _magOlayMinAralikMs) {
      return;
    }
    _sonMagIslenmeMs = simdiMs;

    if (!_sensorVerisiGeldi || _sensorHatasi) {
      _sensorVerisiGeldi = true;
      _sensorHatasi = false;
      _sensorZamanAsimi?.cancel();
      _sensorZamanAsimi = null;
      if (mounted) setState(() {});
    }

    final double? hamManyetik = _calculateHeading(event);
    if (hamManyetik == null || !hamManyetik.isFinite) return;
    final double sapma = _declination.isFinite ? _declination : 0.0;
    if (!_ilkYonAlindi || !_smoothHeading.isFinite) {
      _smoothHeading = hamManyetik;
      final double ilkGercek = (_smoothHeading + sapma + 360.0) % 360.0;
      _ilkYonAlindi = true;
      _hedefYon = ilkGercek;
      _gorunenYon = ilkGercek;
      _gercekYon.value = ilkGercek;
      _pusulaMetniniGuncelle(ilkGercek, zorla: true);
      _tamUstundeDurumunuGuncelle(ilkGercek);
      return;
    }

    final double hamFark = kisaAciFarki(hamManyetik, _smoothHeading);
    _smoothHeading = (_smoothHeading + hamFark * 0.25 + 360.0) % 360.0;
    final double adayGercek = (_smoothHeading + sapma + 360.0) % 360.0;
    if (!adayGercek.isFinite) return;

    if (kisaAciFarki(adayGercek, _hedefYon).abs() < _gurultuEsigiDerece) {
      return;
    }

    _hedefYon = adayGercek;
    if (!_yonTicker.isActive) {
      _sonTickZamani = Duration.zero;
      _yonTicker.start();
    }
  }

  void _onYonTick(Duration elapsed) {
    if (!mounted || !_izinVerildi) {
      _yonTicker.stop();
      _sonTickZamani = Duration.zero;
      return;
    }

    final double dt = _sonTickZamani == Duration.zero
        ? 0.016
        : ((elapsed - _sonTickZamani).inMicroseconds / 1000000.0)
            .clamp(0.001, 0.05);
    _sonTickZamani = elapsed;

    final double fark = kisaAciFarki(_hedefYon, _gorunenYon);
    if (fark.abs() < _durmaEsigiDerece) {
      _gorunenYon = _hedefYon;
      _gercekYon.value = _gorunenYon;
      _pusulaMetniniGuncelle(_gorunenYon, zorla: true);
      _tamUstundeDurumunuGuncelle(_gorunenYon);
      _yonTicker.stop();
      _sonTickZamani = Duration.zero;
      return;
    }

    final double alpha = 1.0 - math.exp(-_yumusatmaHizi * dt);
    _gorunenYon = (_gorunenYon + fark * alpha + 360.0) % 360.0;
    _gercekYon.value = _gorunenYon;
    _pusulaMetniniGuncelle(_gorunenYon);
    _tamUstundeDurumunuGuncelle(_gorunenYon);
  }

  void _pusulaMetniniGuncelle(double yon, {bool zorla = false}) {
    final int simdiMs = _sensorSaat.elapsedMilliseconds;
    if (!zorla &&
        _sonMetinGuncellemeMs != 0 &&
        simdiMs - _sonMetinGuncellemeMs < _metinGuncellemeMinAralikMs) {
      return;
    }
    final String yeniMetin = '${yon.toStringAsFixed(1)}°';
    if (yeniMetin != _sonMetin) {
      _sonMetin = yeniMetin;
      _sonMetinGuncellemeMs = simdiMs;
      _pusulaAciMetni.value = yeniMetin;
    }
  }

  void _tamUstundeDurumunuGuncelle(double yon) {
    final bool yeniTamUstunde = kisaAciFarki(yon, _qiblaAcisi).abs() < 4.0;
    if (yeniTamUstunde != _tamUstunde.value) {
      final bool gecisDogruya = !_tamUstunde.value && yeniTamUstunde;
      _tamUstunde.value = yeniTamUstunde;
      if (gecisDogruya && StorageService.titreximAcik()) {
        HapticFeedback.selectionClick();
      }
    }
  }

  String _kayitliSehirAdi() {
    final String? kayitli = (StorageService.loadAllSync()['city'] as String?)?.trim();
    if (kayitli == null ||
        kayitli.isEmpty ||
        kayitli == StorageService.varsayilanSehir) {
      return '';
    }
    return kayitli;
  }

  void _uygulaKonum({
    required double lat,
    required double lon,
    required bool sehirYedegi,
    String? sehirAdi,
  }) {
    if (!lat.isFinite || !lon.isFinite) return;
    final double kibleAcisi = kibleAcisiHesapla(lat, lon);
    final double mesafeKm = kabeMesafesiKmHesapla(lat, lon);
    if (!kibleAcisi.isFinite || !mesafeKm.isFinite) return;

    double declination = 0.0;
    var sapmaHatasi = false;
    try {
      final geoMag = GeoMag();
      final sonuc = geoMag.calculate(lat, lon);
      if (sonuc.dec.isFinite) {
        declination = sonuc.dec;
      } else {
        sapmaHatasi = true;
        debugPrint('Manyetik sapma sonlu değil, 0.0 kullanılıyor.');
      }
    } catch (e, st) {
      sapmaHatasi = true;
      debugPrint('Manyetik sapma hesaplanamadı: $e\n$st');
    }

    if (!mounted) return;
    setState(() {
      _qiblaAcisi = kibleAcisi;
      _kabeMesafeKm = mesafeKm;
      _declination = declination;
      _sapmaHatasi = sapmaHatasi;
      _izinVerildi = true;
      _yukleniyor = false;
      _sensorHatasi = false;
      _sehirYedegiKullanildi = sehirYedegi;
      _aktifSehirAdi = sehirAdi ?? '';
      if (!widget.sensorleriBaslat) {
        _sensorVerisiGeldi = true;
      }
    });
    _ilkYonAlindi = false;
    _sonMetinGuncellemeMs = 0;
    final yasamDurumu = WidgetsBinding.instance.lifecycleState;
    if (yasamDurumu == null || yasamDurumu == AppLifecycleState.resumed) {
      _startSensors();
    }
  }

  int _konumIstekId = 0;

  void _kullaniciyaHataBildir(
    String mesaj, {
    required bool snackBarGoster,
  }) {
    _hataGoster(mesaj);
    if (!snackBarGoster || !mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mesaj, textDirection: metinYonu),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  ({double lat, double lon})? _vakitHaritasindanKoordinat(
    Map<String, dynamic>? veri,
  ) {
    if (veri == null) return null;
    final dynamic hamLat = veri['_lat'];
    final dynamic hamLon = veri['_lon'];
    if (hamLat is num && hamLon is num) {
      final double lat = hamLat.toDouble();
      final double lon = hamLon.toDouble();
      if (lat.isFinite &&
          lon.isFinite &&
          lat >= -90 &&
          lat <= 90 &&
          lon >= -180 &&
          lon <= 180) {
        return (lat: lat, lon: lon);
      }
    }
    return null;
  }

  Future<void> _sehirYedegindenYukle({int? mevcutIstekId}) async {
    final bool manuelSecim = mevcutIstekId == null;
    final istekId = mevcutIstekId ?? ++_konumIstekId;
    final String sehirAdi = _kayitliSehirAdi();
    if (sehirAdi.isEmpty) {
      if (manuelSecim) {
        _kullaniciyaHataBildir(
          ceviri('sehir_secin_uyari'),
          snackBarGoster: true,
        );
      } else {
        _hataGoster(ceviri('izin_ver'));
      }
      return;
    }
    if (mounted && !_yukleniyor) {
      setState(() => _yukleniyor = true);
    }
    ({double lat, double lon})? bulunan = sehirKoordinatiBul(sehirAdi);
    if (bulunan == null) {
      final Map<String, dynamic>? onbellek =
          await PrayerService.cachedPrayerTimes(sehirAdi, anyDate: true);
      if (!mounted || istekId != _konumIstekId) return;
      bulunan = _vakitHaritasindanKoordinat(onbellek);
    }
    if (bulunan == null && manuelSecim) {
      try {
        final Map<String, dynamic> canli =
            await PrayerService.fetchPrayerTimes(sehirAdi);
        if (!mounted || istekId != _konumIstekId) return;
        bulunan = _vakitHaritasindanKoordinat(canli);
      } catch (_) {}
    }
    if (!mounted || istekId != _konumIstekId) return;
    if (bulunan == null) {
      if (manuelSecim) {
        _kullaniciyaHataBildir(_konumHataMesaji(), snackBarGoster: true);
      } else {
        _hataGoster(ceviri('izin_ver'));
      }
      return;
    }
    _uygulaKonum(
      lat: bulunan.lat,
      lon: bulunan.lon,
      sehirYedegi: true,
      sehirAdi: sehirAdi,
    );
  }

  Future<void> _konumVeKibleHesapla() async {
    final istekId = ++_konumIstekId;
    if (widget.konumSaglayici != null) {
      try {
        final konum = await widget.konumSaglayici!();
        if (!mounted || istekId != _konumIstekId) return;
        _uygulaKonum(
          lat: konum.lat,
          lon: konum.lon,
          sehirYedegi: konum.sehirYedegi,
          sehirAdi: konum.sehirYedegi ? _kayitliSehirAdi() : null,
        );
      } catch (e) {
        if (!mounted || istekId != _konumIstekId) return;
        debugPrint("Kıble sağlayıcı hatası: $e");
        _hataGoster(_konumHataMesaji());
      }
      return;
    }

    try {
      final bool servisEtkin = await KonumServisi.servisEtkinMi();
      if (!mounted || istekId != _konumIstekId) return;
      if (!servisEtkin) {
        await _sehirYedegindenYukle(mevcutIstekId: istekId);
        return;
      }

      KonumIzni izin = await KonumServisi.izinDurumu();
      if (!mounted || istekId != _konumIstekId) return;
      if (izin == KonumIzni.reddedildi) {
        izin = await KonumServisi.izinIste();
        if (!mounted || istekId != _konumIstekId) return;
        if (izin == KonumIzni.reddedildi) {
          await _sehirYedegindenYukle(mevcutIstekId: istekId);
          return;
        }
      }
      if (izin == KonumIzni.kaliciRed) {
        await _sehirYedegindenYukle(mevcutIstekId: istekId);
        return;
      }

      final KonumBilgisi? bilgi = await _getSmartPosition();
      if (!mounted || istekId != _konumIstekId) return;
      if (bilgi == null) {
        await _sehirYedegindenYukle(mevcutIstekId: istekId);
        return;
      }

      _uygulaKonum(
        lat: bilgi.lat,
        lon: bilgi.lon,
        sehirYedegi: false,
      );
    } on TimeoutException {
      if (!mounted || istekId != _konumIstekId) return;
      await _sehirYedegindenYukle(mevcutIstekId: istekId);
    } on KonumServisiKapali {
      if (!mounted || istekId != _konumIstekId) return;
      await _sehirYedegindenYukle(mevcutIstekId: istekId);
    } on KonumIzniYok {
      if (!mounted || istekId != _konumIstekId) return;
      await _sehirYedegindenYukle(mevcutIstekId: istekId);
    } catch (e) {
      if (!mounted || istekId != _konumIstekId) return;
      debugPrint("Kıble genel hata: $e");
      _hataGoster(_konumHataMesaji());
    }
  }

  Future<KonumBilgisi?> _getSmartPosition() async {
    final KonumBilgisi? sonKonum = await KonumServisi.sonBilinenKonum();
    final fark = sonKonum == null
        ? null
        : DateTime.now().difference(sonKonum.zaman);
    final bool sonKonumTaze =
        fark != null && !fark.isNegative && fark.inMinutes <= 10;
    if (sonKonumTaze) return sonKonum;

    try {
      final KonumBilgisi? anlik = await KonumServisi.guncelKonum();
      if (anlik != null) return anlik;
    } catch (e) {
      debugPrint("Konum alınamadı: $e");
    }
    return sonKonum;
  }

  void _hataGoster(String mesaj) {
    if (!mounted) return;
    setState(() {
      _durumMesaji = mesaj;
      _yukleniyor = false;
    });
  }

  double? _calculateHeading(MagnetometerEvent mag) {
    final sonuc = pusulaYonuVeModHesapla(
      ax: _ax,
      ay: _ay,
      az: _az,
      mx: mag.x,
      my: mag.y,
      mz: mag.z,
      yEkseniModu: _yEkseniModu,
    );
    _yEkseniModu = sonuc.yEkseniModu;
    return sonuc.yon;
  }

  void _tekrarDene() {
    _stopSensors();
    setState(() {
      _izinVerildi = false;
      _yukleniyor = true;
      _durumMesaji = ceviri('yukleniyor');
      _sensorHatasi = false;
      _sensorVerisiGeldi = false;
      _sehirYedegiKullanildi = false;
      _aktifSehirAdi = '';
      _sapmaHatasi = false;
    });
    _yEkseniModu = false;
    _ilkYonAlindi = false;
    _sonMetinGuncellemeMs = 0;
    _sonMetin = '0.0°';
    _gercekYon.value = 0.0;
    _pusulaAciMetni.value = '0.0°';
    _tamUstunde.value = false;
    _konumVeKibleHesapla();
  }

  String _konumHataMesaji() {
    return switch (LanguageManager.current) {
      'tr' => 'Konum alınamadı. Tekrar deneyin veya seçili şehri kullanın.',
      'ar' => 'تعذر تحديد الموقع. حاول مرة أخرى أو استخدم المدينة المختارة.',
      'de' =>
        'Standort konnte nicht ermittelt werden. Versuchen Sie es erneut oder nutzen Sie die gewählte Stadt.',
      'fr' =>
        'Impossible d’obtenir la position. Réessayez ou utilisez la ville choisie.',
      'ru' =>
        'Не удалось определить местоположение. Повторите попытку или используйте выбранный город.',
      'az' =>
        'Məkan müəyyən edilə bilmədi. Yenidən cəhd edin və ya seçilmiş şəhəri istifadə edin.',
      'uz' =>
        'Joylashuv aniqlanmadi. Qayta urinib ko‘ring yoki tanlangan shahardan foydalaning.',
      'kk' =>
        'Орын анықталмады. Қайта көріңіз немесе таңдалған қаланы пайдаланыңыз.',
      'fa' =>
        'موقعیت دریافت نشد. دوباره تلاش کنید یا از شهر انتخاب‌شده استفاده کنید.',
      'ur' =>
        'مقام معلوم نہیں ہو سکا۔ دوبارہ کوشش کریں یا منتخب شہر استعمال کریں۔',
      'id' =>
        'Lokasi tidak dapat ditemukan. Coba lagi atau gunakan kota terpilih.',
      'ms' =>
        'Lokasi tidak dapat diperoleh. Cuba lagi atau gunakan bandar yang dipilih.',
      'es' =>
        'No se pudo obtener la ubicación. Inténtalo de nuevo o usa la ciudad seleccionada.',
      'it' =>
        'Impossibile rilevare la posizione. Riprova o usa la città selezionata.',
      'nl' =>
        'Locatie kon niet worden bepaald. Probeer opnieuw of gebruik de geselecteerde stad.',
      'bs' =>
        'Nije moguće odrediti lokaciju. Pokušajte ponovo ili koristite odabrani grad.',
      'sq' =>
        'Vendndodhja nuk u gjet. Provo sërish ose përdor qytetin e zgjedhur.',
      'en' || _ =>
        'Could not determine location. Try again or use the selected city.',
    };
  }

  String _sehirYedekButonMetni() {
    return switch (LanguageManager.current) {
      'tr' => 'Seçili Şehre Göre Göster',
      'ar' => 'عرض حسب المدينة المختارة',
      'de' => 'Nach ausgewählter Stadt anzeigen',
      'fr' => 'Afficher selon la ville choisie',
      'ru' => 'Показать по выбранному городу',
      'az' => 'Seçilmiş şəhərə görə göstər',
      'uz' => 'Tanlangan shahar bo‘yicha ko‘rsatish',
      'kk' => 'Таңдалған қала бойынша көрсету',
      'fa' => 'نمایش بر اساس شهر انتخاب‌شده',
      'ur' => 'منتخب شہر کے مطابق دکھائیں',
      'id' => 'Tampilkan Menurut Kota Terpilih',
      'ms' => 'Tunjukkan Mengikut Bandar Dipilih',
      'es' => 'Mostrar según la ciudad seleccionada',
      'it' => 'Mostra per città selezionata',
      'nl' => 'Tonen op geselecteerde stad',
      'bs' => 'Prikaži prema odabranom gradu',
      'sq' => 'Shfaq sipas qytetit të zgjedhur',
      'en' || _ => 'Show by Selected City',
    };
  }

  String _sehirKaynakRozetiMetni() {
    final gosterilenSehir = sehirAdiGoster(_aktifSehirAdi);
    return switch (LanguageManager.current) {
      'tr' => 'Şehir merkezine göre: $gosterilenSehir',
      'ar' => 'حسب مركز المدينة: $gosterilenSehir',
      'de' => 'Basierend auf Stadtzentrum: $gosterilenSehir',
      'fr' => 'Selon le centre-ville : $gosterilenSehir',
      'ru' => 'По центру города: $gosterilenSehir',
      'az' => 'Şəhər mərkəzinə görə: $gosterilenSehir',
      'uz' => 'Shahar markazi bo‘yicha: $gosterilenSehir',
      'kk' => 'Қала орталығы бойынша: $gosterilenSehir',
      'fa' => 'بر اساس مرکز شهر: $gosterilenSehir',
      'ur' => 'شہر کے مرکز کے مطابق: $gosterilenSehir',
      'id' => 'Berdasarkan pusat kota: $gosterilenSehir',
      'ms' => 'Berdasarkan pusat bandar: $gosterilenSehir',
      'es' => 'Según el centro de la ciudad: $gosterilenSehir',
      'it' => 'In base al centro città: $gosterilenSehir',
      'nl' => 'Op basis van stadscentrum: $gosterilenSehir',
      'bs' => 'Prema centru grada: $gosterilenSehir',
      'sq' => 'Sipas qendrës së qytetit: $gosterilenSehir',
      'en' || _ => 'Based on city center: $gosterilenSehir',
    };
  }

  String _kabeMesafeBasligi() {
    return switch (LanguageManager.current) {
      'tr' => "Kâbe'ye Mesafe",
      'ar' => 'المسافة إلى الكعبة',
      'de' => 'Entfernung zur Kaaba',
      'fr' => 'Distance jusqu’à la Kaaba',
      'ru' => 'Расстояние до Каабы',
      'az' => 'Kəbəyə məsafə',
      'uz' => 'Ka’bagacha masofa',
      'kk' => 'Қағбаға дейінгі қашықтық',
      'fa' => 'فاصله تا کعبه',
      'ur' => 'کعبہ سے فاصلہ',
      'id' => 'Jarak ke Ka’bah',
      'ms' => 'Jarak ke Kaabah',
      'es' => 'Distancia a la Kaaba',
      'it' => 'Distanza dalla Kaaba',
      'nl' => 'Afstand tot de Kaaba',
      'bs' => 'Udaljenost do Kabe',
      'sq' => 'Distanca deri te Qabja',
      'en' || _ => 'Distance to Kaaba',
    };
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, _, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              ceviri('kible'),
              textDirection: metinYonu,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                key: const Key('kible_bilgi_buton'),
                tooltip: ceviri('bilgi'),
                onPressed: () => KavramBilgi.goster(context, 'kible'),
                icon: const Icon(Icons.help_outline_rounded),
              ),
            ],
          ),
          body: AppBackground(
            child: SafeArea(
              top: false,
              child: _yukleniyor
                  ? _yukleniyorGorunumu()
                  : !_izinVerildi
                      ? _hataGorunumu()
                      : _pusulaGorunumu(),
            ),
          ),
        );
      },
    );
  }

  Widget _yukleniyorGorunumu() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(strokeWidth: 2.2),
          const SizedBox(height: AppSpacing.md),
          Text(
            ceviri('yukleniyor'),
            textDirection: metinYonu,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _hataGorunumu() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceElevated,
                  ),
                  child: const Icon(
                    Icons.location_off_outlined,
                    color: AppColors.error,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                _durumMesaji,
                textDirection: metinYonu,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.textPrimary, height: 1.55),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: _tekrarDene,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  ceviri('tekrar_dene'),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                key: const Key('kible_sehir_yedek_buton'),
                onPressed: _sehirYedegindenYukle,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(Icons.location_city_rounded, size: 18),
                label: Text(
                  _sehirYedekButonMetni(),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pusulaGorunumu() {
    if (_sensorHatasi) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceElevated,
                  ),
                  child: const Icon(
                    Icons.sensors_off_rounded,
                    size: 26,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  ceviri('pusula_hata'),
                  textDirection: metinYonu,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.55,
                      ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (!_sensorVerisiGeldi) {
      return const Center(
        child: CircularProgressIndicator(strokeWidth: 2.2),
      );
    }

    final genislik = MediaQuery.sizeOf(context).width;
    final pusulaBoyu = math.max(160.0, math.min(genislik - 72, 312.0));
    final vurgu = AppColors.gold;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        children: [
          if (_sehirYedegiKullanildi) ...[
            Padding(
              key: const Key('kible_sehir_kaynak_rozeti'),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_city_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _sehirKaynakRozetiMetni(),
                      textDirection: metinYonu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    key: const Key('kible_gps_tekrar_dene_buton'),
                    onPressed: _tekrarDene,
                    tooltip: ceviri('gps_ile_bul'),
                    icon: const Icon(
                      Icons.my_location_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          _DurumIpucu(vurgu: vurgu, tamUstunde: _tamUstunde),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: pusulaBoyu,
            height: pusulaBoyu,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.surface,
                            border: Border.fromBorderSide(
                              BorderSide(color: AppColors.border),
                            ),
                          ),
                        ),
                        CustomPaint(
                          painter: _SabitPusulaKadrani(vurgu: vurgu),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: RepaintBoundary(
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _tamUstunde,
                      builder: (context, tam, _) => CustomPaint(
                        painter: _HizaHalkasi(
                          vurgu: vurgu,
                          tamUstunde: tam,
                        ),
                      ),
                    ),
                  ),
                ),
                ValueListenableBuilder<double>(
                  valueListenable: _gercekYon,
                  builder: (context, heading, child) {
                    final hamAci = (_qiblaAcisi - heading) * (math.pi / 180.0);
                    final aci = hamAci.isFinite ? hamAci : 0.0;
                    return Transform.rotate(angle: aci, child: child);
                  },
                  child: RepaintBoundary(
                    child: SizedBox(
                      width: pusulaBoyu,
                      height: pusulaBoyu,
                      child: Center(
                        child: Icon(
                          Icons.navigation_rounded,
                          size: pusulaBoyu * 0.48,
                          color: vurgu,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceElevated,
                    border: Border.all(color: AppColors.borderStrong),
                  ),
                  child: Icon(
                    Icons.mosque_rounded,
                    size: 16,
                    color: vurgu,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: _AciKarti(
                  baslik: ceviri('kible'),
                  sabitDeger: '${_qiblaAcisi.toStringAsFixed(1)}°',
                  ikon: Icons.explore_outlined,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _AciKarti(
                  baslik: ceviri('pusula'),
                  canliMetin: _pusulaAciMetni,
                  ikon: Icons.rotate_right_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.straighten_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _kabeMesafeBasligi(),
                    textDirection: metinYonu,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${_kabeMesafeKm.round()} km',
                  key: const Key('kible_kabe_mesafe_deger'),
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    _sapmaHatasi
                        ? Icons.warning_amber_rounded
                        : Icons.info_outline_rounded,
                    color: _sapmaHatasi
                        ? AppColors.gold
                        : AppColors.textMuted,
                    size: 15,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    ceviri('kalibrasyon_ipucu'),
                    textDirection: metinYonu,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AciKarti extends StatelessWidget {
  final String baslik;
  final String? sabitDeger;
  final ValueListenable<String>? canliMetin;
  final IconData ikon;

  const _AciKarti({
    required this.baslik,
    required this.ikon,
    this.sabitDeger,
    this.canliMetin,
  });

  @override
  Widget build(BuildContext context) {
    final degerStili = Theme.of(context).textTheme.headlineMedium?.copyWith(
      fontSize: 21,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final degerYuksekligi = MediaQuery.textScalerOf(context).scale(28.0);

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  baslik,
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            width: double.infinity,
            height: degerYuksekligi,
            child: canliMetin != null
                ? RepaintBoundary(
                    child: ValueListenableBuilder<String>(
                      valueListenable: canliMetin!,
                      builder: (context, metin, _) => FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          metin,
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          style: degerStili,
                        ),
                      ),
                    ),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      sabitDeger ?? '',
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                      style: degerStili,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DurumIpucu extends StatelessWidget {
  final Color vurgu;
  final ValueListenable<bool> tamUstunde;

  const _DurumIpucu({required this.vurgu, required this.tamUstunde});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: tamUstunde,
      builder: (context, tam, _) {
        return AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 280),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: tam ? vurgu.withAlpha(18) : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: tam ? vurgu.withAlpha(80) : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                tam ? Icons.check_circle_rounded : Icons.explore_outlined,
                size: 15,
                color: tam ? vurgu : AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  tam ? ceviri('kible_tam') : ceviri('kible_dondur'),
                  textDirection: metinYonu,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tam ? vurgu : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SabitPusulaKadrani extends CustomPainter {
  final Color vurgu;

  static Size? _onbellekBoyut;
  static Path? _onbellekMajorPath;
  static Path? _onbellekMinorPath;
  static Color? _onbellekVurgu;
  static Paint? _onbellekMajorPaint;
  static Paint? _onbellekMinorPaint;

  const _SabitPusulaKadrani({required this.vurgu});

  @override
  void paint(Canvas canvas, Size size) {
    if (_onbellekBoyut != size ||
        _onbellekMajorPath == null ||
        _onbellekMinorPath == null) {
      final center = Offset(size.width / 2, size.height / 2);
      final radius = size.width / 2 - 10;

      final majorPath = Path();
      final minorPath = Path();

      for (var i = 0; i < 72; i++) {
        final a = (i / 72) * math.pi * 2 - math.pi / 2;
        final major = i % 6 == 0;
        final inner = radius - (major ? 9 : 5);
        final dx = math.cos(a);
        final dy = math.sin(a);
        final p1x = center.dx + dx * inner;
        final p1y = center.dy + dy * inner;
        final p2x = center.dx + dx * (radius - 1);
        final p2y = center.dy + dy * (radius - 1);
        if (major) {
          majorPath
            ..moveTo(p1x, p1y)
            ..lineTo(p2x, p2y);
        } else {
          minorPath
            ..moveTo(p1x, p1y)
            ..lineTo(p2x, p2y);
        }
      }

      _onbellekBoyut = size;
      _onbellekMajorPath = majorPath;
      _onbellekMinorPath = minorPath;
    }

    if (_onbellekVurgu != vurgu ||
        _onbellekMajorPaint == null ||
        _onbellekMinorPaint == null) {
      _onbellekVurgu = vurgu;
      _onbellekMinorPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.9
        ..color = AppColors.textMuted.withAlpha(36);
      _onbellekMajorPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.6
        ..color = vurgu.withAlpha(105);
    }

    canvas.drawPath(_onbellekMinorPath!, _onbellekMinorPaint!);
    canvas.drawPath(_onbellekMajorPath!, _onbellekMajorPaint!);
  }

  @override
  bool shouldRepaint(covariant _SabitPusulaKadrani oldDelegate) {
    return oldDelegate.vurgu != vurgu;
  }
}

class _HizaHalkasi extends CustomPainter {
  final Color vurgu;
  final bool tamUstunde;

  const _HizaHalkasi({required this.vurgu, required this.tamUstunde});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    final cercevePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tamUstunde ? 1.8 : 1.0
      ..color = tamUstunde ? vurgu.withAlpha(110) : AppColors.borderStrong;
    canvas.drawCircle(center, radius - 18, cercevePaint);
  }

  @override
  bool shouldRepaint(covariant _HizaHalkasi oldDelegate) {
    return oldDelegate.vurgu != vurgu || oldDelegate.tamUstunde != tamUstunde;
  }
}
