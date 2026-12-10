import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../build_config.dart';
import '../cities.dart';
import '../esmaul_husna_page.dart';
import '../guncelleme_diyalogu.dart';
import '../guncelleme_metinleri.dart';
import '../guncelleme_servisi.dart';
import '../kamu_spotu_page.dart';
import '../kaynaklar_page.dart';
import '../languages.dart';
import '../qibla_page.dart';
import '../quran_page.dart';
import '../ramazan_page.dart';
import '../tesbihat_page.dart';
import '../theme/app_theme.dart';

class _DrawerOge {
  final Key? key;
  final IconData icon;
  final String baslik;
  final String? ekBilgi;
  final VoidCallback onTap;

  const _DrawerOge({
    this.key,
    required this.icon,
    required this.baslik,
    this.ekBilgi,
    required this.onTap,
  });
}

class _DrawerGrup {
  final String? baslik;
  final List<_DrawerOge> ogeler;

  const _DrawerGrup(this.baslik, this.ogeler);
}

class AppDrawer extends StatelessWidget {
  final String seciliSehir;
  final String hicriTarih;
  final VoidCallback onSehirSec;
  final VoidCallback onAyarlar;
  final VoidCallback? onRamazan;
  final ValueChanged<String>? onEsmaSecildi;

  final VoidCallback? onKapat;

  const AppDrawer({
    super.key,
    required this.seciliSehir,
    required this.hicriTarih,
    required this.onSehirSec,
    required this.onAyarlar,
    this.onRamazan,
    this.onEsmaSecildi,
    this.onKapat,
  });

  static const String _surum = '1.3.49';

  /// Arka plan güncelleme kontrolünde karşılaştırılacak geçerli sürüm.
  static String get mevcutSurum => _surum;

  static const BorderRadius _butonRadius = BorderRadius.all(
    Radius.circular(AppRadius.sm),
  );

  static const BoxDecoration _drawerKenarDekor = BoxDecoration(
    border: BorderDirectional(
      end: BorderSide(color: AppColors.border),
    ),
  );
  static const BoxDecoration _altCubukDekor = BoxDecoration(
    color: AppColors.backgroundSoft,
    border: Border(top: BorderSide(color: AppColors.border)),
  );

  static const EdgeInsets _listePadding = EdgeInsets.fromLTRB(0, 8, 0, 12);
  static const EdgeInsets _satirPadding = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 11,
  );
  static const EdgeInsets _grupBaslikPadding =
      EdgeInsets.fromLTRB(20, 6, 20, 4);
  static const BoxConstraints _satirMinKisit = BoxConstraints(minHeight: 46);
  static const BoxConstraints _ekBilgiMaxKisit = BoxConstraints(maxWidth: 102);

  static const Widget _satirAyirici = Divider(
    height: 1,
    indent: 54,
    endIndent: 20,
    color: Color(0x0BFFFFFF),
  );
  static const Widget _grupAyirici = Padding(
    padding: EdgeInsets.symmetric(vertical: 6),
    child: Divider(
      height: 1,
      indent: 20,
      endIndent: 20,
      color: AppColors.border,
    ),
  );
  static const Widget _chevronIkon = Icon(
    Icons.chevron_right_rounded,
    size: 18,
    color: AppColors.textMuted,
  );

  static const TextStyle _grupBaslikStil = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: AppColors.textMuted,
  );
  static const TextStyle _satirBaslikStil = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );
  static const TextStyle _satirEkBilgiStil = TextStyle(
    fontSize: 12,
    color: AppColors.textMuted,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const TextStyle _ayarlarButonStil = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const Map<String, Map<String, String>> _ekCeviriler = {
    'grup_konum': {
      'tr': 'Konum',
      'en': 'Location',
      'ar': 'الموقع',
      'de': 'Standort',
      'fr': 'Lieu',
      'ru': 'Место',
      'az': 'Məkan',
      'uz': 'Joylashuv',
      'kk': 'Орын',
      'fa': 'مکان',
      'ur': 'مقام',
      'id': 'Lokasi',
      'ms': 'Lokasi',
      'es': 'Ubicación',
      'it': 'Posizione',
      'nl': 'Locatie',
      'bs': 'Lokacija',
      'sq': 'Vendndodhja',
    },
    'grup_kuran_zikir': {
      'tr': "Kur'an & Zikir",
      'en': 'Quran & Dhikr',
      'ar': 'القرآن والذكر',
      'de': 'Koran & Dhikr',
      'fr': 'Coran & Dhikr',
      'ru': 'Коран и зикр',
      'az': 'Quran & Zikr',
      'uz': 'Qur’on & Zikr',
      'kk': 'Құран & Зікір',
      'fa': 'قرآن و ذکر',
      'ur': 'قرآن اور ذکر',
      'id': 'Al-Qur’an & Zikir',
      'ms': 'Al-Quran & Zikir',
      'es': 'Corán y Dhikr',
      'it': 'Corano e Dhikr',
      'nl': 'Koran & Dhikr',
      'bs': "Kur'an i zikr",
      'sq': 'Kurani & Dhikri',
    },
    'grup_takvim_rehber': {
      'tr': 'Takvim & Rehber',
      'en': 'Calendar & Guide',
      'ar': 'التقويم والدليل',
      'de': 'Kalender & Leitfaden',
      'fr': 'Calendrier & Guide',
      'ru': 'Календарь и памятка',
      'az': 'Təqvim & Bələdçi',
      'uz': 'Taqvim & Qo‘llanma',
      'kk': 'Күнтізбе & Нұсқаулық',
      'fa': 'تقویم و راهنما',
      'ur': 'تقویم اور رہنما',
      'id': 'Kalender & Panduan',
      'ms': 'Kalendar & Panduan',
      'es': 'Calendario y guía',
      'it': 'Calendario e guida',
      'nl': 'Kalender & Gids',
      'bs': 'Kalendar i vodič',
      'sq': 'Kalendari & Udhëzues',
    },
    'ramazan_imsakiye': {
      'tr': 'Ramazan & İmsakiye',
      'en': 'Ramadan & Timetable',
      'ar': 'رمضان والإمساكية',
      'de': 'Ramadan & Gebetsplan',
      'fr': 'Ramadan & Calendrier',
      'ru': 'Рамадан и расписание',
      'az': 'Ramazan & İmsakiyə',
      'uz': 'Ramazon & Taqvim',
      'kk': 'Рамазан & Кесте',
      'fa': 'رمضان و اوقات شرعی',
      'ur': 'رمضان اور اوقاتِ نماز',
      'id': 'Ramadan & Jadwal Salat',
      'ms': 'Ramadan & Jadual Solat',
      'es': 'Ramadán y horario',
      'it': 'Ramadan e orari',
      'nl': 'Ramadan & Gebedsrooster',
      'bs': 'Ramazan i vaktija',
      'sq': 'Ramazani & Kalendari',
    },
    'kamu_spotu': {
      'tr': 'Kamu Spotu',
      'en': 'Public Awareness',
      'ar': 'رسائل توعوية',
      'de': 'Aufklärung & Gesundheit',
      'fr': 'Sensibilisation',
      'ru': 'Социальная памятка',
      'az': 'İctimai Maarifləndirmə',
      'uz': 'Ijtimoiy xabardorlik',
      'kk': 'Әлеуметтік ақпарат',
      'fa': 'آگاهی‌بخشی عمومی',
      'ur': 'عوامی آگاہی',
      'id': 'Edukasi Publik',
      'ms': 'Kesedaran Awam',
      'es': 'Concienciación pública',
      'it': 'Sensibilizzazione',
      'nl': 'Publieke voorlichting',
      'bs': 'Javna svijest',
      'sq': 'Ndërgjegjësimi publik',
    },
  };

  static String _drawerCeviri(String dil, String anahtar) {
    return _ekCeviriler[anahtar]?[dil] ??
        _ekCeviriler[anahtar]?['en'] ??
        _ekCeviriler[anahtar]?['tr'] ??
        anahtar;
  }

  static Widget _grupAyiriciBuilder(BuildContext _, int _) => _grupAyirici;

  void _kapat(BuildContext context) {
    final kapat = onKapat;
    if (kapat != null) {
      kapat();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _kapatVe(BuildContext context, VoidCallback action) {
    _kapat(context);
    action();
  }

  void _sayfaAc(BuildContext context, Widget sayfa) {
    final navigator = Navigator.of(context);
    _kapat(context);
    navigator.push(MaterialPageRoute(builder: (_) => sayfa));
  }

  Future<void> _githubAc() async {
    final uri = Uri.parse('https://github.com/yunsemrd');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _guncellemeyeBasla(BuildContext context, GuncellemeBilgisi bilgi) {
    final navigator = Navigator.of(context);
    _kapat(context);
    GuncellemeDiyalogu.ac(navigator.context, bilgi);
  }

  Widget _guncellemeSatiri(
    BuildContext context,
    GuncellemeBilgisi bilgi,
  ) {
    final dil = LanguageManager.current;
    final etiket =
        '${GuncellemeMetinleri.ceviri(dil, 'guncelle')} • v${bilgi.surum}';

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const Key('drawer_guncelleme_satiri'),
          borderRadius: _butonRadius,
          onTap: () => _guncellemeyeBasla(context, bilgi),
          splashColor: AppColors.gold.withAlpha(20),
          highlightColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.system_update_alt_rounded,
                    size: 18,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      etiket,
                      textDirection: metinYonu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.gold.withAlpha(170),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<_DrawerGrup> _gruplariHazirla(
    BuildContext context,
    String aktifDil,
  ) {
    return [
      _DrawerGrup(_drawerCeviri(aktifDil, 'grup_konum'), [
        _DrawerOge(
          icon: Icons.location_city_rounded,
          baslik: ceviri('sehir'),
          ekBilgi: sehirAdiGoster(seciliSehir),
          onTap: () => _kapatVe(context, onSehirSec),
        ),
        _DrawerOge(
          icon: Icons.explore_outlined,
          baslik: ceviri('kible'),
          onTap: () => _sayfaAc(context, const QiblaPage()),
        ),
      ]),
      _DrawerGrup(_drawerCeviri(aktifDil, 'grup_kuran_zikir'), [
        _DrawerOge(
          icon: Icons.menu_book_rounded,
          baslik: ceviri('kuran'),
          onTap: () => _sayfaAc(context, QuranPage.dilIcin(aktifDil)),
        ),
        _DrawerOge(
          icon: Icons.auto_stories_outlined,
          baslik: ceviri('esmaul_husna'),
          onTap: () => _sayfaAc(
            context,
            EsmaulHusnaPage(onZikirSecildi: onEsmaSecildi),
          ),
        ),
        _DrawerOge(
          icon: Icons.touch_app_outlined,
          baslik: ceviri('namaz_tesbihati'),
          onTap: () => _sayfaAc(context, const TesbihatPage()),
        ),
      ]),
      _DrawerGrup(_drawerCeviri(aktifDil, 'grup_takvim_rehber'), [
        _DrawerOge(
          key: const Key('drawer_ramazan_imsakiye'),
          icon: Icons.nights_stay_outlined,
          baslik: _drawerCeviri(aktifDil, 'ramazan_imsakiye'),
          onTap: () => onRamazan != null
              ? _kapatVe(context, onRamazan!)
              : _sayfaAc(context, RamazanPage(sehir: seciliSehir)),
        ),
        _DrawerOge(
          key: const Key('drawer_kamu_spotu'),
          icon: Icons.campaign_outlined,
          baslik: _drawerCeviri(aktifDil, 'kamu_spotu'),
          onTap: () => _sayfaAc(context, const KamuSpotuPage()),
        ),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final genislik = math.min(MediaQuery.sizeOf(context).width * 0.86, 380.0);
    final textTheme = Theme.of(context).textTheme;

    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, aktifDil, _) {
        final splashRengi = AppColors.gold.withAlpha(12);
        final gruplar = _gruplariHazirla(context, aktifDil);

        return Drawer(
          width: genislik,
          backgroundColor: AppColors.backgroundSoft,
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          clipBehavior: Clip.none,
          shape: const RoundedRectangleBorder(),
          child: DecoratedBox(
            decoration: _drawerKenarDekor,
            child: SafeArea(
              child: Column(
                children: [
                  RepaintBoundary(
                    child: _ustBaslik(context, textTheme),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      addRepaintBoundaries: true,
                      padding: _listePadding,
                      itemCount: gruplar.length,
                      separatorBuilder: _grupAyiriciBuilder,
                      itemBuilder: (context, index) => _grup(
                        gruplar[index],
                        splashRengi: splashRengi,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: _altCubuk(context, textTheme, splashRengi),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _ustBaslik(BuildContext context, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 10, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zikirmatik',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sehirAdiGoster(seciliSehir),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  batiRakamlari(hicriTarih),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _kapat(context),
            icon: const Icon(
              Icons.close_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
            tooltip: ceviri('kapat'),
          ),
        ],
      ),
    );
  }

  Widget _altCubuk(
    BuildContext context,
    TextTheme textTheme,
    Color splashRengi,
  ) {
    return DecoratedBox(
      decoration: _altCubukDekor,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 18, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!fdroidDerlemesi)
              ValueListenableBuilder<GuncellemeBilgisi?>(
                valueListenable: GuncellemeServisi.guncellemeNotifier,
                builder: (context, bilgi, _) {
                  if (bilgi == null || !dahaYeniSurumMu(_surum, bilgi.surum)) {
                    return const SizedBox.shrink();
                  }
                  return _guncellemeSatiri(context, bilgi);
                },
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: const Key('drawer_kaynaklar_buton'),
                  borderRadius: _butonRadius,
                  onTap: () => _sayfaAc(
                    context,
                    KaynaklarPage(uygulamaSurum: _surum),
                  ),
                  splashColor: splashRengi,
                  highlightColor: Colors.transparent,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 34),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.library_books_outlined,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              ceviri('kaynaklar'),
                              textDirection: metinYonu,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: const Key('drawer_ayarlar_buton'),
                    borderRadius: _butonRadius,
                    onTap: () => _kapatVe(context, onAyarlar),
                    splashColor: splashRengi,
                    highlightColor: Colors.transparent,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.settings_outlined,
                              size: 19,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                ceviri('ayarlar'),
                                textDirection: metinYonu,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _ayarlarButonStil,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: const Key('drawer_github_buton'),
                borderRadius: _butonRadius,
                onTap: _githubAc,
                splashColor: splashRengi,
                highlightColor: Colors.transparent,
                child: Tooltip(
                  message: '${ceviri('yapimci')} • github.com/yunsemrd',
                  child: const SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(
                      Icons.code_rounded,
                      size: 19,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'v$_surum',
              textDirection: TextDirection.ltr,
              style: textTheme.labelSmall?.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _grup(
    _DrawerGrup grup, {
    required Color splashRengi,
  }) {
    final toplam = grup.ogeler.length;
    final ogeler = <Widget>[];
    for (var i = 0; i < toplam; i++) {
      if (i > 0) {
        ogeler.add(_satirAyirici);
      }
      ogeler.add(
        _satir(
          grup.ogeler[i],
          splashRengi: splashRengi,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (grup.baslik != null)
          Padding(
            padding: _grupBaslikPadding,
            child: Text(
              grup.baslik!,
              textDirection: metinYonu,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _grupBaslikStil,
            ),
          ),
        Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: ogeler,
          ),
        ),
      ],
    );
  }

  Widget _satir(
    _DrawerOge oge, {
    required Color splashRengi,
  }) {
    final ekBilgi = oge.ekBilgi;
    final ekBilgiVar = ekBilgi != null && ekBilgi.isNotEmpty;

    return InkWell(
      key: oge.key,
      onTap: oge.onTap,
      splashColor: splashRengi,
      highlightColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: _satirMinKisit,
        child: Padding(
          padding: _satirPadding,
          child: Row(
            children: [
              Icon(
                oge.icon,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  oge.baslik,
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _satirBaslikStil,
                ),
              ),
              if (ekBilgiVar) ...[
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: ConstrainedBox(
                    constraints: _ekBilgiMaxKisit,
                    child: Text(
                      ekBilgi,
                      textDirection: metinYonu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _satirEkBilgiStil,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              _chevronIkon,
            ],
          ),
        ),
      ),
    );
  }
}
