import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'languages.dart';
import 'storage_service.dart';
import 'tesbihat_ceviriler.dart';
import 'theme/app_theme.dart';
import 'widgets/common/app_background.dart';
import 'widgets/common/app_card.dart';

class TesbihatAdimi {
  final int sira;
  final String baslikTr;
  final String baslikEn;
  final String arapca;
  final String okunusuTr;
  final String okunusuEn;
  final String mealiTr;
  final String mealiEn;
  final int hedef;

  const TesbihatAdimi({
    required this.sira,
    required this.baslikTr,
    required this.baslikEn,
    required this.arapca,
    required this.okunusuTr,
    required this.okunusuEn,
    required this.mealiTr,
    required this.mealiEn,
    required this.hedef,
  });

  String baslikDil([String? dilKodu]) {
    final aktif = dilKodu ?? LanguageManager.current;
    if (aktif == 'tr') return baslikTr;
    if (aktif == 'en') return baslikEn;
    final liste = tesbihatCevirileri[aktif];
    if (liste != null && sira >= 1 && sira <= liste.length) {
      return liste[sira - 1].baslik;
    }
    return baslikEn;
  }

  String okunusuDil([String? dilKodu]) {
    final aktif = dilKodu ?? LanguageManager.current;
    return aktif == 'tr' ? okunusuTr : okunusuEn;
  }

  String mealiDil([String? dilKodu]) {
    final aktif = dilKodu ?? LanguageManager.current;
    if (aktif == 'tr') return mealiTr;
    if (aktif == 'en') return mealiEn;
    final liste = tesbihatCevirileri[aktif];
    if (liste != null && sira >= 1 && sira <= liste.length) {
      return liste[sira - 1].meali;
    }
    return mealiEn;
  }
}

const List<TesbihatAdimi> tesbihatAdimlari = [
  TesbihatAdimi(
    sira: 1,
    baslikTr: "Âyetü'l-Kürsî",
    baslikEn: 'Ayat al-Kursi',
    arapca:
        'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ. لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ. لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ. مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ. يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ. وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ. وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ. وَلَا يَئُودُهُ حِفْظُهُمَا. وَهُوَ الْعَلِيُّ الْعَظِيمُ.',
    okunusuTr:
        "Allâhü lâ ilâhe illâ hüve'l-hayyü'l-kayyûm. Lâ te'huzühû sinetün ve lâ nevm. Lehû mâ fi's-semâvâti ve mâ fi'l-ard. Men zellezî yeşfeu indehû illâ bi-iznih. Ya'lemü mâ beyne eydîhim ve mâ halfehüm. Ve lâ yuhîtûne bi-şey'in min ilmihî illâ bi-mâ şâe. Vesia kürsiyyühü's-semâvâti ve'l-ard. Ve lâ yeûdühû hıfzuhümâ. Ve hüve'l-aliyyü'l-azîm.",
    okunusuEn:
        "Allahu la ilaha illa Huwal-Hayyul-Qayyum. La ta'khudhuhu sinatun wa la nawm. Lahu ma fis-samawati wa ma fil-ard. Man dhal-ladhi yashfa'u 'indahu illa bi-idhnih. Ya'lamu ma bayna aydihim wa ma khalfahum. Wa la yuhituna bi-shay'in min 'ilmihi illa bima sha'a. Wasi'a kursiyyuhus-samawati wal-ard. Wa la ya'uduhu hifzhuhuma. Wa Huwal-'Aliyyul-'Azim.",
    mealiTr:
        "Allah, O'ndan başka ilah yoktur; diridir, her şeyin varlığı O'na bağlı ve dayalıdır. Ne uykusu gelir ne de uyur. Göklerde ve yerde ne varsa hepsi O'nundur. O'nun izni olmadıkça katında hiçbir kimse şefaat edemez. Onların önlerinde ve arkalarında olanları O bilir. O'nun ilminden hiçbir şeyi dilediği kadarı dışında kavrayamazlar. O'nun kürsüsü bütün gökleri ve yeri kaplayıp kuşatmıştır. Onları koruyup gözetmek O'na ağır gelmez. O yücedir, büyüktür.",
    mealiEn:
        'Allah! There is no deity except Him, the Ever-Living, the Sustainer of all existence. Neither drowsiness overtakes Him nor sleep. To Him belongs whatever is in the heavens and whatever is on the earth. Who is it that can intercede with Him except by His permission? He knows what is before them and what will be after them, and they encompass not a thing of His knowledge except for what He wills. His Kursi extends over the heavens and the earth, and their preservation tires Him not. And He is the Most High, the Most Great.',
    hedef: 1,
  ),
  TesbihatAdimi(
    sira: 2,
    baslikTr: 'Sübhânallah',
    baslikEn: 'Subhanallah',
    arapca: 'سُبْحَانَ اللَّهِ',
    okunusuTr: 'Sübhânallâh',
    okunusuEn: 'SubhanAllah',
    mealiTr:
        'Allah bütün noksan sıfatlardan münezzehtir, her türlü eksiklikten uzaktır.',
    mealiEn: 'Glory be to Allah; He is free from every imperfection.',
    hedef: 33,
  ),
  TesbihatAdimi(
    sira: 3,
    baslikTr: 'Elhamdülillah',
    baslikEn: 'Alhamdulillah',
    arapca: 'الْحَمْدُ لِلَّهِ',
    okunusuTr: 'Elhamdülillâh',
    okunusuEn: 'Alhamdulillah',
    mealiTr: 'Bütün hamd ve övgüler Allah’a mahsustur.',
    mealiEn: 'All praise and thanks belong to Allah.',
    hedef: 33,
  ),
  TesbihatAdimi(
    sira: 4,
    baslikTr: 'Allâhu Ekber',
    baslikEn: 'Allahu Akbar',
    arapca: 'اللَّهُ أَكْبَرُ',
    okunusuTr: 'Allâhu Ekber',
    okunusuEn: 'Allahu Akbar',
    mealiTr: 'Allah en büyüktür, yüceliği her şeyin üstündedir.',
    mealiEn: 'Allah is the Greatest.',
    hedef: 33,
  ),
  TesbihatAdimi(
    sira: 5,
    baslikTr: 'Lâ ilâhe illallâhu vahdehû',
    baslikEn: 'La ilaha illAllahu wahdahu',
    arapca:
        'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    okunusuTr:
        "Lâ ilâhe illallâhu vahdehû lâ şerîke leh, lehü'l-mülkü ve lehü'l-hamdü ve hüve alâ külli şey'in kadîr.",
    okunusuEn:
        "La ilaha illAllahu wahdahu la sharika lah, lahul-mulku wa lahul-hamdu wa Huwa 'ala kulli shay'in qadir.",
    mealiTr:
        "Allah'tan başka ilah yoktur. O tektir, ortağı yoktur. Mülk O'nundur, hamd O'na mahsustur. O'nun her şeye gücü yeter.",
    mealiEn:
        'There is no deity except Allah alone, without any partner. To Him belongs all dominion and praise, and He is over all things omnipotent.',
    hedef: 1,
  ),
  TesbihatAdimi(
    sira: 6,
    baslikTr: "Allâhümme Ente's-Selâm",
    baslikEn: 'Allahumma Antas-Salam',
    arapca:
        'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
    okunusuTr:
        "Allâhümme ente's-selâmü ve minke's-selâm, tebârekte yâ ze'l-celâli ve'l-ikrâm.",
    okunusuEn:
        'Allahumma Antas-Salamu wa minkas-salam, tabarakta ya Dhal-Jalali wal-Ikram.',
    mealiTr:
        "Allah'ım! Sen Selâm'sın; esenlik ve selâmet ancak Sendendir. Ey celâl ve ikram sahibi, Sen ne yücesin.",
    mealiEn:
        'O Allah, You are Peace and from You comes peace. Blessed are You, O Owner of Majesty and Honor.',
    hedef: 1,
  ),
  TesbihatAdimi(
    sira: 7,
    baslikTr: 'Salavat-ı Şerife',
    baslikEn: 'Salawat',
    arapca:
        'اللَّهُمَّ صَلِّ عَلَى سَيِّدِنَا مُحَمَّدٍ وَعَلَى آلِ سَيِّدِنَا مُحَمَّدٍ',
    okunusuTr:
        'Allâhümme salli alâ seyyidinâ Muhammedin ve alâ âli seyyidinâ Muhammed.',
    okunusuEn:
        "Allahumma salli 'ala sayyidina Muhammadin wa 'ala ali sayyidina Muhammad.",
    mealiTr:
        "Allah'ım! Efendimiz Muhammed'e ve Efendimiz Muhammed'in âline salât ve rahmet eyle.",
    mealiEn:
        'O Allah, send prayers and blessings upon our master Muhammad and upon the family of our master Muhammad.',
    hedef: 10,
  ),
];

class TesbihatPage extends StatefulWidget {
  const TesbihatPage({super.key});

  @override
  State<TesbihatPage> createState() => _TesbihatPageState();
}

class _TesbihatPageState extends State<TesbihatPage> {
  static final _sayacTuslari = <LogicalKeyboardKey>{
    LogicalKeyboardKey.audioVolumeUp,
    LogicalKeyboardKey.audioVolumeDown,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadAdd,
  };

  int _aktifAdimIndex = 0;
  late final List<int> _adimSayaclari =
      List<int>.filled(tesbihatAdimlari.length, 0);
  bool _tamamlandi = false;
  bool _kullaniciEtkilesimi = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (StorageService.hazir) {
      _kayitliDurumuUygula(
        StorageService.tesbihatDurumuSync(adimSayisi: tesbihatAdimlari.length),
      );
    } else {
      unawaited(_durumuYukle().catchError((Object _) {}));
    }
  }

  Future<void> _durumuYukle() async {
    await StorageService.init();
    if (!mounted || _kullaniciEtkilesimi) return;
    final kayit = StorageService.tesbihatDurumuSync(
      adimSayisi: tesbihatAdimlari.length,
    );
    if (kayit == null) return;
    setState(() => _kayitliDurumuUygula(kayit));
  }

  void _kayitliDurumuUygula(
    ({int adimIndex, List<int> sayaclar, int zamanMs})? kayit,
  ) {
    if (kayit == null) return;
    _aktifAdimIndex = kayit.adimIndex;
    for (var i = 0; i < tesbihatAdimlari.length; i++) {
      _adimSayaclari[i] =
          kayit.sayaclar[i].clamp(0, tesbihatAdimlari[i].hedef);
    }
    _tamamlandi = false;
  }

  void _durumuKaydet() {
    final tumAdimlarTamam =
        _tamamlananAdimSayisi == tesbihatAdimlari.length;
    if ((_tamamlandi && tumAdimlarTamam) ||
        (_aktifAdimIndex == 0 && _adimSayaclari.every((s) => s == 0))) {
      unawaited(StorageService.clearTesbihatDurumu().catchError((Object _) {}));
      return;
    }
    final kaydedilecekIndex =
        _tamamlandi ? _ilkEksikAdimIndex : _aktifAdimIndex;
    unawaited(
      StorageService.saveTesbihatDurumu(
        adimIndex: kaydedilecekIndex < 0 ? _aktifAdimIndex : kaydedilecekIndex,
        sayaclar: List<int>.from(_adimSayaclari),
      ).catchError((Object _) {}),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int get _toplamHedef =>
      tesbihatAdimlari.fold<int>(0, (toplam, adim) => toplam + adim.hedef);

  int get _toplamCekilen =>
      _adimSayaclari.fold<int>(0, (toplam, sayi) => toplam + sayi);

  int get _tamamlananAdimSayisi {
    var tamamlanan = 0;
    for (var i = 0; i < tesbihatAdimlari.length; i++) {
      if (_adimSayaclari[i] >= tesbihatAdimlari[i].hedef) {
        tamamlanan++;
      }
    }
    return tamamlanan;
  }

  int get _ilkEksikAdimIndex {
    for (var i = 0; i < tesbihatAdimlari.length; i++) {
      if (_adimSayaclari[i] < tesbihatAdimlari[i].hedef) {
        return i;
      }
    }
    return -1;
  }

  void _eksikAdimaDon() {
    final index = _ilkEksikAdimIndex;
    if (index < 0) return;
    _kullaniciEtkilesimi = true;
    setState(() {
      _tamamlandi = false;
      _aktifAdimIndex = index;
      _basaSarScroll();
    });
    _durumuKaydet();
  }

  void _basaSarScroll() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _zikirCek() {
    if (_tamamlandi) return;
    if (StorageService.titreximAcik()) {
      HapticFeedback.selectionClick();
    }

    final adim = tesbihatAdimlari[_aktifAdimIndex];
    final mevcut = _adimSayaclari[_aktifAdimIndex];

    _kullaniciEtkilesimi = true;
    setState(() {
      if (mevcut < adim.hedef) {
        _adimSayaclari[_aktifAdimIndex] = mevcut + 1;
      }
      if (_adimSayaclari[_aktifAdimIndex] >= adim.hedef) {
        if (_aktifAdimIndex < tesbihatAdimlari.length - 1) {
          _aktifAdimIndex++;
          _basaSarScroll();
        } else {
          _tamamlandi = true;
        }
      }
    });
    _durumuKaydet();
  }

  KeyEventResult _tusOlayi(FocusNode node, KeyEvent event) {
    if (_tamamlandi || !_sayacTuslari.contains(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _zikirCek();
      return KeyEventResult.handled;
    }
    if (event is KeyRepeatEvent) {
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _aktifAdimiSifirla() {
    if (_adimSayaclari[_aktifAdimIndex] <= 0) return;
    _kullaniciEtkilesimi = true;
    setState(() {
      _adimSayaclari[_aktifAdimIndex] = 0;
      _tamamlandi = false;
    });
    _durumuKaydet();
  }

  static const Map<String, Map<String, String>> _metinler = {
    'tr': {
      'adimi_sifirla': 'Adımı Sıfırla',
      'eksik_adima_don': 'Eksik adıma dön',
    },
    'en': {
      'adimi_sifirla': 'Reset Step',
      'eksik_adima_don': 'Return to missing step',
    },
    'ar': {
      'adimi_sifirla': 'تصفير الخطوة',
      'eksik_adima_don': 'العودة إلى الخطوة الناقصة',
    },
    'de': {
      'adimi_sifirla': 'Schritt zurücksetzen',
      'eksik_adima_don': 'Zum fehlenden Schritt zurückkehren',
    },
    'fr': {
      'adimi_sifirla': 'Réinitialiser l’étape',
      'eksik_adima_don': 'Revenir à l’étape manquante',
    },
    'ru': {
      'adimi_sifirla': 'Сбросить шаг',
      'eksik_adima_don': 'Вернуться к пропущенному шагу',
    },
    'az': {
      'adimi_sifirla': 'Addımı Sıfırla',
      'eksik_adima_don': 'Buraxılmış addıma qayıt',
    },
    'uz': {
      'adimi_sifirla': 'Qadamni nolga qaytarish',
      'eksik_adima_don': 'Qoldirilgan qadamga qaytish',
    },
    'kk': {
      'adimi_sifirla': 'Қадамды қалпына келтіру',
      'eksik_adima_don': 'Өткізілген қадамға оралу',
    },
    'fa': {
      'adimi_sifirla': 'بازنشانی مرحله',
      'eksik_adima_don': 'بازگشت به مرحله جامانده',
    },
    'ur': {
      'adimi_sifirla': 'مرحلہ ری سیٹ کریں',
      'eksik_adima_don': 'چھوٹے مرحلے پر واپس جائیں',
    },
    'id': {
      'adimi_sifirla': 'Reset Langkah',
      'eksik_adima_don': 'Kembali ke langkah yang terlewat',
    },
    'ms': {
      'adimi_sifirla': 'Set Semula Langkah',
      'eksik_adima_don': 'Kembali ke langkah yang tertinggal',
    },
    'es': {
      'adimi_sifirla': 'Reiniciar paso',
      'eksik_adima_don': 'Volver al paso faltante',
    },
    'it': {
      'adimi_sifirla': 'Reimposta passo',
      'eksik_adima_don': 'Torna al passaggio mancante',
    },
    'nl': {
      'adimi_sifirla': 'Stap resetten',
      'eksik_adima_don': 'Terug naar ontbrekende stap',
    },
    'bs': {
      'adimi_sifirla': 'Resetuj korak',
      'eksik_adima_don': 'Vrati se na propušteni korak',
    },
    'sq': {
      'adimi_sifirla': 'Rivendos hapin',
      'eksik_adima_don': 'Kthehu te hapi i humbur',
    },
  };

  static String _metin(String anahtar) {
    final dil = LanguageManager.current;
    return _metinler[dil]?[anahtar] ??
        _metinler['en']?[anahtar] ??
        _metinler['tr']?[anahtar] ??
        anahtar;
  }

  void _oncekiAdim() {
    if (_aktifAdimIndex <= 0) return;
    _kullaniciEtkilesimi = true;
    setState(() {
      _tamamlandi = false;
      _aktifAdimIndex--;
      _basaSarScroll();
    });
    _durumuKaydet();
  }

  void _sonrakiAdimaGec() {
    _kullaniciEtkilesimi = true;
    setState(() {
      if (_aktifAdimIndex < tesbihatAdimlari.length - 1) {
        _aktifAdimIndex++;
        _basaSarScroll();
      } else {
        _tamamlandi = true;
      }
    });
    _durumuKaydet();
  }

  void _adimaGit(int index) {
    if (index < 0 || index >= tesbihatAdimlari.length) return;
    _kullaniciEtkilesimi = true;
    setState(() {
      _tamamlandi = false;
      _aktifAdimIndex = index;
      _basaSarScroll();
    });
    _durumuKaydet();
  }

  void _bastanBasla() {
    _kullaniciEtkilesimi = true;
    setState(() {
      _aktifAdimIndex = 0;
      for (var i = 0; i < _adimSayaclari.length; i++) {
        _adimSayaclari[i] = 0;
      }
      _tamamlandi = false;
      _basaSarScroll();
    });
    _durumuKaydet();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, dil, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            title: Text(ceviri('tesbihat_baslik'), textDirection: metinYonu),
            actions: [
              IconButton(
                key: const ValueKey('tesbihat_sifirla_butonu'),
                tooltip: ceviri('tesbihat_bastan_basla'),
                onPressed: _bastanBasla,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: Focus(
            autofocus: true,
            onKeyEvent: _tusOlayi,
            child: AppBackground(
              showKaaba: false,
              child: SafeArea(
                top: false,
                child: _tamamlandi
                    ? _TamamlamaGorunumu(
                        dil: dil,
                        adimSayaclari: _adimSayaclari,
                        tamamlananAdimSayisi: _tamamlananAdimSayisi,
                        toplamCekilen: _toplamCekilen,
                        onBastanBasla: _bastanBasla,
                        onEksikAdimaDon: _tamamlananAdimSayisi <
                                tesbihatAdimlari.length
                            ? _eksikAdimaDon
                            : null,
                      )
                    : _aktifAdimGorunumu(dil),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _aktifAdimGorunumu(String dil) {
    final adim = tesbihatAdimlari[_aktifAdimIndex];
    final aktifSayac = _adimSayaclari[_aktifAdimIndex];
    final adimTamam = aktifSayac >= adim.hedef;
    final adimIlerleme = (aktifSayac / adim.hedef).clamp(0.0, 1.0);
    final kalan = (adim.hedef - aktifSayac).clamp(0, adim.hedef);
    final sonAdim = _aktifAdimIndex == tesbihatAdimlari.length - 1;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            ceviri('tesbihat_adim'),
                            textDirection: metinYonu,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${_aktifAdimIndex + 1} / ${tesbihatAdimlari.length}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '$_toplamCekilen / $_toplamHedef',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < tesbihatAdimlari.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _AdimCipi(
                        key: ValueKey('tesbihat_adim_cipi_${i + 1}'),
                        numara: i + 1,
                        aktif: i == _aktifAdimIndex,
                        tamamlandi:
                            _adimSayaclari[i] >= tesbihatAdimlari[i].hedef,
                        onTap: () => _adimaGit(i),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          adim.baslikDil(dil),
                          textDirection: metinYonu,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${ceviri('tesbihat_hedef')}: ${adim.hedef}',
                        textDirection: metinYonu,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Divider(height: 1),
                  const SizedBox(height: AppSpacing.lg),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        adim.arapca,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: adim.sira == 1 ? 21 : 25,
                          height: 1.85,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(height: 1),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    ceviri('tesbihat_okunusu'),
                    textDirection: metinYonu,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    adim.okunusuDil(dil),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.55,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Divider(height: 1),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    ceviri('tesbihat_meali'),
                    textDirection: metinYonu,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    adim.mealiDil(dil),
                    textDirection: metinYonu,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RepaintBoundary(
                child: Semantics(
                  button: true,
                  label: adim.baslikDil(dil),
                  value: '$aktifSayac / ${adim.hedef}',
                  child: Material(
                    key: const ValueKey('tesbihat_dokun_butonu'),
                    color: AppColors.surface,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(AppRadius.lg),
                      ),
                      side: BorderSide(color: AppColors.borderStrong),
                    ),
                    child: InkWell(
                      onTap: _zikirCek,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      splashColor: AppColors.gold.withAlpha(14),
                      highlightColor: Colors.transparent,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.lg,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 50,
                              height: 50,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned.fill(
                                    child: CircularProgressIndicator(
                                      value: adimIlerleme,
                                      strokeWidth: 3.5,
                                      backgroundColor: AppColors.border,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                  Icon(
                                    adimTamam
                                        ? Icons.check_rounded
                                        : Icons.touch_app_rounded,
                                    size: 20,
                                    color: adimTamam
                                        ? AppColors.gold
                                        : AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$aktifSayac / ${adim.hedef}',
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      height: 1.1,
                                      color: AppColors.textPrimary,
                                      fontFeatures: [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _altIpucuMetni(
                                      adim: adim,
                                      adimTamam: adimTamam,
                                    ),
                                    textDirection: metinYonu,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Icon(
                              Icons.add_rounded,
                              size: 24,
                              color: AppColors.gold,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Flexible(
                    child: TextButton.icon(
                      key: const ValueKey('tesbihat_onceki_butonu'),
                      onPressed: _aktifAdimIndex > 0 ? _oncekiAdim : null,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        disabledForegroundColor: AppColors.textMuted,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: Text(
                        ceviri('tesbihat_onceki'),
                        textDirection: metinYonu,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${ceviri('tesbihat_kalan')}: $kalan',
                      textDirection: metinYonu,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Flexible(
                    child: TextButton.icon(
                      key: const ValueKey('tesbihat_sonraki_butonu'),
                      onPressed: _sonrakiAdimaGec,
                      iconAlignment: IconAlignment.end,
                      style: TextButton.styleFrom(
                        foregroundColor: sonAdim
                            ? AppColors.gold
                            : AppColors.textPrimary,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                      ),
                      icon: Icon(
                        sonAdim
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                      label: Text(
                        sonAdim
                            ? ceviri('tesbihat_bitir')
                            : ceviri('tesbihat_sonraki'),
                        textDirection: metinYonu,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Align(
                alignment: Alignment.center,
                child: TextButton.icon(
                  key: const Key('tesbihat_adim_sifirla_buton'),
                  onPressed: aktifSayac > 0 ? _aktifAdimiSifirla : null,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    disabledForegroundColor: AppColors.textMuted,
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                  ),
                  icon: const Icon(Icons.restart_alt_rounded, size: 16),
                  label: Text(
                    _metin('adimi_sifirla'),
                    textDirection: metinYonu,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _altIpucuMetni({
    required TesbihatAdimi adim,
    required bool adimTamam,
  }) {
    if (adimTamam) {
      return ceviri('tesbihat_ipucu_tamam');
    }
    if (adim.hedef == 1) {
      return ceviri('tesbihat_ipucu_oku');
    }
    return ceviri('tesbihat_ipucu_say');
  }
}

class _AdimCipi extends StatelessWidget {
  final int numara;
  final bool aktif;
  final bool tamamlandi;
  final VoidCallback onTap;

  const _AdimCipi({
    super.key,
    required this.numara,
    required this.aktif,
    required this.tamamlandi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color arkaPlan;
    final Color kenar;
    if (aktif) {
      arkaPlan = AppColors.gold;
      kenar = AppColors.gold;
    } else if (tamamlandi) {
      arkaPlan = AppColors.surfaceElevated;
      kenar = AppColors.borderStrong;
    } else {
      arkaPlan = AppColors.surface;
      kenar = AppColors.border;
    }

    const yaricap = BorderRadius.all(Radius.circular(AppRadius.sm));
    return Material(
      color: arkaPlan,
      borderRadius: yaricap,
      child: InkWell(
        borderRadius: yaricap,
        onTap: onTap,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: kenar),
          ),
          child: tamamlandi && !aktif
              ? const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                )
              : Text(
                  '$numara',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color:
                        aktif ? AppColors.background : AppColors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
        ),
      ),
    );
  }
}

class _TamamlamaGorunumu extends StatelessWidget {
  final String dil;
  final List<int> adimSayaclari;
  final int tamamlananAdimSayisi;
  final int toplamCekilen;
  final VoidCallback onBastanBasla;
  final VoidCallback? onEksikAdimaDon;

  const _TamamlamaGorunumu({
    required this.dil,
    required this.adimSayaclari,
    required this.tamamlananAdimSayisi,
    required this.toplamCekilen,
    required this.onBastanBasla,
    this.onEksikAdimaDon,
  });

  @override
  Widget build(BuildContext context) {
    final geriDonulebilir = Navigator.of(context).canPop();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: Icon(
                Icons.done_all_rounded,
                size: 36,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              ceviri('tesbihat_tamamlandi'),
              textDirection: metinYonu,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              ceviri('tesbihat_tamamlandi_alt'),
              textDirection: metinYonu,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$tamamlananAdimSayisi / ${tesbihatAdimlari.length}',
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ceviri('tesbihat_tamamlanan_adim'),
                            textDirection: metinYonu,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const VerticalDivider(width: 24, thickness: 1),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$toplamCekilen',
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ceviri('tesbihat_toplam_zikir'),
                            textDirection: metinYonu,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                children: [
                  for (var i = 0; i < tesbihatAdimlari.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Icon(
                            adimSayaclari[i] >= tesbihatAdimlari[i].hedef
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: adimSayaclari[i] >= tesbihatAdimlari[i].hedef
                                ? AppColors.success
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tesbihatAdimlari[i].baslikDil(dil),
                              textDirection: metinYonu,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${adimSayaclari[i]} / ${tesbihatAdimlari[i].hedef}',
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              key: const ValueKey('tesbihat_bastan_basla_butonu'),
              onPressed: onBastanBasla,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.background,
                minimumSize: const Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(Icons.replay_rounded),
              label: Text(
                ceviri('tesbihat_bastan_basla'),
                textDirection: metinYonu,
              ),
            ),
            if (onEksikAdimaDon != null) ...[
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                key: const ValueKey('tesbihat_eksik_adima_don_butonu'),
                onPressed: onEksikAdimaDon,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.borderStrong),
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(Icons.undo_rounded),
                label: Text(
                  _TesbihatPageState._metin('eksik_adima_don'),
                  textDirection: metinYonu,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (geriDonulebilir) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
                child: Text(ceviri('kapat'), textDirection: metinYonu),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
