import 'package:flutter/material.dart';
import 'languages.dart';
import 'notification_service.dart';
import 'prayer_service.dart';
import 'storage_service.dart';
import 'kerahat_service.dart';
import 'dua.dart';
import 'ayet_service.dart';
import 'widgets/app_drawer.dart';
import 'widgets/prayer_header.dart';
import 'widgets/kerahat_card.dart';
import 'widgets/app_dialogs.dart';

class MyHomePage extends StatefulWidget {
  final String title;
  const MyHomePage({super.key, required this.title});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<String> _zikirListesi = [
    "subhanallah",
    "elhamdulillah",
    "allahu ekber",
    "la ilahe illallah",
    "astaghfirullah",
  ];

  int _counter = 0;
  String _zikiradi = "subhanallah";
  String _seciliSehir = "DÜZCE";

  Map<String, dynamic> _vakitler = {};
  bool _yukleniyor = true;
  String _hataMesaji = "";

  KerahatVakitleri _kerahat = KerahatVakitleri.bos();
  Map<String, dynamic>? _gununDuasi;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AyetService.init();
    DuaService.init();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final data = await StorageService.loadAll();
      if (!mounted) return;
      setState(() {
        _counter = data['counter'] as int;
        _zikiradi = data['zikir'] as String;
        _seciliSehir = data['city'] as String;
      });
      await _fetchPrayerTimes();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Uygulama arka plandan öne geldiğinde gün değiştiyse vakitleri yenile
      NotificationService.shouldRefreshNotifications().then((shouldRefresh) {
        if (shouldRefresh && mounted) {
          _fetchPrayerTimes();
        }
      });
    }
  }

  Future<void> _incrementCounter() async {
    setState(() => _counter++);
    await StorageService.saveCounter(_counter);
  }

  Future<void> _sifirla() async {
    setState(() => _counter = 0);
    await StorageService.saveCounter(0);
  }

  Future<void> _zikirDegistir() async {
    final currentIndex = _zikirListesi.indexOf(_zikiradi);
    final nextIndex = (currentIndex + 1) % _zikirListesi.length;
    final yeniZikir = _zikirListesi[nextIndex];

    setState(() => _zikiradi = yeniZikir);
    await StorageService.saveZikir(yeniZikir);
  }

  Future<void> _fetchPrayerTimes() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = "";
    });

    try {
      final vakitler = await PrayerService.fetchPrayerTimes(_seciliSehir);
      if (!mounted) return;

      final kerahat = KerahatVakitleri.hesapla(vakitler);
      final dua = DuaService.rastgeleDua();

      setState(() {
        _vakitler = vakitler;
        _kerahat = kerahat;
        _gununDuasi = dua;
        _yukleniyor = false;
      });

      await NotificationService.schedulePrayerNotifications(_vakitler);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hataMesaji = "${ceviri('hata')}: $e";
        _yukleniyor = false;
      });
    }
  }

  Future<void> _sehirDegistir(String yeniSehir) async {
    setState(() => _seciliSehir = yeniSehir);
    await StorageService.saveCity(yeniSehir);
    await _fetchPrayerTimes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.black,
      drawer: AppDrawer(
        seciliSehir: _seciliSehir,
        onSifirla: _sifirla,
        onZikirDegistir: _zikirDegistir,
        onVakitler: () => AppDialogs.vakitPenceresiAc(
          context: context,
          seciliSehir: _seciliSehir,
          yukleniyor: _yukleniyor,
          hataMesaji: _hataMesaji,
          vakitler: _vakitler,
          kerahat: _kerahat,
        ),
        onSehirSec: () => AppDialogs.sehirSeciciAc(
          context: context,
          seciliSehir: _seciliSehir,
          onSehirSecildi: _sehirDegistir,
        ),
        onDilSec: () => AppDialogs.dilSeciciAc(
          context: context,
          onDilDegisti: () async {
            setState(() {});
            await NotificationService.schedulePrayerNotifications(_vakitler);
          },
        ),
        onBildirimSecenekleri: () =>
            AppDialogs.bildirimSecenekleriGoster(context),
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/kabe.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            // Ezan Vakitleri Kutusu
            PrayerHeader(
              yukleniyor: _yukleniyor,
              hataMesaji: _hataMesaji,
              vakitler: _vakitler,
              seciliSehir: _seciliSehir,
            ),

            // Kerahat Vakitleri Kutusu
            KerahatCard(kerahat: _kerahat),

            // Günün Duası Kartı
            if (_gununDuasi != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(180),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: const Color(0x80FFD600), width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '🤲 ${ceviri('gunun_duasi')}',
                        style: const TextStyle(
                          color: Colors.tealAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _gununDuasi!['Dua'] ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Sayacın olduğu merkez alan
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$_zikiradi:',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(blurRadius: 15, color: Colors.black),
                        ],
                      ),
                    ),
                    Text(
                      '$_counter',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 90,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(blurRadius: 15, color: Colors.black),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(left: 45.0, right: 15.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FloatingActionButton(
              heroTag: 'menu_btn',
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              backgroundColor: Colors.yellow[300],
              child: const Icon(Icons.menu),
            ),
            FloatingActionButton(
              heroTag: 'counter_btn',
              onPressed: _incrementCounter,
              backgroundColor: Colors.yellow[300],
              tooltip: 'arttir',
              child: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}
