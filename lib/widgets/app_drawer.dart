import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../languages.dart';
import '../qibla_page.dart';
import '../quran_page.dart';
import '../ayet_service.dart';
import '../dua.dart';

class AppDrawer extends StatelessWidget {
  final String seciliSehir;
  final VoidCallback onSifirla;
  final VoidCallback onZikirDegistir;
  final VoidCallback onVakitler;
  final VoidCallback onSehirSec;
  final VoidCallback onDilSec;
  final VoidCallback onBildirimSecenekleri;

  const AppDrawer({
    super.key,
    required this.seciliSehir,
    required this.onSifirla,
    required this.onZikirDegistir,
    required this.onVakitler,
    required this.onSehirSec,
    required this.onDilSec,
    required this.onBildirimSecenekleri,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.65,
      child: Container(
        color: Colors.black,
        child: Column(
          children: [
            Container(
              height: 80,
              width: double.infinity,
              color: Colors.yellow[300],
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 20, top: 20),
              child: Text(
                ceviri('menu'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // -------------------- ZİKİR & VAKİTLER --------------------
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading: const Icon(Icons.touch_app, color: Colors.white),
                    title: const Text(
                      'Zikir & Vakitler',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    initiallyExpanded: true,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.refresh, color: Colors.white),
                        title: Text(
                          ceviri('sifirla'),
                          style: const TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          onSifirla();
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.sync, color: Colors.white),
                        title: Text(
                          ceviri('degistir'),
                          style: const TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          onZikirDegistir();
                        },
                      ),
                      ListTile(
                        leading:
                            const Icon(Icons.access_time, color: Colors.white),
                        title: Text(
                          ceviri('vakitler'),
                          style: const TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          onVakitler();
                        },
                      ),
                    ],
                  ),

                  const Divider(color: Colors.grey),

                  // -------------------- KONUM & YÖN --------------------
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    initiallyExpanded: false,
                    leading: const Icon(Icons.explore, color: Colors.yellow),
                    title: Text(
                      'Konum & Yön',
                      style: TextStyle(
                        color: Colors.yellow[300],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    children: [
                      ListTile(
                        leading: const Icon(Icons.location_city,
                            color: Colors.white),
                        title: Text(
                          ceviri('sehir'),
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          "${ceviri('suan')}: $seciliSehir",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          onSehirSec();
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.navigation,
                            color: Colors.yellow[300]),
                        title: Text(
                          ceviri('kible'),
                          style: TextStyle(
                            color: Colors.yellow[300],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          ceviri('kible_alt'),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QiblaPage(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const Divider(color: Colors.grey),

                  // -------------------- KUR'AN-I KERİM --------------------
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    initiallyExpanded: true,
                    leading: const Icon(Icons.menu_book, color: Colors.amber),
                    title: Text(
                      ceviri('kuran'),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    children: [
                      ListTile(
                        leading: const Icon(Icons.translate,
                            color: Colors.white70),
                        title: const Text(
                          'Türkçe',
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: const Text(
                          'Diyanet Mealli',
                          style: TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QuranPage(
                                pdfAsset: 'assets/turkcequran.pdf',
                                baslik: 'Kur\'an-ı Kerim (Türkçe)',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const Divider(color: Colors.grey),

                  // -------------------- DUA & AYET --------------------
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading:
                        const Icon(Icons.auto_stories, color: Colors.tealAccent),
                    title: const Text(
                      'Dua & Ayet',
                      style: TextStyle(
                        color: Colors.tealAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    children: [
                      ListTile(
                        leading:
                            const Icon(Icons.shuffle, color: Colors.tealAccent),
                        title: const Text(
                          'Ayetler',
                          style: TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AyetlerPage(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading:
                            const Icon(Icons.menu_book, color: Colors.white70),
                        title: const Text(
                          'Dualar',
                          style: TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DualarPage(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const Divider(color: Colors.grey),

                  // Dil Seçimi
                  ListTile(
                    leading: const Icon(Icons.language,
                        color: Colors.cyanAccent),
                    title: Text(
                      ceviri('dil'),
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      ceviri('dil_alt'),
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      onDilSec();
                    },
                  ),

                  // Bildirimler
                  ListTile(
                    leading: const Icon(Icons.notification_important,
                        color: Colors.orangeAccent),
                    title: Text(
                      ceviri('bildirim'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      ceviri('bildirim_alt'),
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      onBildirimSecenekleri();
                    },
                  ),

                  const Divider(color: Colors.grey),

                  // Geliştirici
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading: const Icon(Icons.developer_mode,
                        color: Colors.lightBlueAccent),
                    title: const Text(
                      'Geliştirici',
                      style: TextStyle(
                        color: Colors.lightBlueAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline,
                            color: Colors.lightBlueAccent),
                        title: Text(
                          ceviri('yapimci'),
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: const Text(
                          'Zikirmatik & Ezan Vakitleri v1.0.0',
                          style: TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                        onTap: () async {
                          const contactUrl = 'https://github.com';
                          final uri = Uri.parse(contactUrl);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
