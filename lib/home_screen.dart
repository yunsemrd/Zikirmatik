import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;

import 'languages.dart';
import 'notification_service.dart';
import 'prayer_service.dart';
import 'sonraki_vakit.dart';
import 'storage_service.dart';
import 'timezone_service.dart';
import 'kerahat_service.dart';
import 'esmaul_husna_page.dart';
import 'hicri_takvim.dart';
import 'ramazan_page.dart';
import 'settings_page.dart';
import 'theme/app_theme.dart';
import 'widgets/app_drawer.dart';
import 'widgets/app_drawer_host.dart';
import 'widgets/app_dialogs.dart';
import 'widgets/common/app_background.dart';
import 'widgets/home/dhikr_ring.dart';
import 'widgets/home/home_header.dart';
import 'widgets/home/kerahat_summary.dart';
import 'widgets/home/next_prayer_hero.dart';
import 'widgets/home/prayer_times_strip.dart';

class MyHomePage extends StatefulWidget {
  final String title;
  const MyHomePage({super.key, required this.title});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  final GlobalKey<AppDrawerHostState> _drawerKey =
      GlobalKey<AppDrawerHostState>();

  static const List<String> _varsayilanZikirler = [
    "subhanallah",
    "elhamdulillah",
    "allahu ekber",
    "la ilahe illallah",
  ];

  int _counter = 0;
  final ValueNotifier<int> _counterNotifier = ValueNotifier<int>(0);
  String _zikiradi = "subhanallah";
  String _seciliSehir = StorageService.varsayilanSehir;

  int _toplamSayac = 0;
  Map<String, int> _zikirSayaclari = {};

  Map<String, dynamic> _vakitler = {};
  bool _yukleniyor = true;
  String _hataMesaji = "";

  KerahatVakitleri _kerahat = KerahatVakitleri.bos();

  String _hicriMetin = '';

  Timer? _geceYenilemeTimer;

  Timer? _sayacKaydetTimer;

  bool _baslangicYuklendi = false;
  bool _bekleyenSayacKaydi = false;
  bool _sifirlamaIsleniyor = false;
  int _baslangicOncesiArtis = 0;
  int _vakitIstekId = 0;
  Future<void> _sayacKayitKuyrugu = Future<void>.value();

  Timer? _sehirUyariTimer;
  late final ValueNotifier<VakitSheetDurumu> _vakitDurumNotifier =
      ValueNotifier<VakitSheetDurumu>(
        VakitSheetDurumu(
          seciliSehir: _seciliSehir,
          yukleniyor: _yukleniyor,
          hataMesaji: _hataMesaji,
          vakitler: _vakitler,
          kerahat: _kerahat,
        ),
      );

  void _vakitDurumuEsitle() {
    _vakitDurumNotifier.value = VakitSheetDurumu(
      seciliSehir: _seciliSehir,
      yukleniyor: _yukleniyor,
      hataMesaji: _hataMesaji,
      vakitler: _vakitler,
      kerahat: _kerahat,
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    LanguageManager.activeLanguage.addListener(_aktifDilDinleyici);
    _gorunumTercihleriniYenile();
    if (StorageService.hazir) {
      _baslangicVerileriniUygula(StorageService.loadAllSync());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _sayacKayitKuyrugu;
      if (!mounted) return;
      if (!_baslangicYuklendi) {
        final data = StorageService.hazir
            ? StorageService.loadAllSync()
            : await StorageService.loadAll();
        if (!mounted) return;
        setState(() => _baslangicVerileriniUygula(data));
      }
      if (!mounted) return;
      if (_seciliSehir == StorageService.varsayilanSehir) {
        _sehirSecimUyarisiGoster();
      }
      await _fetchPrayerTimes();
      if (!mounted) return;
      _geceYenilemePlanla();
    });
  }

  void _baslangicVerileriniUygula(Map<String, dynamic> data) {
    final artis = _baslangicOncesiArtis;
    _baslangicOncesiArtis = 0;
    final kayitliZikir = data['zikir'] as String;
    _zikiradi = _gecerliZikirMi(kayitliZikir)
        ? kayitliZikir
        : _varsayilanZikirler.first;
    _zikirSayaclari = StorageService.zikirSayaclariSync();
    final bazSayac =
        _zikirSayaclari[_zikiradi] ?? (data['counter'] as int);
    final counter = bazSayac + artis;
    _counter = counter;
    _zikirSayaclari[_zikiradi] = counter;
    _counterNotifier.value = counter;
    _toplamSayac = StorageService.toplamZikir() + artis;
    _seciliSehir = data['city'] as String;
    _gorunumTercihleriniYenile();
    _baslangicYuklendi = true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    AppBackground.onbellekle(context);
  }

  @override
  void dispose() {
    LanguageManager.activeLanguage.removeListener(_aktifDilDinleyici);
    _geceYenilemeTimer?.cancel();
    _sehirUyariTimer?.cancel();
    unawaited(_bekleyenSayaclariFlushEt(baslangicOncesiZorla: true));
    _counterNotifier.dispose();
    _vakitDurumNotifier.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _aktifDilDinleyici() {
    if (!mounted) return;
    setState(_gorunumTercihleriniYenile);
  }

  void _gorunumTercihleriniYenile() {
    _hicriMetin = _vakitler.isNotEmpty
        ? bugunHicri(
            referansTarih: sehirDuvarSaati(_vakitler),
            sehir: _seciliSehir,
          ).metin
        : bugunHicri(sehir: _seciliSehir).metin;
  }

  Future<void> _tumSayaclariKaydet() {
    final aktifZikir = _zikiradi;
    final sayaclar = Map<String, int>.from(_zikirSayaclari);
    final toplam = _toplamSayac;
    final islem = _sayacKayitKuyrugu.then((_) async {
      await StorageService.saveZikirDurumu(
        aktifZikir: aktifZikir,
        sayaclar: sayaclar,
        toplamZikir: toplam,
      );
    });
    _sayacKayitKuyrugu = islem.catchError((Object _) {});
    return islem;
  }

  Future<void> _bekleyenSayaclariFlushEt({
    bool baslangicOncesiZorla = false,
  }) {
    _sayacKaydetTimer?.cancel();
    _sayacKaydetTimer = null;
    if (!_baslangicYuklendi) {
      if (!baslangicOncesiZorla || _baslangicOncesiArtis <= 0) {
        return _sayacKayitKuyrugu;
      }
      final artis = _baslangicOncesiArtis;
      _baslangicOncesiArtis = 0;
      _bekleyenSayacKaydi = false;
      final islem = _sayacKayitKuyrugu.then((_) async {
        await StorageService.init();
        final mevcut = StorageService.loadAllSync();
        final kayitliZikir = mevcut['zikir'] as String;
        final hedefZikir = _gecerliZikirMi(kayitliZikir)
            ? kayitliZikir
            : _varsayilanZikirler.first;
        final sayaclar = StorageService.zikirSayaclariSync();
        final bazSayac = sayaclar[hedefZikir] ?? (mevcut['counter'] as int);
        sayaclar[hedefZikir] = bazSayac + artis;
        final toplam = StorageService.toplamZikir() + artis;
        await StorageService.saveZikirDurumu(
          aktifZikir: hedefZikir,
          sayaclar: sayaclar,
          toplamZikir: toplam,
        );
      });
      _sayacKayitKuyrugu = islem.catchError((Object _) {});
      return _sayacKayitKuyrugu;
    }
    if (!_bekleyenSayacKaydi) return _sayacKayitKuyrugu;
    _bekleyenSayacKaydi = false;
    return _tumSayaclariKaydet().catchError((Object _) {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_uygulamaOneGeldi().catchError((Object _) {}));
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_bekleyenSayaclariFlushEt(baslangicOncesiZorla: true));
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      unawaited(_bekleyenSayaclariFlushEt());
    }
  }

  String? _vakitHaritaIso(Map<String, dynamic> vakitler) {
    final iso = vakitler['iso']?.toString().trim() ?? '';
    if (iso.length == 10 && iso[4] == '-' && iso[7] == '-') {
      return iso;
    }
    final tarih = vakitler['tarih']?.toString().trim() ?? '';
    final parca = tarih.split('.');
    if (parca.length == 3 &&
        parca[0].length == 2 &&
        parca[1].length == 2 &&
        parca[2].length == 4) {
      return '${parca[2]}-${parca[1]}-${parca[0]}';
    }
    return null;
  }

  bool _vakitlerYenilenmeliMi() {
    if (_seciliSehir == StorageService.varsayilanSehir) return false;
    if (_vakitler.isEmpty) return true;
    final vakitIso = _vakitHaritaIso(_vakitler);
    if (vakitIso == null) return false;
    final bugunIso = StorageService.gunAnahtari(sehirDuvarSaati(_vakitler));
    return vakitIso != bugunIso;
  }

  Future<void> _uygulamaOneGeldi() async {
    await StorageService.reload();
    await refreshLocalTimezone();
    if (!mounted) return;
    final guncelHicri = _vakitler.isNotEmpty
        ? bugunHicri(
            referansTarih: sehirDuvarSaati(_vakitler),
            sehir: _seciliSehir,
          ).metin
        : bugunHicri(sehir: _seciliSehir).metin;
    if (guncelHicri != _hicriMetin) {
      setState(_gorunumTercihleriniYenile);
    }
    final vakitBayat = _vakitlerYenilenmeliMi();
    final yenileGerekli =
        vakitBayat ||
        await NotificationService.shouldRefreshNotifications(
          vakitler: _vakitler,
        );
    if (!mounted) return;
    if (yenileGerekli) {
      await _fetchPrayerTimes();
      if (!mounted) return;
      _geceYenilemePlanla();
      return;
    }
    _geceYenilemePlanla();
    if (_vakitler.isNotEmpty) {
      unawaited(
        NotificationService.schedulePrayerNotifications(
          Map<String, dynamic>.from(_vakitler),
        ).catchError((_) {}),
      );
    }
  }

  void _geceYenilemePlanla() {
    _geceYenilemeTimer?.cancel();
    final planlananIstekId = _vakitIstekId;
    final planlananSehir = _seciliSehir;
    final simdi = _vakitler.isNotEmpty
        ? sehirDuvarSaati(_vakitler)
        : DateTime.now();
    final yarin = simdi is tz.TZDateTime
        ? tz.TZDateTime(simdi.location, simdi.year, simdi.month, simdi.day + 1)
        : DateTime(simdi.year, simdi.month, simdi.day + 1);
    final hamFark = yarin.difference(simdi);
    final bekleme = hamFark.isNegative
        ? const Duration(seconds: 1)
        : hamFark + const Duration(seconds: 1);
    _geceYenilemeTimer = Timer(bekleme, () async {
      if (!mounted ||
          planlananIstekId != _vakitIstekId ||
          planlananSehir != _seciliSehir) {
        return;
      }
      setState(_gorunumTercihleriniYenile);
      await _fetchPrayerTimes();
      if (!mounted || planlananSehir != _seciliSehir) return;
      _geceYenilemePlanla();
    });
  }

  void _incrementCounter() {
    _hafifTitresim();
    final yeni = _counter + 1;
    _counter = yeni;
    _zikirSayaclari[_zikiradi] = yeni;
    _toplamSayac++;
    if (!_baslangicYuklendi) {
      _baslangicOncesiArtis++;
    }
    _bekleyenSayacKaydi = true;
    _counterNotifier.value = yeni;
    _sayacKaydetTimer?.cancel();
    _sayacKaydetTimer = Timer(
      const Duration(milliseconds: 400),
      _bekleyenSayaclariFlushEt,
    );
  }

  DateTime _sonTitresim = DateTime.fromMillisecondsSinceEpoch(0);

  void _hafifTitresim() {
    final simdi = DateTime.now();
    if (simdi.difference(_sonTitresim).inMilliseconds < 80) return;
    _sonTitresim = simdi;
    if (StorageService.titreximAcik()) {
      HapticFeedback.selectionClick();
    }
  }

  Future<bool> _sifirla() async {
    if (_sifirlamaIsleniyor) return false;
    _sifirlamaIsleniyor = true;
    try {
      final hedefZikir = _zikiradi;
      if (_counter > 0 && StorageService.sifirlamaOnayi()) {
        final onay = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(ceviri('sifirla'), textDirection: metinYonu),
            content: Text(
              ceviri('sifirla_onay_mesaji'),
              textDirection: metinYonu,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(ceviri('kapat'), textDirection: metinYonu),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.black,
                ),
                child: Text(ceviri('sifirla_onayla'), textDirection: metinYonu),
              ),
            ],
          ),
        );
        if (onay != true || !mounted) return false;
      }
      if (StorageService.titreximAcik()) {
        HapticFeedback.mediumImpact();
      }
      _sayacKaydetTimer?.cancel();
      _sayacKaydetTimer = null;
      _zikirSayaclari[hedefZikir] = 0;
      if (_zikiradi == hedefZikir) {
        _counter = 0;
        _counterNotifier.value = 0;
      }
      _bekleyenSayacKaydi = false;
      await _tumSayaclariKaydet();
      return true;
    } finally {
      _sifirlamaIsleniyor = false;
    }
  }

  bool _gecerliZikirMi(String zikir) =>
      _varsayilanZikirler.contains(zikir) ||
      esmaulHusnaListesi.any((e) => e.okunusu == zikir);

  Future<void> _zikirDegistir() async {
    final currentIndex = _varsayilanZikirler.indexOf(_zikiradi);
    final nextIndex = (currentIndex + 1) % _varsayilanZikirler.length;
    await _zikirSec(_varsayilanZikirler[nextIndex]);
  }

  Future<void> _zikirSec(String yeniZikir) async {
    if (!_baslangicYuklendi) {
      final data = StorageService.hazir
          ? StorageService.loadAllSync()
          : await StorageService.loadAll();
      if (!mounted) return;
      if (!_baslangicYuklendi) {
        _baslangicVerileriniUygula(data);
      }
    }
    _sayacKaydetTimer?.cancel();
    _sayacKaydetTimer = null;
    _bekleyenSayacKaydi = false;
    _zikirSayaclari[_zikiradi] = _counter;
    final yeniSayac =
        _zikirSayaclari[yeniZikir] ?? StorageService.zikirSayaciFor(yeniZikir);
    setState(() {
      _zikiradi = yeniZikir;
      _counter = yeniSayac;
      _zikirSayaclari[yeniZikir] = yeniSayac;
      _counterNotifier.value = yeniSayac;
    });
    await StorageService.saveZikirDurumu(
      aktifZikir: yeniZikir,
      sayaclar: Map<String, int>.from(_zikirSayaclari),
      toplamZikir: _toplamSayac,
    );
  }

  Future<void> _ramazanAc() async {
    if (_seciliSehir == StorageService.varsayilanSehir) {
      _sehirSec();
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RamazanPage(
          vakitler: _vakitler,
          sehir: _seciliSehir,
        ),
      ),
    );
    _gorunumYenile();
  }

  Future<void> _dilDegisti() async {
    if (!mounted) return;
    setState(_gorunumTercihleriniYenile);
    if (_vakitler.isNotEmpty) {
      try {
        await NotificationService.schedulePrayerNotifications(
          _vakitler,
          force: true,
        );
      } catch (e) {
        debugPrint('Dil değişiminde bildirimler yenilenemedi: $e');
      }
    }
  }

  void _ayarlarAc() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ayarlarContext) => SettingsPage(
          onDilSec: () => AppDialogs.dilSeciciAc(
            context: ayarlarContext,
            onDilDegisti: _dilDegisti,
          ),
          onBildirim: () => AppDialogs.bildirimSecenekleriGoster(
            ayarlarContext,
            vakitler: _vakitler,
          ),
          onVakitHatirlatmaDegisti: (dakika) async {
            final beklenenSehir = _seciliSehir;
            var hedefVakitler = _vakitler.isNotEmpty
                ? Map<String, dynamic>.from(_vakitler)
                : null;
            if (hedefVakitler == null &&
                beklenenSehir != StorageService.varsayilanSehir) {
              hedefVakitler = await PrayerService.cachedPrayerTimes(
                beklenenSehir,
                anyDate: true,
              );
              if (!mounted || _seciliSehir != beklenenSehir) return;
            }
            if (hedefVakitler != null && hedefVakitler.isNotEmpty) {
              unawaited(
                NotificationService.schedulePrayerNotifications(
                  hedefVakitler,
                  force: true,
                ).catchError((_) {}),
              );
            } else if (dakika == 0) {
              unawaited(
                NotificationService.cancelHatirlatmaNotifications()
                    .catchError((_) {}),
              );
            }
          },
          onGorunumDegisti: _gorunumYenile,
        ),
      ),
    );
  }

  void _gorunumYenile() {
    if (!mounted) return;
    setState(_gorunumTercihleriniYenile);
  }

  Future<void> _fetchPrayerTimes({bool force = false}) async {
    if (!mounted) return;
    final istekId = ++_vakitIstekId;
    final hedefSehir = _seciliSehir;

    if (hedefSehir == StorageService.varsayilanSehir) {
      if (_vakitler.isNotEmpty || _yukleniyor || _hataMesaji.isNotEmpty) {
        setState(() {
          _vakitler = {};
          _kerahat = KerahatVakitleri.bos();
          _yukleniyor = false;
          _hataMesaji = "";
        });
        _vakitDurumuEsitle();
      }
      return;
    }

    if (_vakitler.isEmpty) {
      final onbellek = await PrayerService.cachedPrayerTimes(
        hedefSehir,
        anyDate: true,
      );
      if (!mounted || istekId != _vakitIstekId || hedefSehir != _seciliSehir) {
        return;
      }
      if (onbellek != null) {
        setState(() {
          _vakitler = onbellek;
          _kerahat = KerahatVakitleri.hesapla(onbellek);
          _yukleniyor = false;
          _hataMesaji = "";
          _gorunumTercihleriniYenile();
        });
        _vakitDurumuEsitle();
        _geceYenilemePlanla();
      } else {
        setState(() {
          _yukleniyor = true;
          _hataMesaji = "";
        });
        _vakitDurumuEsitle();
      }
    } else if (_hataMesaji.isNotEmpty) {
      setState(() => _hataMesaji = "");
      _vakitDurumuEsitle();
    }

    try {
      final vakitler =
          await PrayerService.fetchPrayerTimes(hedefSehir, force: force);
      if (!mounted || istekId != _vakitIstekId || hedefSehir != _seciliSehir) {
        return;
      }

      setState(() {
        _vakitler = vakitler;
        _kerahat = KerahatVakitleri.hesapla(vakitler);
        _yukleniyor = false;
        _hataMesaji = "";
        _gorunumTercihleriniYenile();
      });
      _vakitDurumuEsitle();
      _geceYenilemePlanla();

      unawaited(
        NotificationService.schedulePrayerNotifications(
          vakitler,
          force: force,
        ).catchError((_) {}),
      );
      unawaited(
        _cokGunlukOnbellegiHazirla(
          hedefSehir: hedefSehir,
          istekId: istekId,
          vakitler: Map<String, dynamic>.from(vakitler),
          force: force,
        ).catchError((Object _) {}),
      );
    } catch (e) {
      debugPrint('Vakitler alınamadı: $e');
      if (!mounted || istekId != _vakitIstekId || hedefSehir != _seciliSehir) {
        return;
      }
      setState(() {
        _yukleniyor = false;
        if (_vakitler.isEmpty) _hataMesaji = ceviri('hata_vakit');
      });
      _vakitDurumuEsitle();
      if (_vakitler.isNotEmpty) {
        unawaited(
          NotificationService.schedulePrayerNotifications(
            Map<String, dynamic>.from(_vakitler),
            force: force,
            tarihiKaydet: false,
          ).catchError((_) {}),
        );
      }
    }
  }

  Future<void> _cokGunlukOnbellegiHazirla({
    required String hedefSehir,
    required int istekId,
    required Map<String, dynamic> vakitler,
    required bool force,
  }) async {
    try {
      final mevcut = await PrayerService.cachedUpcomingPrayerDays(
        hedefSehir,
        gunSayisi: 2,
      );
      if (!mounted ||
          istekId != _vakitIstekId ||
          hedefSehir != _seciliSehir ||
          mevcut.length >= 2) {
        return;
      }
      final aylik = await PrayerService.fetchMonthlyPrayerTimes(hedefSehir);
      if (!mounted ||
          istekId != _vakitIstekId ||
          hedefSehir != _seciliSehir ||
          aylik.length < 2) {
        return;
      }
      await NotificationService.schedulePrayerNotifications(
        vakitler,
        force: force,
      ).catchError((_) {});
    } catch (e) {
      debugPrint('Çok günlük vakit önbelleği hazırlanamadı: $e');
    }
  }

  Future<void> _sehirDegistir(String yeniSehir) async {
    _geceYenilemeTimer?.cancel();
    _vakitIstekId++;
    unawaited(
      NotificationService.cancelPrayerNotifications().catchError((_) {}),
    );
    setState(() {
      _seciliSehir = yeniSehir;
      _vakitler = {};
      _kerahat = KerahatVakitleri.bos();
      _hataMesaji = "";
      _yukleniyor = true;
    });
    _vakitDurumuEsitle();
    await StorageService.saveCity(yeniSehir);
    if (!mounted || _seciliSehir != yeniSehir) return;
    await _fetchPrayerTimes();
  }

  void _sehirSec() {
    AppDialogs.sehirSeciciAc(
      context: context,
      seciliSehir: _seciliSehir,
      onSehirSecildi: _sehirDegistir,
    );
  }

  void _sehirSecimUyarisiGoster() {
    _sehirUyariTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      final controller = messenger.showSnackBar(
        SnackBar(
          content: Text(
            ceviri('sehir_secin_uyari'),
            textDirection: metinYonu,
          ),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: ceviri('sehir_sec'),
            onPressed: _sehirSec,
          ),
        ),
      );
      _sehirUyariTimer?.cancel();
      _sehirUyariTimer = Timer(const Duration(seconds: 6), () {
        try {
          controller.close();
        } catch (_) {}
      });
    });
  }

  void _vakitPenceresi() {
    if (_seciliSehir == StorageService.varsayilanSehir) {
      _sehirSec();
      return;
    }
    _vakitDurumuEsitle();
    AppDialogs.vakitPenceresiAc(
      context: context,
      seciliSehir: _seciliSehir,
      yukleniyor: _yukleniyor,
      hataMesaji: _hataMesaji,
      vakitler: _vakitler,
      kerahat: _kerahat,
      durumListenable: _vakitDurumNotifier,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppDrawerHost(
        key: _drawerKey,
        drawer: AppDrawer(
          seciliSehir: _seciliSehir,
          hicriTarih: _hicriMetin,
          onSehirSec: _sehirSec,
          onAyarlar: _ayarlarAc,
          onRamazan: _ramazanAc,
          onEsmaSecildi: _zikirSec,
          onKapat: () => _drawerKey.currentState?.closeDrawer(),
        ),
        child: AppBackground(
          showKaaba: true,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, kisit) {
                final metinOlcegi =
                    MediaQuery.textScalerOf(context).scale(16) / 16;
                final kompakt = kisit.maxHeight < 670 || metinOlcegi > 1.15;
                final ustBaslik = RepaintBoundary(
                  child: HomeHeader(
                    sehir: _seciliSehir,
                    referansTarih: _vakitler.isNotEmpty
                        ? sehirDuvarSaati(_vakitler)
                        : null,
                    onMenu: () => _drawerKey.currentState?.openDrawer(),
                    onCityTap: _sehirSec,
                  ),
                );
                final bolumler = <Widget>[
                  ustBaslik,
                  for (final bolum in StorageService.varsayilanBolumSirasi)
                    ..._bolumOgeleri(bolum, kompakt: kompakt),
                  const SizedBox(height: 10),
                ];

                if (kompakt) {
                  return SingleChildScrollView(
                    child: Column(children: bolumler),
                  );
                }

                return Column(children: bolumler);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _zikirHalkasi(double maxBoyut) {
    return RepaintBoundary(
      child: DhikrRing(
        zikir: _zikiradi,
        counterListenable: _counterNotifier,
        maxBoyut: maxBoyut,
        onTap: _incrementCounter,
        onReset: _sifirla,
        onChange: _zikirDegistir,
      ),
    );
  }

  List<Widget> _bolumOgeleri(String bolum, {required bool kompakt}) {
    const bolumBoslugu =
        EdgeInsets.fromLTRB(AppSpacing.lg, 3, AppSpacing.lg, 3);

    switch (bolum) {
      case 'vakit_karti':
        return [
          Padding(
            padding: bolumBoslugu,
            child: RepaintBoundary(
              child: NextPrayerHero(
                vakitler: _vakitler,
                yukleniyor: _yukleniyor,
                hataMesaji: _hataMesaji,
                seciliSehir: _seciliSehir,
                sehirBekleniyor: _seciliSehir == StorageService.varsayilanSehir,
                onRetry: () => _fetchPrayerTimes(force: true),
                onSelectCity: _sehirSec,
                onTap: _vakitPenceresi,
              ),
            ),
          ),
        ];
      case 'vakit_seridi':
        if (_yukleniyor || _hataMesaji.isNotEmpty || _vakitler.isEmpty) {
          return const [];
        }
        return [
          Padding(
            padding: bolumBoslugu,
            child: RepaintBoundary(
              child: PrayerTimesStrip(vakitler: _vakitler),
            ),
          ),
        ];
      case 'kerahat_ozeti':
        if (_kerahat.bosMu) return const [];
        return [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              3,
            ),
            child: RepaintBoundary(
              child: KerahatSummary(kerahat: _kerahat, vakitler: _vakitler),
            ),
          ),
        ];
      case StorageService.zikirHalkasiBolumu:
        if (kompakt) {
          return [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                10,
                AppSpacing.lg,
                6,
              ),
              child: _zikirHalkasi(285),
            ),
          ];
        }
        return [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 2,
              ),
              child: _zikirHalkasi(385),
            ),
          ),
        ];
      default:
        return const [];
    }
  }
}
