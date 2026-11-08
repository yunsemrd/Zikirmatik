import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ---------- SERVİS ----------
class DuaService {
  static List<Map<String, dynamic>>? _dualar;

  static Future<void> init() async {
    if (_dualar != null && _dualar!.isNotEmpty) return;
    try {
      final jsonString = await rootBundle.loadString('assets/dualar.json');
      final list = json.decode(jsonString) as List;
      _dualar = list.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Dualar yüklenirken hata: $e');
    }
  }

  static List<Map<String, dynamic>> get dualar => _dualar ?? [];

  static Map<String, dynamic>? rastgeleDua() {
    if (_dualar == null || _dualar!.isEmpty) return null;
    return _dualar![Random().nextInt(_dualar!.length)];
  }
}

// ---------- SAYFA ----------
class DualarPage extends StatefulWidget {
  const DualarPage({super.key});

  @override
  State<DualarPage> createState() => _DualarPageState();
}

class _DualarPageState extends State<DualarPage> {
  Map<String, dynamic>? _mevcutDua;
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _veriyiHazirla();
  }

  Future<void> _veriyiHazirla() async {
    if (DuaService.dualar.isEmpty) {
      await DuaService.init();
    }
    if (!mounted) return;
    setState(() {
      _mevcutDua = DuaService.rastgeleDua();
      _yukleniyor = false;
    });
  }

  void _yeniDuaGetir() {
    if (!mounted) return;
    setState(() {
      _mevcutDua = DuaService.rastgeleDua();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.teal,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Dualar',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: Text(
                  _mevcutDua?['Dua'] ?? 'Dua bulunamadı veya yüklenemedi.',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: ElevatedButton.icon(
            onPressed: _yeniDuaGetir,
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text('Yeni Dua',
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
