import 'dart:async';

import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import 'cities.dart';
import 'clock_service.dart';
import 'hicri_takvim.dart';
import 'languages.dart';
import 'notification_service.dart';
import 'prayer_service.dart';
import 'saat_format.dart';
import 'sonraki_vakit.dart';
import 'storage_service.dart';
import 'theme/app_theme.dart';
import 'vakit_anahtarlari.dart';
import 'widgets/common/app_background.dart';
import 'widgets/common/app_card.dart';

@visibleForTesting
({
  int yil,
  bool ramazanAyinda,
  DateTime baslangic,
  DateTime bayram,
  int gunSayisi,
}) ramazanDonemiHesapla(HicriTarih hicri, {DateTime? bugun}) {
  final ramazanAyinda = hicri.ay == 9;
  final ramazanYili = hicri.ay > 9 ? hicri.yil + 1 : hicri.yil;
  final aritmetikBaslangic =
      kaydirmaliMiladiTariheCevir(HicriTarih(gun: 1, ay: 9, yil: ramazanYili));
  final aritmetikBayram =
      kaydirmaliMiladiTariheCevir(HicriTarih(gun: 1, ay: 10, yil: ramazanYili));
  final varsayilanGunSayisi = DateTime.utc(
    aritmetikBayram.year,
    aritmetikBayram.month,
    aritmetikBayram.day,
  )
      .difference(
        DateTime.utc(
          aritmetikBaslangic.year,
          aritmetikBaslangic.month,
          aritmetikBaslangic.day,
        ),
      )
      .inDays;

  final DateTime baslangic;
  final int gunSayisi;
  final DateTime bayram;
  if (bugun != null && ramazanAyinda) {
    baslangic = DateTime(bugun.year, bugun.month, bugun.day - (hicri.gun - 1));
    gunSayisi =
        hicri.gun > varsayilanGunSayisi ? hicri.gun : varsayilanGunSayisi;
    bayram = DateTime(baslangic.year, baslangic.month, baslangic.day + gunSayisi);
  } else {
    baslangic = aritmetikBaslangic;
    gunSayisi = varsayilanGunSayisi;
    bayram = aritmetikBayram;
  }

  return (
    yil: ramazanYili,
    ramazanAyinda: ramazanAyinda,
    baslangic: baslangic,
    bayram: bayram,
    gunSayisi: gunSayisi,
  );
}

class RamazanPage extends StatefulWidget {
  final Map<String, dynamic> vakitler;
  final String sehir;
  final Future<List<Map<String, String>>> Function(String sehir)?
      veriYukleyici;
  final int baslangicSekme;

  const RamazanPage({
    super.key,
    this.vakitler = const {},
    required this.sehir,
    this.veriYukleyici,
    this.baslangicSekme = 0,
  });

  @override
  State<RamazanPage> createState() => _RamazanPageState();
}

class _RamazanPageState extends State<RamazanPage>
    with WidgetsBindingObserver {
  static final Set<String> _normalizeTurkiyeSehirleri =
      turkiyeSehirleri.map(aramaAnahtari).toSet();

  final ScrollController _imsakiyeScrollController = ScrollController();
  final GlobalKey _ornekSatirKey = GlobalKey();

  late int _aktifSekme;
  late bool _sahurAlarmi;
  late Set<String> _orucGunleri;
  late String _sonGunAnahtari;

  List<Map<String, String>> _gunler = const [];
  Map<String, dynamic> _yedekVakitler = const {};
  bool _imsakiyeYukleniyor = false;
  String? _imsakiyeHata;
  int _istekId = 0;
  int _yedekIstekId = 0;
  int _sahurIstekId = 0;
  Future<void> _sahurIslemKuyrugu = Future<void>.value();
  bool _imsakiyeBaslatildi = false;

  String? _onbellekDonemAnahtari;
  HicriTarih? _onbellekHicri;
  ({
    int yil,
    bool ramazanAyinda,
    DateTime baslangic,
    DateTime bayram,
    int gunSayisi,
  })? _onbellekDonem;

  Map<String, dynamic> get _etkinVakitler =>
      widget.vakitler.isNotEmpty ? widget.vakitler : _yedekVakitler;

  String _guncelGunAnahtari() {
    return StorageService.gunAnahtari(_sehirSimdi());
  }

  void _gunDegisimiKontrolEt({bool zorla = false}) {
    if (!mounted) return;
    final yeniGun = _guncelGunAnahtari();
    if (!zorla && yeniGun == _sonGunAnahtari) return;
    setState(() {
      _sonGunAnahtari = yeniGun;
      _orucGunleri = StorageService.orucGunleriSync();
    });
  }

  void _dakikaDinleyici() => _gunDegisimiKontrolEt();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _aktifSekme = widget.baslangicSekme.clamp(0, 1);
    _sahurAlarmi = StorageService.sahurAlarmi();
    _orucGunleri = StorageService.orucGunleriSync();
    _sonGunAnahtari = _guncelGunAnahtari();
    ClockService.instance.dakika.addListener(_dakikaDinleyici);
    if (widget.vakitler.isEmpty && !_sehirSecilmedi) {
      unawaited(_yedekVakitleriYukle());
    }
    if (_aktifSekme == 1) {
      _imsakiyeBaslatildi = true;
      _imsakiyeYukle();
    }
  }

  Future<void> _yedekVakitleriYukle() async {
    final gecerli = ++_yedekIstekId;
    if (_sehirSecilmedi || widget.vakitler.isNotEmpty) return;
    final onbellek = await PrayerService.cachedPrayerTimes(
      widget.sehir,
      anyDate: true,
    );
    if (!mounted || gecerli != _yedekIstekId || widget.vakitler.isNotEmpty) {
      return;
    }
    if (onbellek != null && onbellek.isNotEmpty) {
      setState(() {
        _yedekVakitler = onbellek;
        _sonGunAnahtari = _guncelGunAnahtari();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _gunDegisimiKontrolEt(zorla: true);
    }
  }

  @override
  void didUpdateWidget(covariant RamazanPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sehir != widget.sehir ||
        oldWidget.veriYukleyici != widget.veriYukleyici) {
      _yedekIstekId++;
      setState(() {
        _gunler = const [];
        _yedekVakitler = const {};
        _imsakiyeHata = null;
      });
      if (widget.vakitler.isEmpty && !_sehirSecilmedi) {
        unawaited(_yedekVakitleriYukle());
      }
      if (_imsakiyeBaslatildi) {
        _imsakiyeYukle();
      }
    } else if (oldWidget.vakitler.isNotEmpty &&
        widget.vakitler.isEmpty &&
        !_sehirSecilmedi) {
      unawaited(_yedekVakitleriYukle());
    }
  }

  @override
  void dispose() {
    ClockService.instance.dakika.removeListener(_dakikaDinleyici);
    WidgetsBinding.instance.removeObserver(this);
    _imsakiyeScrollController.dispose();
    super.dispose();
  }

  bool get _sehirSecilmedi =>
      widget.veriYukleyici == null &&
      (widget.sehir.trim().isEmpty ||
          widget.sehir == StorageService.varsayilanSehir);

  void _sekmeSec(int sekme) {
    if (_aktifSekme == sekme) return;
    setState(() => _aktifSekme = sekme);
    if (sekme == 1 && !_imsakiyeBaslatildi) {
      _imsakiyeBaslatildi = true;
      _imsakiyeYukle();
    } else if (sekme == 1 && _gunler.isNotEmpty) {
      _buguneKaydir();
    }
  }

  Future<void> _imsakiyeYukle({bool force = false}) async {
    final gecerliIstek = ++_istekId;
    if (_sehirSecilmedi) {
      if (!mounted) return;
      setState(() {
        _gunler = const [];
        _imsakiyeYukleniyor = false;
        _imsakiyeHata = null;
      });
      return;
    }
    setState(() {
      _imsakiyeYukleniyor = true;
      _imsakiyeHata = null;
    });

    try {
      final veri = widget.veriYukleyici != null
          ? await widget.veriYukleyici!(widget.sehir)
          : await PrayerService.fetchMonthlyPrayerTimes(
              widget.sehir,
              force: force,
            );
      if (!mounted || gecerliIstek != _istekId) return;
      setState(() {
        _gunler = veri;
        _imsakiyeYukleniyor = false;
      });
      _buguneKaydir();
    } catch (e) {
      if (!mounted || gecerliIstek != _istekId) return;
      final hata = ceviri('hata_vakit');
      final doluIdiyse = _gunler.isNotEmpty;
      setState(() {
        _imsakiyeHata = hata;
        _imsakiyeYukleniyor = false;
      });
      if (doluIdiyse) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(hata, textDirection: metinYonu)),
        );
      }
    }
  }

  void _buguneKaydir() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_imsakiyeScrollController.hasClients ||
          _gunler.isEmpty) {
        return;
      }
      final bugun = _bugunAnahtarlari();
      final bugunIndex =
          _gunler.indexWhere((gun) => _bugunSatiriMi(gun, bugun));
      if (bugunIndex > 2) {
        final kutu = _ornekSatirKey.currentContext?.findRenderObject();
        final satirBoyu =
            (kutu is RenderBox && kutu.hasSize && kutu.size.height > 0)
            ? kutu.size.height
            : 37.0;
        final maxExtent = _imsakiyeScrollController.position.maxScrollExtent;
        final hedefOffset = ((bugunIndex - 1) * satirBoyu)
            .clamp(0.0, maxExtent)
            .toDouble();
        _imsakiyeScrollController.jumpTo(hedefOffset);
      }
    });
  }

  String _sayfaBasligi() {
    return switch (LanguageManager.current) {
      'tr' => 'Ramazan & İmsakiye',
      'ar' => 'رمضان والإمساكية',
      'de' => 'Ramadan & Gebetsplan',
      'fr' => 'Ramadan & Calendrier',
      'ru' => 'Рамадан и расписание',
      'az' => 'Ramazan & İmsakiyə',
      'uz' => 'Ramazon & Taqvim',
      'kk' => 'Рамазан & Кесте',
      'fa' => 'رمضان و اوقات شرعی',
      'ur' => 'رمضان اور اوقاتِ نماز',
      'id' => 'Ramadan & Jadwal Salat',
      'ms' => 'Ramadan & Jadual Solat',
      'es' => 'Ramadán y horario',
      'it' => 'Ramadan e orari',
      'nl' => 'Ramadan & Gebedsrooster',
      'bs' => 'Ramazan i vaktija',
      'sq' => 'Ramazani & Kalendari',
      'en' || _ => 'Ramadan & Timetable',
    };
  }

  String _imsakiyeBaslikMetni() {
    return switch (LanguageManager.current) {
      'tr' => 'Aylık İmsakiye',
      'ar' => 'إمساكية الشهر',
      'de' => 'Monatlicher Gebetsplan',
      'fr' => 'Calendrier mensuel des prières',
      'ru' => 'Расписание намаза на месяц',
      'az' => 'Aylıq İmsakiyə',
      'uz' => 'Oylik namoz taqvimi',
      'kk' => 'Айлық намаз кестесі',
      'fa' => 'تقویم ماهانه اوقات شرعی',
      'ur' => 'ماہانہ اوقاتِ نماز',
      'id' => 'Jadwal Sholat Bulanan',
      'ms' => 'Jadual Solat Bulanan',
      'es' => 'Horario mensual de oración',
      'it' => 'Orari mensili delle preghiere',
      'nl' => 'Maandelijks gebedsrooster',
      'bs' => 'Mjesečna vaktija',
      'sq' => 'Kalendari mujor i namazit',
      'en' || _ => 'Monthly Prayer Timetable',
    };
  }

  String _tarihBaslikMetni() {
    return switch (LanguageManager.current) {
      'tr' => 'Tarih',
      'ar' => 'التاريخ',
      'de' => 'Datum',
      'fr' => 'Date',
      'ru' => 'Дата',
      'az' => 'Tarix',
      'uz' => 'Sana',
      'kk' => 'Күні',
      'fa' => 'تاریخ',
      'ur' => 'تاریخ',
      'id' => 'Tanggal',
      'ms' => 'Tarikh',
      'es' => 'Fecha',
      'it' => 'Data',
      'nl' => 'Datum',
      'bs' => 'Datum',
      'sq' => 'Data',
      'en' || _ => 'Date',
    };
  }

  DateTime _sehirSimdi() {
    final vakitler = _etkinVakitler;
    final timezone = vakitler['_timezone']?.toString().trim();
    if (timezone != null && timezone.isNotEmpty) {
      return sehirDuvarSaati(vakitler);
    }
    final turkiyeSehriMi =
        _normalizeTurkiyeSehirleri.contains(aramaAnahtari(widget.sehir));
    return turkiyeSehriMi ? PrayerService.turkiyeSimdi() : DateTime.now();
  }

  ({String iso, String tarih}) _bugunAnahtarlari() {
    final now = _sehirSimdi();
    final gun = now.day.toString().padLeft(2, '0');
    final ay = now.month.toString().padLeft(2, '0');
    final yil = now.year.toString().padLeft(4, '0');
    return (iso: '$yil-$ay-$gun', tarih: '$gun.$ay.$yil');
  }

  bool _bugunSatiriMi(
    Map<String, String> gun,
    ({String iso, String tarih}) bugun,
  ) {
    return (gun['iso'] ?? '') == bugun.iso ||
        (gun['tarih'] ?? '') == bugun.tarih;
  }

  String _saatMetni(String anahtar, String yedek) {
    final ham = _etkinVakitler[anahtar]?.toString().trim();
    final secilen = (ham == null || ham.isEmpty) ? yedek : ham;
    return secilen.trim().split(' ').first;
  }

  Future<void> _sahurDegistir(bool acik) async {
    final istekId = ++_sahurIstekId;
    setState(() => _sahurAlarmi = acik);
    final islem = _sahurIslemKuyrugu.then((_) async {
      if (istekId != _sahurIstekId) return;
      await StorageService.saveSahurAlarmi(acik);
      if (istekId != _sahurIstekId) return;
      try {
        if (!acik) {
          await NotificationService.cancelSahurNotification();
          if (istekId != _sahurIstekId) return;
        }
        Map<String, dynamic>? hedefVakitler = _etkinVakitler.isNotEmpty
            ? Map<String, dynamic>.from(_etkinVakitler)
            : null;
        if (hedefVakitler == null && !_sehirSecilmedi) {
          hedefVakitler = await PrayerService.cachedPrayerTimes(
            widget.sehir,
            anyDate: true,
          );
        }
        if (!mounted || istekId != _sahurIstekId) return;
        if (hedefVakitler != null && hedefVakitler.isNotEmpty) {
          await NotificationService.schedulePrayerNotifications(
            hedefVakitler,
            force: true,
          );
        }
      } catch (e) {
        debugPrint('Sahur bildirimi güncellenemedi: $e');
      }
    });
    _sahurIslemKuyrugu = islem.catchError((Object _) {});
    await _sahurIslemKuyrugu;
  }

  ({
    HicriTarih hicri,
    ({
      int yil,
      bool ramazanAyinda,
      DateTime baslangic,
      DateTime bayram,
      int gunSayisi,
    }) donem,
  }) _gunlukDonemGetir(DateTime bugun) {
    final anahtar =
        '${widget.sehir}|${LanguageManager.current}|${bugun.year}-${bugun.month}-${bugun.day}';
    final cachedHicri = _onbellekHicri;
    final cachedDonem = _onbellekDonem;
    if (_onbellekDonemAnahtari == anahtar &&
        cachedHicri != null &&
        cachedDonem != null) {
      return (hicri: cachedHicri, donem: cachedDonem);
    }
    final hicri = bugunHicri(
      referansTarih: bugun,
      sehir: widget.sehir,
    );
    final donem = ramazanDonemiHesapla(hicri, bugun: bugun);
    _onbellekDonemAnahtari = anahtar;
    _onbellekHicri = hicri;
    _onbellekDonem = donem;
    return (hicri: hicri, donem: donem);
  }

  Future<void> _orucDegistir(DateTime gun) async {
    await StorageService.orucDurumuDegistir(gun);
    if (!mounted) return;
    setState(() => _orucGunleri = StorageService.orucGunleriSync());
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, _, _) {
        final sehirEtiketi =
            widget.sehir.isNotEmpty ? sehirAdiGoster(widget.sehir) : '';

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                _sayfaBasligi(),
                textDirection: metinYonu,
                maxLines: 1,
              ),
            ),
            actions: [
              if (sehirEtiketi.isNotEmpty)
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width < 360
                          ? (_aktifSekme == 1 ? 72.0 : 88.0)
                          : 120.0,
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: _aktifSekme == 1 ? AppSpacing.xs : AppSpacing.lg,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              sehirEtiketi,
                              textDirection: metinYonu,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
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
              if (_aktifSekme == 1)
                IconButton(
                  key: const Key('imsakiye_yenile_buton'),
                  onPressed: (_imsakiyeYukleniyor || _sehirSecilmedi)
                      ? null
                      : () => _imsakiyeYukle(force: true),
                  tooltip: ceviri('tekrar_dene'),
                  icon: const Icon(Icons.refresh_rounded),
                ),
            ],
          ),
          body: AppBackground(
            showKaaba: false,
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Row(
                    children: [
                      _RamazanSekme(
                        key: const Key('ramazan_sekme_ramazan'),
                        etiket: ceviri('ramazan'),
                        secili: _aktifSekme == 0,
                        onTap: () => _sekmeSec(0),
                      ),
                      _RamazanSekme(
                        key: const Key('ramazan_sekme_imsakiye'),
                        etiket: _imsakiyeBaslikMetni(),
                        secili: _aktifSekme == 1,
                        onTap: () => _sekmeSec(1),
                      ),
                    ],
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: _aktifSekme == 0
                        ? _ramazanGovdesi(context)
                        : _imsakiyeGovdesi(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _ramazanGovdesi(BuildContext context) {
    final imsak = _saatMetni('Fajr', _saatMetni('imsak', '--:--'));
    final iftar = _saatMetni('Maghrib', _saatMetni('aksam', '--:--'));
    final bugun = _sehirSimdi();
    final gunluk = _gunlukDonemGetir(bugun);
    final hicri = gunluk.hicri;
    final donem = gunluk.donem;
    final ramazanAyinda = donem.ramazanAyinda;
    final ramazanBaslangic = donem.baslangic;
    final bayram = donem.bayram;
    final orucGunSayisi = donem.gunSayisi;

    return ListView(
      addAutomaticKeepAlives: false,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _GeriSayimBolumu(
                  ikon: Icons.wb_twilight_rounded,
                  baslik: ceviri('sahur'),
                  saat: saatGoster(imsak),
                  vakit: imsak,
                  vakitler: _etkinVakitler,
                  altBaslik: ceviri('imsak_geri_sayim'),
                ),
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: _GeriSayimBolumu(
                    ikon: Icons.nights_stay_outlined,
                    baslik: ceviri('iftar'),
                    saat: saatGoster(iftar),
                    vakit: iftar,
                    vakitler: _etkinVakitler,
                    altBaslik: ceviri('iftar_geri_sayim'),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            children: [
              SwitchListTile.adaptive(
                value: _sahurAlarmi,
                onChanged: _sahurDegistir,
                activeTrackColor: AppColors.gold.withAlpha(110),
                activeThumbColor: AppColors.gold,
                secondary: const Icon(
                  Icons.alarm_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                title: Text(
                  ceviri('sahur_alarmi'),
                  textDirection: metinYonu,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                subtitle: Text(
                  ceviri('sahur_alarmi_alt'),
                  textDirection: metinYonu,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile.adaptive(
                value: StorageService.ramazanModu(),
                onChanged: (acik) async {
                  await StorageService.saveRamazanModu(acik);
                  if (mounted) setState(() {});
                },
                activeTrackColor: AppColors.gold.withAlpha(110),
                activeThumbColor: AppColors.gold,
                secondary: const Icon(
                  Icons.dark_mode_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                title: Text(
                  ceviri('ramazan_modu'),
                  textDirection: metinYonu,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                subtitle: Text(
                  ceviri('ramazan_modu_alt'),
                  textDirection: metinYonu,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (ramazanAyinda) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs,
              0,
              AppSpacing.xs,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    ceviri('oruc_takibi'),
                    textDirection: metinYonu,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ),
                Text(
                  '${hicri.yil}',
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, kisit) {
                    final sutun = kisit.maxWidth < 360 ? 5 : 7;
                    const aralik = 6.0;
                    final hucreGenislik =
                        (kisit.maxWidth - aralik * (sutun - 1)) / sutun;
                    final hucreYukseklik =
                        hucreGenislik < 48.0 ? 48.0 : hucreGenislik;
                    final satir = (orucGunSayisi + sutun - 1) ~/ sutun;
                    return SizedBox(
                      height: satir * hucreYukseklik + aralik * (satir - 1),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: orucGunSayisi,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: sutun,
                          mainAxisSpacing: aralik,
                          crossAxisSpacing: aralik,
                          mainAxisExtent: hucreYukseklik,
                        ),
                        itemBuilder: (context, index) {
                          final gun = index + 1;
                          final tarih = DateTime(
                            ramazanBaslangic.year,
                            ramazanBaslangic.month,
                            ramazanBaslangic.day + index,
                          );
                          final anahtar = StorageService.gunAnahtari(tarih);
                          final tutuldu = _orucGunleri.contains(anahtar);
                          final bugunMu = tarih.year == bugun.year &&
                              tarih.month == bugun.month &&
                              tarih.day == bugun.day;
                          return Semantics(
                            button: true,
                            selected: tutuldu,
                            label: '$gun',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              onTap: () => _orucDegistir(tarih),
                              child: Ink(
                                decoration: BoxDecoration(
                                  color: tutuldu
                                      ? AppColors.gold.withAlpha(22)
                                      : AppColors.surfaceElevated,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                  border: Border.all(
                                    color: bugunMu
                                        ? AppColors.gold
                                        : AppColors.border,
                                    width: 1.0,
                                  ),
                                ),
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '$gun',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: tutuldu
                                                ? AppColors.gold
                                                : AppColors.textPrimary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        if (tutuldu)
                                          Icon(
                                            Icons.check_rounded,
                                            size: 12,
                                            color: AppColors.gold,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () async {
                      final simdi = _sehirSimdi();
                      final simdiGun = DateTime(
                        simdi.year,
                        simdi.month,
                        simdi.day,
                      );
                      final anahtar = StorageService.gunAnahtari(simdiGun);
                      if (simdiGun.isBefore(ramazanBaslangic) ||
                          !simdiGun.isBefore(bayram)) {
                        return;
                      }
                      await _orucDegistir(simdiGun);
                      if (!context.mounted) return;
                      if (_orucGunleri.contains(anahtar)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ceviri('oruc_tutuldu'),
                              textDirection: metinYonu,
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                    ),
                    label: Text(
                      ceviri('bugun_oruc'),
                      textDirection: metinYonu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                const Icon(
                  Icons.nights_stay_outlined,
                  color: AppColors.textSecondary,
                  size: 24,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  ceviri('ramazan_degil'),
                  textDirection: metinYonu,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.55,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${ramazanBaslangic.day.toString().padLeft(2, '0')}.'
                  '${ramazanBaslangic.month.toString().padLeft(2, '0')}.'
                  '${ramazanBaslangic.year}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.gold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _imsakiyeGovdesi() {
    final bugun = _bugunAnahtarlari();
    return Directionality(
      textDirection: metinYonu,
      child: Column(
        children: [
          _TabloBaslikSeridi(tarihBasligi: _tarihBaslikMetni()),
          Expanded(
            child: _imsakiyeListesi(bugun),
          ),
        ],
      ),
    );
  }

  Widget _imsakiyeListesi(({String iso, String tarih}) bugun) {
    if (_sehirSecilmedi) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_city_outlined,
                  size: 28,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  ceviri('vakitler_icin_sehir_sec'),
                  textAlign: TextAlign.center,
                  textDirection: metinYonu,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.55,
                      ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_imsakiyeYukleniyor && _gunler.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(strokeWidth: 2.2),
            const SizedBox(height: AppSpacing.md),
            Text(
              ceviri('yukleniyor'),
              textDirection: metinYonu,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    if (_imsakiyeHata != null && _gunler.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: Icon(
                    Icons.cloud_off_outlined,
                    size: 28,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  ceviri('hata_vakit'),
                  textAlign: TextAlign.center,
                  textDirection: metinYonu,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.55,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => _imsakiyeYukle(force: true),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(
                    ceviri('tekrar_dene'),
                    textDirection: metinYonu,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_gunler.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 26,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  ceviri('hata_vakit'),
                  textAlign: TextAlign.center,
                  textDirection: metinYonu,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _imsakiyeScrollController,
      cacheExtent: 480,
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      itemCount: _gunler.length,
      itemBuilder: (context, index) {
        final gun = _gunler[index];
        final bugunMu = _bugunSatiriMi(gun, bugun);
        return _ImsakiyeSatiri(
          key: bugunMu
              ? const Key('imsakiye_bugun_satiri')
              : (index == 0 ? _ornekSatirKey : null),
          gun: gun,
          bugunMu: bugunMu,
        );
      },
    );
  }
}

class _RamazanSekme extends StatelessWidget {
  final String etiket;
  final bool secili;
  final VoidCallback onTap;

  const _RamazanSekme({
    super.key,
    required this.etiket,
    required this.secili,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: secili,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.gold.withAlpha(12),
          highlightColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: secili ? AppColors.gold : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              etiket,
              textDirection: metinYonu,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
                color: secili ? AppColors.gold : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabloBaslikSeridi extends StatelessWidget {
  final String tarihBasligi;

  const _TabloBaslikSeridi({required this.tarihBasligi});

  @override
  Widget build(BuildContext context) {
    final baslikStili = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md + AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.md + AppSpacing.sm,
        10,
      ),
      decoration: const BoxDecoration(
        color: AppColors.backgroundSoft,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 17,
            child: Align(
              alignment: aktifDilSagdanSola
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  tarihBasligi,
                  maxLines: 1,
                  style: baslikStili,
                ),
              ),
            ),
          ),
          for (final anahtar in vakitCeviriAnahtarlari)
            Expanded(
              flex: 11,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      ceviri(anahtar),
                      maxLines: 1,
                      style: baslikStili,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ImsakiyeSatiri extends StatelessWidget {
  final Map<String, String> gun;
  final bool bugunMu;

  const _ImsakiyeSatiri({
    super.key,
    required this.gun,
    required this.bugunMu,
  });

  static const _vakitAlanlari = [
    'imsak',
    'gunes',
    'ogle',
    'ikindi',
    'aksam',
    'yatsi',
  ];

  static const TextStyle _saatNormalStil = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const TextStyle _saatBugunStil = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  Widget _vakitHucresi(String saatMetni) {
    return Expanded(
      flex: 11,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              saatMetni,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              softWrap: false,
              style: bugunMu ? _saatBugunStil : _saatNormalStil,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tarihMetni = (gun['tarih'] ?? '').isNotEmpty
        ? gun['tarih']!
        : (gun['iso'] ?? '');

    return Container(
      margin: bugunMu ? const EdgeInsets.symmetric(vertical: 2) : EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 10,
      ),
      decoration: bugunMu
          ? BoxDecoration(
              color: AppColors.gold.withAlpha(24),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.gold, width: 1.0),
            )
          : const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
      child: Row(
        children: [
          Expanded(
            flex: 17,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    tarihMetni,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: bugunMu ? FontWeight.w600 : FontWeight.w500,
                      color: AppColors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (bugunMu) ...[
                  const SizedBox(height: 1),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      ceviri('bugun'),
                      textDirection: metinYonu,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          for (final alan in _vakitAlanlari)
            _vakitHucresi(saatGoster(gun[alan] ?? '--:--')),
        ],
      ),
    );
  }
}

class _GeriSayimBolumu extends StatelessWidget {
  final IconData ikon;
  final String baslik;
  final String saat;
  final String vakit;
  final Map<String, dynamic> vakitler;
  final String altBaslik;

  const _GeriSayimBolumu({
    required this.ikon,
    required this.baslik,
    required this.saat,
    required this.vakit,
    required this.vakitler,
    required this.altBaslik,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, size: 15, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  baslik,
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              saat,
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: 22,
                color: AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          RepaintBoundary(
            child: _GeriSayim(vakit: vakit, vakitler: vakitler),
          ),
          const SizedBox(height: 2),
          Text(
            altBaslik,
            textDirection: metinYonu,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMuted,
                ),
          ),
        ],
      ),
    );
  }
}

class _GeriSayim extends StatefulWidget {
  final String vakit;
  final Map<String, dynamic> vakitler;

  const _GeriSayim({
    required this.vakit,
    required this.vakitler,
  });

  @override
  State<_GeriSayim> createState() => _GeriSayimState();
}

class _GeriSayimState extends State<_GeriSayim> {
  (int saat, int dakika)? _ayrilmisVakit;
  DateTime? _hedef;
  int? _sonGunAnahtari;

  @override
  void initState() {
    super.initState();
    _vakitGuncelle();
  }

  @override
  void didUpdateWidget(covariant _GeriSayim oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vakit != widget.vakit ||
        !identical(oldWidget.vakitler, widget.vakitler)) {
      _vakitGuncelle();
    }
  }

  void _vakitGuncelle() {
    _ayrilmisVakit = _saatDakikaAyristir(widget.vakit);
    _hedef = null;
    _sonGunAnahtari = null;
  }

  DateTime? _hedefZamaniGetir(DateTime referans) {
    final ayrilmis = _ayrilmisVakit;
    if (ayrilmis == null) return null;
    final gunAnahtari =
        referans.year * 10000 + referans.month * 100 + referans.day;
    final mevcut = _hedef;
    if (mevcut != null &&
        _sonGunAnahtari == gunAnahtari &&
        mevcut.isAfter(_karsilastirmaReferansi(mevcut, referans))) {
      return mevcut;
    }
    final yeni = _hedefZamaniOlustur(ayrilmis.$1, ayrilmis.$2, referans);
    _hedef = yeni;
    _sonGunAnahtari = gunAnahtari;
    return yeni;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: ClockService.instance.simdi,
      builder: (context, simdi, _) {
        final referans = sehirDuvarSaati(widget.vakitler, simdi: simdi);
        final kalan = _kalanMetni(_hedefZamaniGetir(referans), referans);
        return Semantics(
          label: ceviri('kalan_sure'),
          value: kalan,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              kalan,
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        );
      },
    );
  }
}

(int, int)? _saatDakikaAyristir(String ham) {
  final parca = ham.split(':');
  if (parca.length < 2) return null;
  final saat = int.tryParse(parca[0].trim());
  final dakika = int.tryParse(parca[1].trim().split(' ').first);
  if (saat == null ||
      dakika == null ||
      saat < 0 ||
      saat > 23 ||
      dakika < 0 ||
      dakika > 59) {
    return null;
  }
  return (saat, dakika);
}

DateTime _hedefZamaniOlustur(int saat, int dakika, DateTime simdi) {
  if (simdi is tz.TZDateTime) {
    var zaman = tz.TZDateTime(
      simdi.location,
      simdi.year,
      simdi.month,
      simdi.day,
      saat,
      dakika,
    );
    if (!zaman.isAfter(simdi)) {
      zaman = tz.TZDateTime(
        simdi.location,
        simdi.year,
        simdi.month,
        simdi.day + 1,
        saat,
        dakika,
      );
    }
    return zaman;
  }
  final simdiDuvar = DateTime.utc(
    simdi.year,
    simdi.month,
    simdi.day,
    simdi.hour,
    simdi.minute,
    simdi.second,
    simdi.millisecond,
    simdi.microsecond,
  );
  var zamanDuvar = DateTime.utc(
    simdi.year,
    simdi.month,
    simdi.day,
    saat,
    dakika,
  );
  if (!zamanDuvar.isAfter(simdiDuvar)) {
    zamanDuvar = DateTime.utc(
      simdi.year,
      simdi.month,
      simdi.day + 1,
      saat,
      dakika,
    );
  }
  return zamanDuvar;
}

DateTime _karsilastirmaReferansi(DateTime hedef, DateTime simdi) {
  return (hedef.isUtc && !simdi.isUtc)
      ? DateTime.utc(
          simdi.year,
          simdi.month,
          simdi.day,
          simdi.hour,
          simdi.minute,
          simdi.second,
          simdi.millisecond,
          simdi.microsecond,
        )
      : simdi;
}

String _kalanMetni(DateTime? hedef, DateTime simdi) {
  if (hedef == null) return '--:--';
  final ref = _karsilastirmaReferansi(hedef, simdi);
  var kalan = hedef.difference(ref);
  if (kalan.isNegative) kalan = Duration.zero;
  final saat = kalan.inHours.toString().padLeft(2, '0');
  final dakika = (kalan.inMinutes % 60).toString().padLeft(2, '0');
  final saniye = (kalan.inSeconds % 60).toString().padLeft(2, '0');
  return '$saat:$dakika:$saniye';
}
