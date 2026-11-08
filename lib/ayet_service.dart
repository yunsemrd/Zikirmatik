import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ---------- SERVİS ----------
class AyetService {
  static List<Map<String, dynamic>>? _ayetler;

  static Future<void> init() async {
    if (_ayetler != null && _ayetler!.isNotEmpty) return;
    try {
      final jsonString = await rootBundle.loadString('assets/Ayetler.json');
      final list = json.decode(jsonString) as List;
      _ayetler = list.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Ayetler yüklenirken hata: $e');
    }
  }

  static List<Map<String, dynamic>> get ayetler => _ayetler ?? [];

  static Map<String, dynamic>? randomAyet() {
    if (_ayetler == null || _ayetler!.isEmpty) return null;
    final random = Random();
    final index = random.nextInt(_ayetler!.length);
    return _ayetler![index];
  }
}

// ---------- SAYFA ----------
class AyetlerPage extends StatefulWidget {
  const AyetlerPage({super.key});

  @override
  State<AyetlerPage> createState() => _AyetlerPageState();
}

class _AyetlerPageState extends State<AyetlerPage> {
  String _ayetMetni = 'Yükleniyor...';
  String _ayetBilgisi = '';
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _ayetleriYukle();
  }

  Future<void> _ayetleriYukle() async {
    if (AyetService.ayetler.isEmpty) {
      await AyetService.init();
    }
    if (!mounted) return;
    setState(() {
      _yukleniyor = false;
      _rastgeleAyetGoster();
    });
  }

  void _rastgeleAyetGoster() {
    final rastgele = AyetService.randomAyet();
    if (rastgele == null) {
      setState(() {
        _ayetMetni = 'Henüz bir ayet eklenmedi veya yüklenemedi.';
        _ayetBilgisi = '';
      });
      return;
    }

    setState(() {
      _ayetMetni = rastgele['metin'] ?? 'Ayet metni bulunamadı.';
      _ayetBilgisi = '${rastgele['sure_adi'] ?? ''}, ${rastgele['ayet'] ?? ''}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.teal,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Ayetler',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _ayetMetni,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_ayetBilgisi.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        _ayetBilgisi,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: ElevatedButton.icon(
            onPressed: _rastgeleAyetGoster,
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text('Yeni Ayet',
                style: TextStyle(color: Colors.white, fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
