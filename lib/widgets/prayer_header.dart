import 'package:flutter/material.dart';
import '../languages.dart';
import '../vakit_kutusu.dart';

class PrayerHeader extends StatelessWidget {
  final bool yukleniyor;
  final String hataMesaji;
  final Map<String, dynamic> vakitler;
  final String seciliSehir;

  const PrayerHeader({
    super.key,
    required this.yukleniyor,
    required this.hataMesaji,
    required this.vakitler,
    required this.seciliSehir,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(153),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          if (yukleniyor)
            const Center(
              child: CircularProgressIndicator(color: Colors.yellow),
            )
          else if (hataMesaji.isNotEmpty)
            Center(
              child: Text(
                hataMesaji,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            )
          else
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    VakitKutusu(
                      baslik: ceviri('v_imsak'),
                      saat: vakitler['Fajr'] ?? vakitler['imsak'],
                    ),
                    VakitKutusu(
                      baslik: ceviri('v_gunes'),
                      saat: vakitler['Sunrise'] ?? vakitler['gunes'],
                    ),
                    VakitKutusu(
                      baslik: (DateTime.now().weekday == DateTime.friday)
                          ? ceviri('v_cuma')
                          : ceviri('v_ogle'),
                      saat: vakitler['Dhuhr'] ?? vakitler['ogle'],
                    ),
                    VakitKutusu(
                      baslik: ceviri('v_ikindi'),
                      saat: vakitler['Asr'] ?? vakitler['ikindi'],
                    ),
                    VakitKutusu(
                      baslik: ceviri('v_aksam'),
                      saat: vakitler['Maghrib'] ?? vakitler['aksam'],
                    ),
                    VakitKutusu(
                      baslik: ceviri('v_yatsi'),
                      saat: vakitler['Isha'] ?? vakitler['yatsi'],
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  "${ceviri('secili_sehir')}: $seciliSehir",
                  style: TextStyle(
                    color: Colors.yellow[300],
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    shadows: const [
                      Shadow(blurRadius: 6, color: Colors.black),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
