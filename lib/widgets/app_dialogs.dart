import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../cities.dart';
import '../languages.dart';
import '../notification_service.dart';
import '../vakit_satiri.dart';
import '../kerahat_service.dart';

class AppDialogs {
  /// Dil seçim diyaloğu
  static void dilSeciciAc({
    required BuildContext context,
    required VoidCallback onDilDegisti,
  }) {
    String arama = "";
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final filtrelenmis = dunyaDilleriMap.keys
                .where((k) => dunyaDilleriMap[k]!
                    .toLowerCase()
                    .contains(arama.toLowerCase()))
                .toList();
            return AlertDialog(
              backgroundColor: Colors.black.withAlpha(220),
              title: Text(
                ceviri('dil'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      onChanged: (v) => setDialogState(() => arama = v),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: ceviri('ara'),
                        hintStyle:
                            const TextStyle(color: Colors.white54, fontSize: 14),
                        prefixIcon:
                            const Icon(Icons.search, color: Colors.yellow),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.yellow),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Flexible(
                      child: SizedBox(
                        height: 350,
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: filtrelenmis.length,
                          itemBuilder: (context, index) {
                            final kod = filtrelenmis[index];
                            final secili = LanguageManager.current == kod;
                            return ListTile(
                              title: Text(
                                dunyaDilleriMap[kod]!,
                                style: const TextStyle(color: Colors.white),
                              ),
                              trailing: secili
                                  ? const Icon(Icons.check_circle,
                                      color: Colors.yellow)
                                  : null,
                              onTap: () async {
                                await LanguageManager.setLanguage(kod);
                                onDilDegisti();
                                if (context.mounted) {
                                  Navigator.pop(context);
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Şehir seçim diyaloğu (Türkiye + Dünya Şehirleri + GPS Konum Bulma + Özel Şehir Arama)
  static void sehirSeciciAc({
    required BuildContext context,
    required String seciliSehir,
    required Function(String) onSehirSecildi,
  }) {
    String arama = "";
    bool konumAraniyor = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final filtrelenmis = tumSehirler
                .where((s) => s.toUpperCase().contains(arama.toUpperCase()))
                .toList();

            return AlertDialog(
              backgroundColor: Colors.grey[900],
              title: Text(
                ceviri('sehir_sec'),
                style: TextStyle(
                  color: Colors.yellow[300],
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // GPS Butonu
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow[700],
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 40),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: konumAraniyor
                          ? null
                          : () async {
                              setDialogState(() => konumAraniyor = true);
                              try {
                                LocationPermission permission =
                                    await Geolocator.checkPermission();
                                if (permission == LocationPermission.denied) {
                                  permission =
                                      await Geolocator.requestPermission();
                                }
                                if (permission == LocationPermission.whileInUse ||
                                    permission == LocationPermission.always) {
                                  final pos =
                                      await Geolocator.getCurrentPosition(
                                    locationSettings: const LocationSettings(
                                      accuracy: LocationAccuracy.medium,
                                    ),
                                  ).timeout(const Duration(seconds: 5));
                                  // Koordinatı şehir formatında gönder
                                  onSehirSecildi(
                                      "${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)}");
                                  if (dialogContext.mounted) {
                                    Navigator.pop(dialogContext);
                                  }
                                } else {
                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(dialogContext)
                                        .showSnackBar(
                                      SnackBar(
                                          content: Text(ceviri('izin_ver'))),
                                    );
                                  }
                                }
                              } catch (_) {
                                if (dialogContext.mounted) {
                                  ScaffoldMessenger.of(dialogContext)
                                      .showSnackBar(
                                    SnackBar(
                                        content:
                                            Text(ceviri('hata_baglanti'))),
                                  );
                                }
                              } finally {
                                setDialogState(() => konumAraniyor = false);
                              }
                            },
                      icon: konumAraniyor
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : const Icon(Icons.my_location, size: 20),
                      label: Text(
                        konumAraniyor
                            ? ceviri('yukleniyor')
                            : ceviri('gps_ile_bul'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      onChanged: (v) => setDialogState(() => arama = v),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: ceviri('ara'),
                        hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon:
                            Icon(Icons.search, color: Colors.yellow[300]),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.yellow),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Flexible(
                      child: SizedBox(
                        height: 300,
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            // Eğer aranan şehir listede yoksa kullanıcıya özel şehir seçme imkanı ver
                            if (arama.trim().isNotEmpty &&
                                !filtrelenmis.any((s) =>
                                    s.toUpperCase() == arama.trim().toUpperCase()))
                              ListTile(
                                leading: const Icon(Icons.add_location_alt,
                                    color: Colors.yellow),
                                title: Text(
                                  "${ceviri('ozel_sehir')}: ${arama.trim().toUpperCase()}",
                                  style: const TextStyle(
                                    color: Colors.yellow,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onTap: () {
                                  onSehirSecildi(arama.trim().toUpperCase());
                                  Navigator.pop(dialogContext);
                                },
                              ),
                            ...filtrelenmis.map((sehir) {
                              return ListTile(
                                title: Text(sehir,
                                    style:
                                        const TextStyle(color: Colors.white)),
                                trailing: seciliSehir == sehir
                                    ? Icon(Icons.check_circle,
                                        color: Colors.yellow[300])
                                    : null,
                                onTap: () {
                                  onSehirSecildi(sehir);
                                  Navigator.pop(dialogContext);
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Detaylı ezan vakitleri ve kerahat diyaloğu
  static void vakitPenceresiAc({
    required BuildContext context,
    required String seciliSehir,
    required bool yukleniyor,
    required String hataMesaji,
    required Map<String, dynamic> vakitler,
    required KerahatVakitleri kerahat,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          "${ceviri('vakitler')} ($seciliSehir)",
          style: TextStyle(
            color: Colors.yellow[300],
            fontWeight: FontWeight.bold,
          ),
        ),
        content: yukleniyor
            ? const SizedBox(
                height: 100,
                child: Center(
                  child: CircularProgressIndicator(color: Colors.yellow),
                ),
              )
            : hataMesaji.isNotEmpty
                ? Text(hataMesaji, style: const TextStyle(color: Colors.red))
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VakitSatiri(
                        baslik: ceviri('v_imsak'),
                        saat: vakitler['Fajr'] ?? vakitler['imsak'],
                      ),
                      VakitSatiri(
                        baslik: ceviri('v_gunes'),
                        saat: vakitler['Sunrise'] ?? vakitler['gunes'],
                      ),
                      VakitSatiri(
                        baslik: ceviri('v_ogle'),
                        saat: vakitler['Dhuhr'] ?? vakitler['ogle'],
                      ),
                      VakitSatiri(
                        baslik: ceviri('v_ikindi'),
                        saat: vakitler['Asr'] ?? vakitler['ikindi'],
                      ),
                      VakitSatiri(
                        baslik: ceviri('v_aksam'),
                        saat: vakitler['Maghrib'] ?? vakitler['aksam'],
                      ),
                      VakitSatiri(
                        baslik: ceviri('v_yatsi'),
                        saat: vakitler['Isha'] ?? vakitler['yatsi'],
                      ),
                      const Divider(color: Colors.grey),
                      VakitSatiri(
                        baslik: ceviri('kerahat_sabah'),
                        saat:
                            '${vakitler['Sunrise'] ?? '--:--'} → ${kerahat.sabahBitis}',
                      ),
                      VakitSatiri(
                        baslik: ceviri('kerahat_ogle'),
                        saat:
                            '${kerahat.ogleBaslangic} → ${vakitler['Dhuhr'] ?? '--:--'}',
                      ),
                      VakitSatiri(
                        baslik: ceviri('kerahat_aksam'),
                        saat:
                            '${kerahat.aksamBaslangic} → ${vakitler['Maghrib'] ?? '--:--'}',
                      ),
                    ],
                  ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              ceviri('kapat'),
              style: TextStyle(color: Colors.yellow[300]),
            ),
          ),
        ],
      ),
    );
  }

  /// Bildirim seçenekleri alt sayfası (BottomSheet)
  static void bildirimSecenekleriGoster(BuildContext scaffoldContext) {
    showModalBottomSheet(
      context: scaffoldContext,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Wrap(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                ceviri('secenekler'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const Divider(color: Colors.grey),
            ListTile(
              leading: const Icon(Icons.flash_on, color: Colors.orangeAccent),
              title: Text(
                ceviri('simdi_at'),
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                NotificationService.sendInstantNotification();
              },
            ),
            ListTile(
              leading: const Icon(Icons.timer, color: Colors.lightBlueAccent),
              title: Text(
                ceviri('gecikmeli_at'),
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                NotificationService.scheduleTestNotification();
                ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                  SnackBar(
                    content: Text(ceviri('alarm_kuruldu')),
                    duration: const Duration(seconds: 3),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.science, color: Colors.greenAccent),
              title: const Text(
                'Ezan Vakti Testi (1-6 dk)',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                NotificationService.testPrayerNotifications();
                ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                  const SnackBar(
                    content: Text('6 sahte ezan bildirimi kuruldu (1-6 dk)'),
                    duration: Duration(seconds: 3),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
