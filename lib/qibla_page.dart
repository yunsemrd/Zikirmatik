import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'languages.dart';

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key});

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  bool _izinVerildi = false;
  bool _yukleniyor = true;
  double _qiblaAcisi = 0.0;
  String _durumMesaji = "";

  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _ax = 0.0;
  double _ay = 0.0;
  double _az = 9.8;

  double _smoothHeading = 0.0;

  @override
  void initState() {
    super.initState();
    _durumMesaji = ceviri('yukleniyor');
    _startSensors();
    _konumVeKibleHesapla();
  }

  void _startSensors() {
    _accelSub = accelerometerEventStream().listen((event) {
      _ax = event.x;
      _ay = event.y;
      _az = event.z;
    }, onError: (e) {
      debugPrint("İvmeölçer hatası: $e");
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    super.dispose();
  }

  Future<void> _konumVeKibleHesapla() async {
    try {
      bool servisEtkin = await Geolocator.isLocationServiceEnabled();
      if (!servisEtkin) {
        _hataGoster(ceviri('gps_ac'));
        return;
      }

      LocationPermission izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
        if (izin == LocationPermission.denied) {
          _hataGoster(ceviri('izin_ver'));
          return;
        }
      }
      if (izin == LocationPermission.deniedForever) {
        _hataGoster(ceviri('izin_kalici'));
        return;
      }

      Position? position = await _getSmartPosition();
      if (position == null) {
        _hataGoster(ceviri('hata_baglanti'));
        return;
      }

      const double kabeEnlem = 21.4225;
      const double kabeBoylam = 39.8262;

      final double lat1 = position.latitude * math.pi / 180.0;
      final double lon1 = position.longitude * math.pi / 180.0;
      const double lat2 = kabeEnlem * math.pi / 180.0;
      const double lon2 = kabeBoylam * math.pi / 180.0;

      final double dLon = lon2 - lon1;
      final double y = math.sin(dLon) * math.cos(lat2);
      final double x = math.cos(lat1) * math.sin(lat2) -
          math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
      final double raddans = math.atan2(y, x);
      final double kibleAcisi = raddans * 180.0 / math.pi;

      if (!mounted) return;
      setState(() {
        _qiblaAcisi = (kibleAcisi + 360) % 360;
        _izinVerildi = true;
        _yukleniyor = false;
      });
    } catch (e) {
      debugPrint("Kıble genel hata: $e");
      _hataGoster("${ceviri('hata')}: $e");
    }
  }

  Future<Position?> _getSmartPosition() async {
    Position? pos = await Geolocator.getLastKnownPosition();
    if (pos != null) return pos;

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).timeout(const Duration(seconds: 4));
    } catch (_) {
      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            distanceFilter: 100,
          ),
        ).timeout(const Duration(seconds: 8));
      } catch (e) {
        debugPrint("Konum alınamadı: $e");
        return null;
      }
    }
  }

  void _hataGoster(String mesaj) {
    if (!mounted) return;
    setState(() {
      _durumMesaji = mesaj;
      _yukleniyor = false;
    });
  }

  /// Eğim telafili pusula açısı hesaplama (Tilt Compensation)
  double _calculateTiltCompensatedHeading(MagnetometerEvent mag) {
    final double norm = math.sqrt(_ax * _ax + _ay * _ay + _az * _az);
    if (norm < 0.1) {
      // İvmeölçer verisi yoksa ham pusulayı kullan
      double raw = math.atan2(mag.y, mag.x) * 180 / math.pi;
      return (raw + 360) % 360;
    }

    final double ax = _ax / norm;
    final double ay = _ay / norm;
    final double az = _az / norm;

    // Pitch ve Roll açıları
    final double pitch = math.asin(-ay.clamp(-1.0, 1.0));
    final double cosPitch = math.cos(pitch);
    final double roll = (cosPitch.abs() > 0.001)
        ? math.asin((ax / cosPitch).clamp(-1.0, 1.0))
        : 0.0;

    // Eğim telafisi formülü
    final double cosRoll = math.cos(roll);
    final double sinRoll = math.sin(roll);
    final double sinPitch = math.sin(pitch);

    final double xH = mag.x * cosPitch + mag.z * sinPitch;
    final double yH = mag.x * sinRoll * sinPitch +
        mag.y * cosRoll -
        mag.z * sinRoll * cosPitch;

    double heading = math.atan2(yH, xH) * 180 / math.pi;
    return (heading + 360) % 360;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[950],
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          ceviri('kible'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _yukleniyor
          ? Center(child: CircularProgressIndicator(color: Colors.yellow[300]))
          : !_izinVerildi
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _durumMesaji,
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.yellow[300]),
                          onPressed: () {
                            setState(() {
                              _yukleniyor = true;
                              _durumMesaji = ceviri('yukleniyor');
                            });
                            _konumVeKibleHesapla();
                          },
                          child: Text(
                            ceviri('tekrar_dene'),
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : StreamBuilder<MagnetometerEvent>(
                  stream: magnetometerEventStream().handleError((error) {
                    debugPrint("Manyetometre hatası: $error");
                  }),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          ceviri('pusula_hata'),
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(color: Colors.yellow[300]),
                      );
                    }

                    MagnetometerEvent? event = snapshot.data;
                    if (event == null) {
                      return Center(
                        child: Text(
                          ceviri('sensor_yok'),
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    // Eğim telafili açıyı hesapla
                    final double targetHeading =
                        _calculateTiltCompensatedHeading(event);

                    // Yumuşatma (Low-pass filter) ile titremeyi önle
                    double diff = targetHeading - _smoothHeading;
                    while (diff < -180) {
                      diff += 360;
                    }
                    while (diff > 180) {
                      diff -= 360;
                    }
                    _smoothHeading = (_smoothHeading + diff * 0.2 + 360) % 360;

                    final double kibleYonu =
                        (_qiblaAcisi - _smoothHeading) * (math.pi / 180 * -1);

                    final bool tamUstunde =
                        (_smoothHeading - _qiblaAcisi).abs() < 4 ||
                            (_smoothHeading - _qiblaAcisi).abs() > 356;

                    return SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 30.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              tamUstunde
                                  ? ceviri('kible_tam')
                                  : ceviri('kible_dondur'),
                              style: TextStyle(
                                color: tamUstunde
                                    ? Colors.greenAccent
                                    : Colors.yellow[300],
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 35),
                            Transform.rotate(
                              angle: kibleYonu,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 250,
                                    height: 250,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: tamUstunde
                                              ? Colors.greenAccent
                                              : Colors.grey[700]!,
                                          width: 4),
                                      color: Colors.grey[900],
                                    ),
                                  ),
                                  Icon(
                                    Icons.navigation,
                                    size: 150,
                                    color: tamUstunde
                                        ? Colors.greenAccent
                                        : Colors.yellow[300],
                                  ),
                                  const Positioned(
                                    top: 40,
                                    child: Icon(Icons.mosque,
                                        size: 28, color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 30),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.grey[900],
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey[800]!),
                              ),
                              child: Text(
                                "${ceviri('kible')}: ${_qiblaAcisi.toStringAsFixed(1)}°   |   ${ceviri('pusula')}: ${_smoothHeading.toStringAsFixed(1)}°",
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 14),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 25),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[900]?.withAlpha(180),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: Colors.yellow.withAlpha(80)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_outline,
                                      color: Colors.yellow, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      ceviri('kalibrasyon_ipucu'),
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
