import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfx/pdfx.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'languages.dart';
import 'quran_sureler.dart' as quran_sureler;
import 'storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common/app_background.dart';

enum QuranSurum { turkce, ingilizce, arapca }

class QuranPage extends StatefulWidget {
  final String pdfAsset;
  final String baslik;
  final QuranSurum surum;

  const QuranPage({
    super.key,
    required this.pdfAsset,
    required this.baslik,
    this.surum = QuranSurum.turkce,
  });

  factory QuranPage.dilIcin(String dilKodu) {
    switch (dilKodu) {
      case 'tr':
        return QuranPage(
          pdfAsset: 'assets/turkcequran.pdf',
          baslik: ceviri('kuran_baslik'),
          surum: QuranSurum.turkce,
        );
      case 'ar':
        return QuranPage(
          pdfAsset: 'assets/Kuran_Arapca.pdf',
          baslik: ceviri('kuran'),
          surum: QuranSurum.arapca,
        );
      default:
        return QuranPage(
          pdfAsset: 'assets/Kuran_Ingilizce_Duzeltilmis_Final.pdf',
          baslik: ceviri('ingilizce_kuran_baslik'),
          surum: QuranSurum.ingilizce,
        );
    }
  }

  static const int baslangicSayfasi = 1;

  static Future<bool> Function() debugPdfDestekKontrolu = hasPdfSupport;

  static const Map<int, int> cuzBaslangicSayfalari = {
    1: 1,
    2: 21,
    3: 42,
    4: 62,
    5: 82,
    6: 102,
    7: 121,
    8: 143,
    9: 164,
    10: 185,
    11: 204,
    12: 224,
    13: 246,
    14: 266,
    15: 288,
    16: 309,
    17: 334,
    18: 354,
    19: 375,
    20: 400,
    21: 420,
    22: 441,
    23: 462,
    24: 489,
    25: 509,
    26: 533,
    27: 555,
    28: 581,
    29: 603,
    30: 632,
  };

  static const Map<String, int> sureListesi = {
    'Fatiha': 1,
    'Bakara': 1,
    'Âl-i İmran': 49,
    'Nisa': 77,
    'Maide': 106,
    'En\'am': 128,
    'A\'raf': 152,
    'Enfal': 180,
    'Tevbe': 190,
    'Yunus': 210,
    'Hud': 223,
    'Yusuf': 239,
    'Ra\'d': 253,
    'İbrahim': 260,
    'Hicr': 266,
    'Nahl': 273,
    'İsra': 288,
    'Kehf': 300,
    'Meryem': 313,
    'Taha': 322,
    'Enbiya': 334,
    'Hac': 344,
    'Mü\'minun': 354,
    'Nur': 363,
    'Furkan': 373,
    'Şuara': 381,
    'Neml': 395,
    'Kasas': 404,
    'Ankebut': 415,
    'Rum': 423,
    'Lokman': 430,
    'Secde': 434,
    'Ahzab': 437,
    'Sebe': 447,
    'Fatır': 454,
    'Yasin': 460,
    'Saffat': 467,
    'Sad': 477,
    'Zümer': 484,
    'Mü\'min': 494,
    'Fussilet': 503,
    'Şura': 510,
    'Zuhruf': 517,
    'Duhan': 525,
    'Casiye': 528,
    'Ahkaf': 533,
    'Muhammed': 538,
    'Fetih': 543,
    'Hucurat': 547,
    'Kaf': 550,
    'Zariyat': 554,
    'Tur': 557,
    'Necm': 561,
    'Kamer': 564,
    'Rahman': 568,
    'Vakıa': 572,
    'Hadid': 577,
    'Mücadele': 581,
    'Haşr': 585,
    'Mümtehine': 589,
    'Saff': 592,
    'Cuma': 593,
    'Münafikun': 595,
    'Teğabün': 596,
    'Talak': 599,
    'Tahrim': 601,
    'Mülk': 603,
    'Kalem': 606,
    'Hakka': 609,
    'Mearic': 612,
    'Nuh': 615,
    'Cin': 617,
    'Müzzemmil': 620,
    'Müddessir': 622,
    'Kıyamet': 625,
    'İnsan': 627,
    'Mürselat': 629,
    'Nebe': 632,
    'Naziat': 634,
    'Abese': 636,
    'Tekvir': 638,
    'İnfitar': 640,
    'Mutaffifin': 641,
    'İnşikak': 643,
    'Büruc': 644,
    'Tarık': 645,
    'A\'la': 646,
    'Ğaşiye': 647,
    'Fecr': 648,
    'Beled': 650,
    'Şems': 651,
    'Leyl': 652,
    'Duha': 653,
    'İnşirah': 654,
    'Tin': 654,
    'Alak': 655,
    'Kadir': 656,
    'Beyyine': 656,
    'Zilzal': 657,
    'Adiyat': 658,
    'Karia': 658,
    'Tekasür': 659,
    'Asr': 659,
    'Hümeze': 660,
    'Fil': 660,
    'Kureyş': 661,
    'Maun': 661,
    'Kevser': 661,
    'Kafirun': 662,
    'Nasr': 662,
    'Tebbet': 662,
    'İhlas': 663,
    'Felak': 663,
    'Nas': 663,
  };

  static final List<MapEntry<String, int>> tumSureKayitlari =
      sureListesi.entries.toList(growable: false);

  static const Map<int, int> ingilizceCuzBaslangicSayfalari = {
    1: 1,
    2: 23,
    3: 44,
    4: 66,
    5: 88,
    6: 109,
    7: 129,
    8: 153,
    9: 174,
    10: 197,
    11: 217,
    12: 240,
    13: 263,
    14: 285,
    15: 310,
    16: 334,
    17: 361,
    18: 384,
    19: 408,
    20: 437,
    21: 459,
    22: 483,
    23: 506,
    24: 536,
    25: 558,
    26: 585,
    27: 610,
    28: 642,
    29: 665,
    30: 698,
  };

  static const Map<int, int> arapcaCuzBaslangicSayfalari = {
    1: 1,
    2: 9,
    3: 17,
    4: 24,
    5: 33,
    6: 40,
    7: 48,
    8: 57,
    9: 65,
    10: 73,
    11: 81,
    12: 89,
    13: 97,
    14: 106,
    15: 114,
    16: 122,
    17: 132,
    18: 140,
    19: 149,
    20: 158,
    21: 166,
    22: 175,
    23: 183,
    24: 192,
    25: 201,
    26: 210,
    27: 219,
    28: 229,
    29: 239,
    30: 250,
  };

  static const List<int> ingilizceSureSayfalari = [
    1, 1, 52, 83, 114, 136, 162, 191, 202, 224,
    239, 256, 271, 278, 285, 293, 310, 324, 338, 348,
    361, 373, 384, 395, 405, 414, 430, 441, 454, 463,
    470, 475, 478, 490, 497, 504, 511, 523, 531, 541,
    552, 559, 567, 576, 580, 585, 590, 595, 601, 604,
    608, 612, 616, 621, 625, 631, 637, 642, 646, 650,
    653, 655, 656, 658, 661, 663, 665, 669, 673, 676,
    679, 682, 685, 687, 690, 693, 695, 698, 701, 704,
    706, 708, 709, 712, 713, 715, 716, 717, 718, 720,
    722, 723, 724, 725, 725, 726, 727, 728, 729, 729,
    730, 731, 731, 732, 733, 733, 734, 734, 735, 735,
    736, 736, 736, 737,
  ];

  static const List<int> arapcaSureSayfalari = [
    1, 1, 20, 31, 42, 51, 60, 71, 75, 83,
    89, 95, 100, 103, 106, 108, 114, 119, 124, 127,
    132, 136, 140, 143, 148, 151, 156, 159, 164, 167,
    170, 172, 173, 177, 180, 182, 185, 188, 191, 195,
    199, 201, 204, 207, 208, 210, 212, 214, 216, 217,
    218, 220, 221, 222, 224, 225, 227, 229, 231, 232,
    233, 234, 235, 236, 237, 238, 239, 240, 241, 242,
    243, 244, 245, 246, 247, 248, 249, 250, 250, 251,
    252, 253, 253, 254, 254, 255, 255, 256, 256, 257,
    257, 258, 258, 258, 259, 259, 259, 260, 260, 260,
    261, 261, 261, 261, 262, 262, 262, 262, 263, 263,
    263, 263, 264, 264,
  ];

  static final List<MapEntry<String, int>> ingilizceSureKayitlari =
      List<MapEntry<String, int>>.generate(
    tumSureKayitlari.length,
    (i) => MapEntry(tumSureKayitlari[i].key, ingilizceSureSayfalari[i]),
    growable: false,
  );

  static final List<MapEntry<String, int>> arapcaSureKayitlari =
      List<MapEntry<String, int>>.generate(
    tumSureKayitlari.length,
    (i) => MapEntry(tumSureKayitlari[i].key, arapcaSureSayfalari[i]),
    growable: false,
  );

  static List<MapEntry<String, int>> sureKayitlariForSurum(QuranSurum surum) {
    switch (surum) {
      case QuranSurum.turkce:
        return tumSureKayitlari;
      case QuranSurum.ingilizce:
        return ingilizceSureKayitlari;
      case QuranSurum.arapca:
        return arapcaSureKayitlari;
    }
  }

  static Map<int, int> cuzSayfalariForSurum(QuranSurum surum) {
    switch (surum) {
      case QuranSurum.turkce:
        return cuzBaslangicSayfalari;
      case QuranSurum.ingilizce:
        return ingilizceCuzBaslangicSayfalari;
      case QuranSurum.arapca:
        return arapcaCuzBaslangicSayfalari;
    }
  }

  static int cuzBulForSayfa(
    int sayfa, {
    QuranSurum surum = QuranSurum.turkce,
  }) {
    int sonuc = 1;
    for (final giris in cuzSayfalariForSurum(surum).entries) {
      if (sayfa >= giris.value) {
        sonuc = giris.key;
      } else {
        break;
      }
    }
    return sonuc;
  }

  static final Map<QuranSurum, Map<int, int>> _sayfaSureIndeksHaritasi = {};

  static Map<int, int> _sayfaSureHaritasiGetir(QuranSurum surum) {
    return _sayfaSureIndeksHaritasi.putIfAbsent(surum, () {
      final kayitlar = sureKayitlariForSurum(surum);
      final harita = <int, int>{};
      for (var i = 0; i < kayitlar.length; i++) {
        harita.putIfAbsent(kayitlar[i].value, () => i);
      }
      return harita;
    });
  }

  static final Map<
    (QuranSurum, String),
    List<({String tr, String yerellesmis, String arapca})>
  > _normalizeSureOnbellegi = {};

  static List<({String tr, String yerellesmis, String arapca})>
      _normalizeSureListesiGetir(QuranSurum surum, String dilKodu) {
    return _normalizeSureOnbellegi.putIfAbsent((surum, dilKodu), () {
      final kayitlar = sureKayitlariForSurum(surum);
      return kayitlar
          .map(
            (giris) => (
              tr: sureAramaNormalize(giris.key),
              yerellesmis: sureAramaNormalize(sureAdiCevir(giris.key, dilKodu)),
              arapca: sureAramaNormalize(sureAdiCevir(giris.key, 'ar')),
            ),
          )
          .toList(growable: false);
    });
  }

  static int aktifSureIndexForSayfa(
    int sayfa, {
    int? seciliSureIndex,
    QuranSurum surum = QuranSurum.turkce,
  }) {
    final kayitlar = sureKayitlariForSurum(surum);
    if (seciliSureIndex != null &&
        seciliSureIndex >= 0 &&
        seciliSureIndex < kayitlar.length &&
        kayitlar[seciliSureIndex].value == sayfa) {
      return seciliSureIndex;
    }
    if (sayfa <= baslangicSayfasi) return 0;

    final tamEslesme = _sayfaSureHaritasiGetir(surum)[sayfa];
    if (tamEslesme != null) {
      return tamEslesme;
    }

    var targetIndex = 0;
    for (var i = 0; i < kayitlar.length; i++) {
      if (kayitlar[i].value < sayfa) {
        targetIndex = i;
      } else {
        break;
      }
    }
    return targetIndex;
  }

  static int sayfaSinirla(
    int sayfa,
    int toplamSayfa, {
    int varsayilan = baslangicSayfasi,
  }) {
    if (toplamSayfa <= 0) return varsayilan;
    if (sayfa < 1 || sayfa > toplamSayfa) {
      return varsayilan.clamp(1, toplamSayfa);
    }
    return sayfa;
  }

  static Set<int> gecerliYerImleri(Iterable<int> yerImleri, int toplamSayfa) {
    if (toplamSayfa <= 0) {
      return yerImleri.where((s) => s >= 1).toSet();
    }
    return yerImleri.where((s) => s >= 1 && s <= toplamSayfa).toSet();
  }

  static String sureAdiCevir(String trSureAdi, [String? dilKodu]) =>
      quran_sureler.sureAdiCevir(trSureAdi, dilKodu);

  static String sureAramaNormalize(String metin) {
    final buffer = StringBuffer();
    for (final rune in metin.runes) {
      if ((rune >= 0x064B && rune <= 0x065F) ||
          rune == 0x0670 ||
          rune == 0x0640 ||
          rune == 0x0307) {
        continue;
      }
      switch (rune) {
        case 0x0622:
        case 0x0623:
        case 0x0625:
        case 0x0671:
          buffer.write('ا');
        case 0x0629:
        case 0x06C1:
        case 0x06D5:
          buffer.write('ه');
        case 0x0649:
        case 0x06CC:
          buffer.write('ي');
        case 0x06A9:
          buffer.write('ك');
        case 0x0130:
        case 0x0049:
        case 0x0131:
        case 0x00CE:
        case 0x00EE:
        case 0x0069:
          buffer.write('i');
        case 0x00C2:
        case 0x00E2:
        case 0x00C1:
        case 0x00E1:
        case 0x00C0:
        case 0x00E0:
          buffer.write('a');
        case 0x00DB:
        case 0x00FB:
        case 0x00DC:
        case 0x00FC:
          buffer.write('u');
        case 0x00D6:
        case 0x00F6:
          buffer.write('o');
        case 0x011E:
        case 0x011F:
          buffer.write('g');
        case 0x015E:
        case 0x015F:
          buffer.write('s');
        case 0x00C7:
        case 0x00E7:
          buffer.write('c');
        case 0x0027:
        case 0x2019:
          break;
        default:
          buffer.write(String.fromCharCode(rune).toLowerCase());
      }
    }
    return buffer.toString();
  }

  @visibleForTesting
  static double renderMaxBoyutHesapla(
    double mantiksalGenislik,
    double pixelOrani,
  ) {
    final fiziksel = mantiksalGenislik * pixelOrani;
    if (!fiziksel.isFinite || fiziksel <= 0) return 1280.0;
    return (fiziksel * 1.5).clamp(1080.0, 1600.0);
  }

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> with WidgetsBindingObserver {
  PdfController? _pdfController;
  PdfDocument? _aktifDokuman;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final ValueNotifier<int> _sayfaNotifier =
      ValueNotifier<int>(QuranPage.baslangicSayfasi);
  final ValueNotifier<double?> _suruklenenSayfaNotifier =
      ValueNotifier<double?>(null);

  int get _currentPage => _sayfaNotifier.value;
  set _currentPage(int deger) => _sayfaNotifier.value = deger;

  int _totalPages = 0;

  set _suruklenenSayfa(double? deger) => _suruklenenSayfaNotifier.value = deger;
  bool _pdfYukleniyor = true;
  bool _pdfHatasi = false;

  bool _pdfDesteklenmiyor = false;
  Future<bool>? _pdfDestekFuture;
  bool _okumaModu = false;
  bool _sistemArayuzuGizli = false;
  int _yuklemeNesli = 0;
  double _renderMaxBoyut = 1280.0;
  bool _kaldiginYerUyarisiBekliyor = false;
  int? _kullaniciSeciliSureIndex;
  int _drawerSekme = 0;
  Set<int> _yerImleri = {};
  List<int> _siraliYerImleri = const [];
  final TextEditingController _pageInputController = TextEditingController();
  final TextEditingController _sureAramaController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _sureArama = '';

  Timer? _sayfaKaydetTimer;
  Timer? _sureAramaDebounce;
  static const Duration _sureAramaGecikmesi = Duration(milliseconds: 80);

  static const Map<int, String> _cuzBaslangicSureleri = {
    1: 'Fatiha',
    2: 'Bakara',
    3: 'Bakara',
    4: 'Âl-i İmran',
    5: 'Nisa',
    6: 'Nisa',
    7: 'Maide',
    8: 'En\'am',
    9: 'A\'raf',
    10: 'Enfal',
    11: 'Tevbe',
    12: 'Hud',
    13: 'Yusuf',
    14: 'Hicr',
    15: 'İsra',
    16: 'Kehf',
    17: 'Enbiya',
    18: 'Mü\'minun',
    19: 'Furkan',
    20: 'Neml',
    21: 'Ankebut',
    22: 'Ahzab',
    23: 'Yasin',
    24: 'Zümer',
    25: 'Fussilet',
    26: 'Ahkaf',
    27: 'Zariyat',
    28: 'Mücadele',
    29: 'Mülk',
    30: 'Nebe',
  };

  List<MapEntry<String, int>> get _sureKayitlari =>
      QuranPage.sureKayitlariForSurum(widget.surum);

  Map<int, int> get _cuzSayfalari =>
      QuranPage.cuzSayfalariForSurum(widget.surum);

  Future<int> _loadSonSayfa() {
    switch (widget.surum) {
      case QuranSurum.turkce:
        return StorageService.loadKuranSayfa();
      case QuranSurum.ingilizce:
        return StorageService.loadIngilizceKuranSayfa();
      case QuranSurum.arapca:
        return StorageService.loadArapcaKuranSayfa();
    }
  }

  Future<void> _saveSonSayfa(int sayfa) {
    switch (widget.surum) {
      case QuranSurum.turkce:
        return StorageService.saveKuranSayfa(sayfa);
      case QuranSurum.ingilizce:
        return StorageService.saveIngilizceKuranSayfa(sayfa);
      case QuranSurum.arapca:
        return StorageService.saveArapcaKuranSayfa(sayfa);
    }
  }

  List<int> _yerImleriSync() {
    switch (widget.surum) {
      case QuranSurum.turkce:
        return StorageService.kuranYerImleriSync();
      case QuranSurum.ingilizce:
        return StorageService.ingilizceKuranYerImleriSync();
      case QuranSurum.arapca:
        return StorageService.arapcaKuranYerImleriSync();
    }
  }

  Future<void> _saveYerImleri(List<int> sayfalar) {
    switch (widget.surum) {
      case QuranSurum.turkce:
        return StorageService.saveKuranYerImleri(sayfalar);
      case QuranSurum.ingilizce:
        return StorageService.saveIngilizceKuranYerImleri(sayfalar);
      case QuranSurum.arapca:
        return StorageService.saveArapcaKuranYerImleri(sayfalar);
    }
  }

  Future<bool> _yerImiToggle(int sayfa) {
    switch (widget.surum) {
      case QuranSurum.turkce:
        return StorageService.kuranYerImiDegistir(sayfa);
      case QuranSurum.ingilizce:
        return StorageService.ingilizceKuranYerImiDegistir(sayfa);
      case QuranSurum.arapca:
        return StorageService.arapcaKuranYerImiDegistir(sayfa);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _yerImleriniAyarla(_yerImleriSync());
    unawaited(_pdfDesteginiHazirla());
  }

  void _yerImleriniAyarla(Iterable<int> yeni) {
    _yerImleri = yeni.toSet();
    _siraliYerImleri =
        QuranPage.gecerliYerImleri(_yerImleri, _totalPages).toList()..sort();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    _renderMaxBoyut = QuranPage.renderMaxBoyutHesapla(size.width, dpr);
  }

  Future<void> _pdfDesteginiHazirla() async {
    var destekli = false;
    try {
      destekli = await _pdfDestekVarMi();
    } catch (e) {
      debugPrint('PDF desteği kontrol edilemedi: $e');
    }
    if (!mounted) return;
    if (!destekli) {
      setState(() {
        _pdfDesteklenmiyor = true;
        _pdfHatasi = true;
        _pdfYukleniyor = false;
      });
      return;
    }
    await _sonSayfadanAc();
  }

  Future<bool> _pdfDestekVarMi() =>
      _pdfDestekFuture ??= QuranPage.debugPdfDestekKontrolu();

  @override
  void didUpdateWidget(covariant QuranPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pdfAsset != widget.pdfAsset ||
        oldWidget.surum != widget.surum) {
      if (_sayfaKaydetTimer?.isActive ?? false) {
        _sayfaKaydetTimer?.cancel();
        _sayfaKaydetTimer = null;
        final eskiSayfa = _currentPage;
        final eskiSurum = oldWidget.surum;
        unawaited(_surumIcinSayfaKaydet(eskiSurum, eskiSayfa));
      } else {
        _sayfaKaydetTimer?.cancel();
      }
      _yuklemeNesli++;
      final eskiController = _pdfController;
      _pdfController = null;
      _aktifDokumaniKapat();
      if (eskiController != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          eskiController.dispose();
        });
      }
      _totalPages = 0;
      _yerImleriniAyarla(_yerImleriSync());
      _kullaniciSeciliSureIndex = null;
      _suruklenenSayfa = null;
      _pdfHatasi = false;
      _pdfYukleniyor = true;
      _pdfDesteginiHazirlaVeAc();
    }
  }

  Future<void> _surumIcinSayfaKaydet(QuranSurum surum, int sayfa) async {
    try {
      switch (surum) {
        case QuranSurum.turkce:
          await StorageService.saveKuranSayfa(sayfa);
        case QuranSurum.ingilizce:
          await StorageService.saveIngilizceKuranSayfa(sayfa);
        case QuranSurum.arapca:
          await StorageService.saveArapcaKuranSayfa(sayfa);
      }
    } catch (_) {}
  }

  Future<void> _pdfDesteginiHazirlaVeAc() async {
    final nesil = _yuklemeNesli;
    try {
      final destek = await _pdfDestekVarMi();
      if (!mounted || nesil != _yuklemeNesli) return;
      _pdfDesteklenmiyor = !destek;
      await _sonSayfadanAc();
    } catch (e) {
      debugPrint('PDF desteği hazırlanamadı: $e');
      if (!mounted || nesil != _yuklemeNesli) return;
      setState(() {
        _pdfDesteklenmiyor = true;
        _pdfHatasi = true;
        _pdfYukleniyor = false;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      _bekleyenSayfaKaydiniFlushEt();
      unawaited(WakelockPlus.disable().catchError((_) {}));
    } else if (state == AppLifecycleState.resumed && _okumaModu) {
      unawaited(WakelockPlus.enable().catchError((_) {}));
    }
  }

  Future<void> _ekranAcikUygula() async {
    try {
      if (_okumaModu) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (e) {
      debugPrint('Ekran açık tutulamadı: $e');
    }
  }

  Future<void> _sonSayfadanAc() async {
    final nesil = _yuklemeNesli;
    var kayitli = 0;
    try {
      kayitli = await _loadSonSayfa();
    } catch (e) {
      debugPrint('Kur\'an son sayfası okunamadı: $e');
    }
    if (!mounted || nesil != _yuklemeNesli) return;

    final baslangic =
        kayitli > 0 ? kayitli : QuranPage.baslangicSayfasi;
    final desteklenmiyor = _pdfDesteklenmiyor;
    setState(() {
      _kaldiginYerUyarisiBekliyor =
          kayitli > 0 && kayitli != QuranPage.baslangicSayfasi;
      _currentPage = baslangic;
      _pageInputController.text = '$baslangic';
      if (desteklenmiyor) {
        _pdfHatasi = true;
        _pdfYukleniyor = false;
      }
    });
    if (!desteklenmiyor) {
      _pdfYukle(baslangic);
    }
  }

  Future<void> _bastanBasla() async {
    if (!mounted) return;
    final nesil = ++_yuklemeNesli;
    _sayfaKaydetTimer?.cancel();
    await _saveSonSayfa(0);
    if (!mounted || nesil != _yuklemeNesli) return;
    setState(() {
      _kaldiginYerUyarisiBekliyor = false;
      _kullaniciSeciliSureIndex = null;
      _suruklenenSayfa = null;
      _pdfHatasi = _pdfDesteklenmiyor;
      _pdfYukleniyor = !_pdfDesteklenmiyor;
      _totalPages = 0;
      _currentPage = QuranPage.baslangicSayfasi;
      _pageInputController.text = '${QuranPage.baslangicSayfasi}';
    });
    _pdfYukle(QuranPage.baslangicSayfasi);
  }

  void _aktifDokumaniKapat() {
    final eski = _aktifDokuman;
    _aktifDokuman = null;
    if (eski != null) {
      unawaited(eski.close().catchError((_) {}));
    }
  }

  void _pdfYukle(int sayfa) {
    if (_pdfDesteklenmiyor) return;
    _aktifDokumaniKapat();
    final eskiController = _pdfController;
    _pdfController = PdfController(
      document: PdfDocument.openAsset(widget.pdfAsset),
      initialPage: sayfa,
    );
    if (eskiController != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        eskiController.dispose();
      });
    }
  }

  Future<PdfPageImage?> _yuksekCozunurlukRender(PdfPage page) {
    const double hedefOlcek = 2.0;
    final double maxBoyut = _renderMaxBoyut;
    final double enUzun = math.max(page.width, page.height);
    final double olcek =
        enUzun > 0 ? math.min(hedefOlcek, maxBoyut / enUzun) : hedefOlcek;
    return page.render(
      width: page.width * olcek,
      height: page.height * olcek,
      format: PdfPageImageFormat.jpeg,
      backgroundColor: '#FFFFFF',
      quality: 85,
    );
  }

  void _yenidenYukle() {
    setState(() {
      _suruklenenSayfa = null;
      _pdfHatasi = _pdfDesteklenmiyor;
      _pdfYukleniyor = !_pdfDesteklenmiyor;
      _totalPages = 0;
    });
    _pdfYukle(_currentPage);
  }

  void _sayfaKaydet(int sayfa) {
    _sayfaKaydetTimer?.cancel();
    _sayfaKaydetTimer = Timer(const Duration(milliseconds: 500), () {
      _saveSonSayfa(sayfa);
    });
  }

  void _bekleyenSayfaKaydiniFlushEt() {
    if (_sayfaKaydetTimer?.isActive ?? false) {
      _sayfaKaydetTimer?.cancel();
      _sayfaKaydetTimer = null;
      if (_totalPages > 0) {
        unawaited(_saveSonSayfa(_currentPage).catchError((Object _) {}));
      }
    }
  }

  @visibleForTesting
  void debugBekleyenSayfaKaydiBaslat(int sayfa, {int toplamSayfa = 664}) {
    _totalPages = toplamSayfa;
    _currentPage = sayfa;
    _sayfaKaydet(sayfa);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sayfaKaydetTimer?.cancel();
    _sureAramaDebounce?.cancel();
    if (_totalPages > 0) {
      unawaited(_saveSonSayfa(_currentPage).catchError((Object _) {}));
    }
    _pageInputController.dispose();
    _sureAramaController.dispose();
    _pdfController?.dispose();
    _pdfController = null;
    _aktifDokumaniKapat();
    _scrollController.dispose();
    _sayfaNotifier.dispose();
    _suruklenenSayfaNotifier.dispose();
    unawaited(WakelockPlus.disable().catchError((_) {}));
    if (_okumaModu || _sistemArayuzuGizli) {
      unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge),
      );
    }
    super.dispose();
  }

  void _goToPage(int page) {
    if (_pdfController == null || _totalPages <= 0) return;
    if (page < 1 || page > _totalPages) return;
    if (_kullaniciSeciliSureIndex != null &&
        _kullaniciSeciliSureIndex! < _sureKayitlari.length &&
        _sureKayitlari[_kullaniciSeciliSureIndex!].value != page) {
      setState(() => _kullaniciSeciliSureIndex = null);
    }
    _pdfController!.jumpToPage(page);
    _pageInputController.text = '$page';
  }

  void _handlePageInput(String value) {
    final page = int.tryParse(batiRakamlari(value.trim()));
    if (page != null && _totalPages > 0 && page >= 1 && page <= _totalPages) {
      _goToPage(page);
    } else {
      _pageInputController.text = '$_currentPage';
      if (_totalPages > 0) {
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                '${ceviri('sayfa')}: 1–$_totalPages',
                textDirection: metinYonu,
              ),
              duration: const Duration(seconds: 2),
            ),
          );
      }
    }
    FocusScope.of(context).unfocus();
  }

  Future<void> _okumaModuDegistir() async {
    final yeni = !_okumaModu;
    setState(() => _okumaModu = yeni);
    _sistemArayuzuGizli = yeni;
    if (yeni) {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    if (!mounted) return;
    await _ekranAcikUygula();
  }

  Future<void> _yerImiDegistir() async {
    final nesil = _yuklemeNesli;
    final aktifController = _pdfController;
    final hedefSayfa = _currentPage;
    final eklendi = await _yerImiToggle(hedefSayfa);
    if (!mounted ||
        nesil != _yuklemeNesli ||
        !identical(_pdfController, aktifController)) {
      return;
    }
    setState(() {
      if (eklendi) {
        _yerImleri.add(hedefSayfa);
      } else {
        _yerImleri.remove(hedefSayfa);
      }
      _yerImleriniAyarla(_yerImleri);
    });
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ceviri(eklendi ? 'yer_imine_eklendi' : 'yer_iminden_cikarildi'),
            textDirection: metinYonu,
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  int get _aktifSureIndex => QuranPage.aktifSureIndexForSayfa(
        _currentPage,
        seciliSureIndex: _kullaniciSeciliSureIndex,
        surum: widget.surum,
      );

  List<MapEntry<String, int>> _gorunenSureKayitlari(String dilKodu) {
    final sorgu = QuranPage.sureAramaNormalize(_sureArama.trim());
    final sureKayitlari = _sureKayitlari;
    if (sorgu.isEmpty) return sureKayitlari;
    final normListe =
        QuranPage._normalizeSureListesiGetir(widget.surum, dilKodu);
    final sonuc = <MapEntry<String, int>>[];
    for (var i = 0; i < sureKayitlari.length; i++) {
      final norm = normListe[i];
      if (norm.yerellesmis.contains(sorgu) ||
          norm.tr.contains(sorgu) ||
          norm.arapca.contains(sorgu)) {
        sonuc.add(sureKayitlari[i]);
      }
    }
    return sonuc;
  }

  void _scrollToCurrentSurah() {
    if (!_scrollController.hasClients) return;

    final aktifSureAdi = _sureKayitlari[_aktifSureIndex].key;
    final gorunenKayitlar =
        _gorunenSureKayitlari(LanguageManager.activeLanguage.value);
    final hedefIndex =
        gorunenKayitlar.indexWhere((giris) => giris.key == aktifSureAdi);
    if (hedefIndex < 0) return;

    const itemHeight = 48.0;
    final offset = hedefIndex * itemHeight;

    final maxScroll = math.max(0.0, _scrollController.position.maxScrollExtent);
    final safeOffset = offset.clamp(0.0, maxScroll);

    if (MediaQuery.disableAnimationsOf(context)) {
      _scrollController.jumpTo(safeOffset);
    } else {
      _scrollController.animateTo(
        safeOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onSureSelected(int sayfaNo, {int? sureIndex}) {
    if (_pdfController == null ||
        _totalPages <= 0 ||
        sayfaNo < 1 ||
        sayfaNo > _totalPages) {
      return;
    }
    setState(() => _kullaniciSeciliSureIndex = sureIndex);
    _goToPage(sayfaNo);
    _scaffoldKey.currentState?.closeEndDrawer();
  }

  Widget _hataGorunumu() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withAlpha(14),
                border: Border.all(color: AppColors.gold.withAlpha(50)),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                color: AppColors.gold,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              ceviri('kuran_yuklenemedi'),
              textAlign: TextAlign.center,
              textDirection: metinYonu,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.55,
                  ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _yenidenYukle,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                ceviri('tekrar_dene'),
                textDirection: metinYonu,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sayfaButonu({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surfaceElevated,
        disabledBackgroundColor: AppColors.surface.withAlpha(90),
        shape: const CircleBorder(),
        minimumSize: const Size(48, 48),
      ),
      icon: Icon(
        icon,
        size: 17,
        color: onTap == null ? AppColors.textMuted : AppColors.textPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_okumaModu,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _okumaModu) {
          _okumaModuDegistir();
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.background,
        appBar: _okumaModu ? null : _appBar(),
        endDrawer: _drawer(),
        body: AppBackground(
          showKaaba: false,
          child: SafeArea(
            top: _okumaModu,
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: _okumaModu
                        ? EdgeInsets.zero
                        : const EdgeInsets.fromLTRB(12, 6, 12, 8),
                    child: DecoratedBox(
                      decoration: _okumaModu
                          ? const BoxDecoration()
                          : BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: AppColors.border),
                            ),
                      child: _okumaModu
                          ? _pdfAlani()
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              child: _pdfAlani(),
                            ),
                    ),
                  ),
                ),

                if (!_okumaModu) _altGezinti(),
              ],
            ),
          ),
        ),
        floatingActionButton: _okumaModu
            ? SafeArea(
                child: FloatingActionButton.small(
                  heroTag: 'okuma_cikis',
                  backgroundColor: AppColors.surfaceHigh,
                  foregroundColor: AppColors.gold,
                  tooltip: ceviri('okuma_modu_kapat'),
                  onPressed: _okumaModuDegistir,
                  child: const Icon(Icons.fullscreen_exit_rounded, size: 20),
                ),
              )
            : null,
      ),
    );
  }

  bool get _belgeHazir => !_pdfYukleniyor && !_pdfHatasi && _totalPages > 0;

  PreferredSizeWidget _appBar() {
    return AppBar(
      titleSpacing: 4,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.baslik,
            textDirection: metinYonu,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          ValueListenableBuilder<int>(
            valueListenable: _sayfaNotifier,
            builder: (context, sayfa, _) {
              final aktifSureTr = _sureKayitlari[_aktifSureIndex].key;
              final aktifSureAdi = QuranPage.sureAdiCevir(aktifSureTr);
              if (_pdfYukleniyor || !_belgeHazir) {
                return Text(
                  _pdfYukleniyor
                      ? ceviri('yukleniyor')
                      : ceviri('kuran_yuklenemedi'),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                );
              }
              final stil = Theme.of(context).textTheme.bodySmall;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('$sayfa / $_totalPages', style: stil),
                  ),
                  Flexible(
                    child: Text(
                      ' • $aktifSureAdi • ${ceviri('cuz')} ${_cuzBulundu(sayfa)}',
                      textDirection: metinYonu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: stil,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      actions: [
        ValueListenableBuilder<int>(
          valueListenable: _sayfaNotifier,
          builder: (context, sayfa, _) {
            final isaretli = _yerImleri.contains(sayfa);
            return IconButton(
              icon: Icon(
                isaretli
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
              color: isaretli ? AppColors.gold : AppColors.textPrimary,
              tooltip: ceviri('yer_imleri'),
              onPressed: _belgeHazir ? _yerImiDegistir : null,
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.fullscreen_rounded),
          tooltip: ceviri('okuma_modu'),
          onPressed: _belgeHazir ? _okumaModuDegistir : null,
        ),
        IconButton(
          icon: const Icon(Icons.format_list_bulleted_rounded),
          tooltip: ceviri('sureler'),
          onPressed: () async {
            _scaffoldKey.currentState?.openEndDrawer();
            await Future.delayed(const Duration(milliseconds: 350));
            if (mounted && _drawerSekme == 0) _scrollToCurrentSurah();
          },
        ),
        const SizedBox(width: 6),
      ],
    );
  }

  Widget _pdfAlani() {
    final aktifController = _pdfController;
    final nesil = _yuklemeNesli;
    return RepaintBoundary(
      child: ColoredBox(
        color: AppColors.backgroundSoft,
        child: _pdfHatasi
            ? _hataGorunumu()
            : aktifController == null
              ? const Center(child: CircularProgressIndicator())
              : PdfView(
                  key: ObjectKey(aktifController),
                  controller: aktifController,
                  renderer: _yuksekCozunurlukRender,
                  scrollDirection: Axis.horizontal,
                  pageSnapping: true,
                  onDocumentLoaded: (document) {
                    if (!mounted ||
                        nesil != _yuklemeNesli ||
                        !identical(_pdfController, aktifController)) {
                      unawaited(document.close().catchError((_) {}));
                      return;
                    }
                    final eski = _aktifDokuman;
                    _aktifDokuman = document;
                    if (eski != null && !identical(eski, document)) {
                      unawaited(eski.close().catchError((_) {}));
                    }
                    final toplam = document.pagesCount;
                    final guvenliSayfa =
                        QuranPage.sayfaSinirla(_currentPage, toplam);
                    final sayfaDuzeltildi = guvenliSayfa != _currentPage;
                    final temizYerImleri =
                        QuranPage.gecerliYerImleri(_yerImleri, toplam);
                    final yerImleriTemizlendi =
                        temizYerImleri.length != _yerImleri.length;
                    final snackbarGoster =
                        _kaldiginYerUyarisiBekliyor && !sayfaDuzeltildi;
                    final kayitliSayfa = _currentPage;

                    setState(() {
                      _totalPages = toplam;
                      _pdfYukleniyor = false;
                      _kaldiginYerUyarisiBekliyor = false;
                      if (sayfaDuzeltildi) {
                        _currentPage = guvenliSayfa;
                        _kullaniciSeciliSureIndex = null;
                      }
                      _yerImleriniAyarla(
                        yerImleriTemizlendi ? temizYerImleri : _yerImleri,
                      );
                      _pageInputController.text = '$_currentPage';
                    });

                    if (yerImleriTemizlendi) {
                      unawaited(
                        _saveYerImleri(
                          List<int>.from(_siraliYerImleri),
                        ),
                      );
                    }

                    if (snackbarGoster) {
                      ScaffoldMessenger.maybeOf(context)
                        ?..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              '${ceviri('kaldigin_yer')} • $kayitliSayfa',
                              textDirection: metinYonu,
                            ),
                            duration: const Duration(seconds: 6),
                            action: SnackBarAction(
                              label: ceviri('bastan_basla'),
                              onPressed: _bastanBasla,
                            ),
                          ),
                        );
                    }

                    if (sayfaDuzeltildi) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted &&
                            nesil == _yuklemeNesli &&
                            identical(_pdfController, aktifController)) {
                          _pdfController?.jumpToPage(_currentPage);
                        }
                      });
                    }
                    _sayfaKaydet(_currentPage);
                  },
                  onDocumentError: (error) {
                    if (!mounted ||
                        nesil != _yuklemeNesli ||
                        !identical(_pdfController, aktifController)) {
                      return;
                    }
                    debugPrint('Kur\'an PDF yüklenemedi: $error');
                    setState(() {
                      _pdfHatasi = true;
                      _pdfYukleniyor = false;
                      _kaldiginYerUyarisiBekliyor = false;
                    });
                  },
                  onPageChanged: (page) {
                    if (!mounted ||
                        nesil != _yuklemeNesli ||
                        !identical(_pdfController, aktifController)) {
                      return;
                    }
                    if (_kullaniciSeciliSureIndex != null &&
                        _kullaniciSeciliSureIndex! < _sureKayitlari.length &&
                        _sureKayitlari[_kullaniciSeciliSureIndex!].value !=
                            page) {
                      _kullaniciSeciliSureIndex = null;
                    }
                    _currentPage = page;
                    _pageInputController.text = '$page';
                    _sayfaKaydet(page);
                  },
                ),
      ),
    );
  }

  Widget _altGezinti() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 2),
      decoration: BoxDecoration(
        color: AppColors.surface.withAlpha(235),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: _sayfaNotifier,
        builder: (context, sayfa, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _sayfaButonu(
                  icon: Icons.arrow_back_ios_new_rounded,
                  tooltip: ceviri('geri'),
                  onTap: sayfa > 1 ? () => _goToPage(sayfa - 1) : null,
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 84,
                        maxWidth: 112,
                        minHeight: 48,
                      ),
                      child: TextField(
                        controller: _pageInputController,
                        textDirection: TextDirection.ltr,
                        maxLength: 3,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontFeatures: const [
                            FontFeature.tabularFigures(),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '$sayfa',
                          hintTextDirection: TextDirection.ltr,
                          counterText: '',
                          isDense: true,
                          filled: true,
                          fillColor: AppColors.surfaceElevated,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 8,
                          ),
                        ),
                        onSubmitted: _handlePageInput,
                        onTapOutside: (_) {
                          _pageInputController.text = '$sayfa';
                          FocusScope.of(context).unfocus();
                        },
                      ),
                    ),
                  ),
                ),
                _sayfaButonu(
                  icon: Icons.arrow_forward_ios_rounded,
                  tooltip: ceviri('tesbihat_sonraki'),
                  onTap: sayfa < _totalPages
                      ? () => _goToPage(sayfa + 1)
                      : null,
                ),
              ],
            ),
            if (_totalPages > 1)
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape:
                      const RoundSliderOverlayShape(overlayRadius: 20),
                  tickMarkShape: SliderTickMarkShape.noTickMark,
                  activeTrackColor: AppColors.gold,
                  inactiveTrackColor: AppColors.border,
                  thumbColor: AppColors.gold,
                ),
                child: ValueListenableBuilder<double?>(
                  valueListenable: _suruklenenSayfaNotifier,
                  builder: (context, suruklenen, _) => Slider(
                    min: 1,
                    max: _totalPages.toDouble(),
                    divisions: _totalPages - 1,
                    value: (suruklenen ?? sayfa.toDouble())
                        .clamp(1.0, _totalPages.toDouble()),
                    label: '${suruklenen?.round() ?? sayfa}',
                    onChanged: (deger) {
                      _suruklenenSayfa = deger;
                    },
                    onChangeEnd: (deger) {
                      final hedef = deger.round();
                      _suruklenenSayfa = null;
                      _goToPage(hedef);
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _drawer() {
    return Drawer(
      width: math.min(MediaQuery.sizeOf(context).width * 0.78, 340.0),
      backgroundColor: AppColors.backgroundSoft,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ceviri('kuran'),
                          textDirection: metinYonu,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        ValueListenableBuilder<int>(
                          valueListenable: _sayfaNotifier,
                          builder: (context, sayfa, _) {
                            final stil = Theme.of(context).textTheme.bodySmall;
                            if (_pdfYukleniyor || !_belgeHazir) {
                              return Text(
                                _pdfYukleniyor ? ceviri('yukleniyor') : '',
                                textDirection: metinYonu,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: stil,
                              );
                            }
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    '$sayfa / $_totalPages',
                                    style: stil,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    ' • ${ceviri('cuz')} ${_cuzBulundu(sayfa)}',
                                    textDirection: metinYonu,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: stil,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: ceviri('kapat'),
                    onPressed: () => _scaffoldKey.currentState?.closeEndDrawer(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  _drawerSekmesi(0, ceviri('sureler')),
                  const SizedBox(width: 8),
                  _drawerSekmesi(1, ceviri('cuzler')),
                  const SizedBox(width: 8),
                  _drawerSekmesi(2, ceviri('yer_imleri')),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            Expanded(child: _drawerIcerigi()),
          ],
        ),
      ),
    );
  }

  Widget _drawerSekmesi(int deger, String etiket) {
    final secili = _drawerSekme == deger;
    const yaricap = BorderRadius.all(Radius.circular(AppRadius.pill));
    return Expanded(
      child: Semantics(
        button: true,
        selected: secili,
        child: Material(
          color: secili
              ? AppColors.gold.withAlpha(20)
              : AppColors.surface.withAlpha(160),
          borderRadius: yaricap,
          child: InkWell(
            onTap: () => setState(() => _drawerSekme = deger),
            borderRadius: yaricap,
            splashColor: AppColors.gold.withAlpha(14),
            highlightColor: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 4,
                  ),
                  child: Text(
                    etiket,
                    textDirection: metinYonu,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: secili ? FontWeight.w600 : FontWeight.w400,
                      color: secili ? AppColors.gold : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _drawerIcerigi() {
    if (_drawerSekme == 2) return _yerImiListesi();
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, aktifDil, _) {
        if (_drawerSekme == 1) return _cuzListesi(aktifDil);
        return _sureListesi(aktifDil);
      },
    );
  }

  Widget _sureListesi(String dilKodu) {
    final sorgu = _sureArama.trim().toLowerCase();
    final sureKayitlari = _sureKayitlari;
    final gorunenKayitlar = _gorunenSureKayitlari(dilKodu);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: TextField(
            controller: _sureAramaController,
            textDirection: metinYonu,
            onChanged: (val) {
              _sureAramaDebounce?.cancel();
              if (val.trim().isEmpty) {
                if (_sureArama != val) setState(() => _sureArama = val);
                return;
              }
              _sureAramaDebounce = Timer(_sureAramaGecikmesi, () {
                if (mounted) setState(() => _sureArama = val);
              });
            },
            style:
                const TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: ceviri('sureler'),
              hintTextDirection: metinYonu,
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
              suffixIcon: _sureArama.isNotEmpty
                  ? IconButton(
                      tooltip: ceviri('temizle'),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () {
                        _sureAramaDebounce?.cancel();
                        _sureAramaController.clear();
                        setState(() => _sureArama = '');
                      },
                    )
                  : null,
              isDense: true,
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 8,
                horizontal: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                borderSide: BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<int>(
            valueListenable: _sayfaNotifier,
            builder: (context, _, _) {
              final aktifSureAdi = sureKayitlari[_aktifSureIndex].key;
              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 16),
                itemExtent: MediaQuery.textScalerOf(context).scale(1.0) > 1.15
                    ? null
                    : 48.0,
                itemCount: gorunenKayitlar.length,
                itemBuilder: (context, index) {
                  final trAdi = gorunenKayitlar[index].key;
                  final sayfaNo = gorunenKayitlar[index].value;
                  final globalIndex = sorgu.isEmpty
                      ? index
                      : _sureKayitlari.indexWhere(
                          (e) => e.key == trAdi,
                        );
                  return _drawerSatiri(
                    baslik: QuranPage.sureAdiCevir(trAdi, dilKodu),
                    sayfa: sayfaNo,
                    secili: trAdi == aktifSureAdi,
                    onTap: () => _onSureSelected(
                      sayfaNo,
                      sureIndex: globalIndex >= 0 ? globalIndex : null,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cuzListesi(String dilKodu) {
    final kayitlar = _cuzSayfalari.entries.toList();
    return ValueListenableBuilder<int>(
      valueListenable: _sayfaNotifier,
      builder: (context, sayfa, _) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
        addAutomaticKeepAlives: false,
        cacheExtent: 480,
        itemCount: kayitlar.length,
        itemBuilder: (context, index) {
          final cuz = kayitlar[index].key;
          final sayfaNo = kayitlar[index].value;
          final trSure = _cuzBaslangicSureleri[cuz] ?? '';
          final yerellesmisSure =
              trSure.isEmpty ? null : QuranPage.sureAdiCevir(trSure, dilKodu);
          final secili = _cuzBulundu(sayfa) == cuz;
          return _drawerSatiri(
            baslik: '${ceviri('cuz')} $cuz',
            altBaslik: yerellesmisSure,
            sayfa: sayfaNo,
            secili: secili,
            onTap: () => _onSureSelected(sayfaNo),
          );
        },
      ),
    );
  }

  int _cuzBulundu(int sayfa) =>
      QuranPage.cuzBulForSayfa(sayfa, surum: widget.surum);

  Widget _yerImiListesi() {
    final sayfalar = _siraliYerImleri;
    if (sayfalar.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bookmark_border_rounded,
                size: 34,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 10),
              Text(
                ceviri('yer_imi_yok'),
                textAlign: TextAlign.center,
                textDirection: metinYonu,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }
    return ValueListenableBuilder<int>(
      valueListenable: _sayfaNotifier,
      builder: (context, aktifSayfa, _) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
        addAutomaticKeepAlives: false,
        cacheExtent: 480,
        itemCount: sayfalar.length,
        itemBuilder: (context, index) {
          final sayfa = sayfalar[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Material(
              color: sayfa == aktifSayfa
                  ? AppColors.gold.withAlpha(14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: InkWell(
                onTap: () => _onSureSelected(sayfa),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                splashColor: AppColors.gold.withAlpha(14),
                highlightColor: Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.bookmark_rounded,
                        size: 17,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${ceviri('sayfa')} $sayfa',
                          textDirection: metinYonu,
                          style: TextStyle(
                            fontSize: 14,
                            color: sayfa == aktifSayfa
                                ? AppColors.gold
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: ceviri('sil'),
                        child: IconButton(
                          onPressed: () async {
                            final nesil = _yuklemeNesli;
                            final aktifController = _pdfController;
                            await _yerImiToggle(sayfa);
                            if (!mounted ||
                                nesil != _yuklemeNesli ||
                                !identical(_pdfController, aktifController)) {
                              return;
                            }
                            setState(() {
                              _yerImleriniAyarla(_yerImleriSync());
                            });
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          tooltip: ceviri('sil'),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _drawerSatiri({
    required String baslik,
    String? altBaslik,
    required int sayfa,
    required bool secili,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: secili ? AppColors.gold.withAlpha(14) : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          splashColor: AppColors.gold.withAlpha(14),
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        baslik,
                        textDirection: metinYonu,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              secili ? AppColors.gold : AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight:
                              secili ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      if (altBaslik != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          altBaslik,
                          textDirection: metinYonu,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: secili
                          ? AppColors.gold.withAlpha(80)
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    '$sayfa',
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: secili ? AppColors.gold : AppColors.textMuted,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
