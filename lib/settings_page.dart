import 'package:flutter/material.dart';

import 'languages.dart';
import 'privacy_page.dart';
import 'storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common/app_background.dart';
import 'widgets/common/app_sheet.dart';

class SettingsPage extends StatefulWidget {
  final VoidCallback onDilSec;
  final VoidCallback onBildirim;
  final VoidCallback onVakitAyarlariDegisti;
  final VoidCallback onGorunumDegisti;
  final ValueChanged<int>? onVakitHatirlatmaDegisti;

  const SettingsPage({
    super.key,
    required this.onDilSec,
    required this.onBildirim,
    required this.onVakitAyarlariDegisti,
    required this.onGorunumDegisti,
    this.onVakitHatirlatmaDegisti,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with WidgetsBindingObserver {
  static const List<int> _yontemler = [13, 3, 4, 5, 1, 2];
  static const List<int> _mezhepler = [0, 1];
  static const List<int> _hicriDuzeltmeleri = [-1, 0, 1];
  static const List<int> _hatirlatmaSecenekleri = [0, 5, 10, 15, 20, 30];

  late bool _titrexim;
  late bool _sifirlamaOnayi;
  late int _yontem;
  late int _mezhep;
  late int _hicriKaydirma;
  late int _hatirlatma;
  late String _temaRengi;

  bool? _sonIsCurrent;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _degerleriYukle();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.isCurrentOf(context);
    if (_sonIsCurrent == false && isCurrent == true) {
      _degerleriYukle();
    }
    _sonIsCurrent = isCurrent;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(_degerleriYukle);
    }
  }

  void _degerleriYukle() {
    _titrexim = StorageService.titreximAcik();
    _sifirlamaOnayi = StorageService.sifirlamaOnayi();
    _yontem = StorageService.hesaplamaYontemi();
    _mezhep = StorageService.mezhep();
    _hicriKaydirma = StorageService.hicriKaydirma();
    _hatirlatma = StorageService.vakitHatirlatmaDakika();
    _temaRengi = StorageService.temaRengi();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _anahtar(
    Future<void> Function() kaydet,
    VoidCallback uygula,
  ) async {
    setState(uygula);
    await kaydet();
  }

  Future<void> _temaRengiDegistir(String deger) async {
    setState(() => _temaRengi = deger);
    await StorageService.saveTemaRengi(deger);
    widget.onGorunumDegisti();
  }

  Future<void> _hatirlatmaDegistir(int deger) async {
    setState(() => _hatirlatma = deger);
    await StorageService.saveVakitHatirlatmaDakika(deger);
    await StorageService.vakitHatirlatmalariniTemizle();
    widget.onVakitHatirlatmaDegisti?.call(deger);
  }

  Future<void> _titreximDegistir(bool deger) => _anahtar(
        () => StorageService.saveTitreximAcik(deger),
        () => _titrexim = deger,
      );

  Future<void> _sifirlamaOnayiDegistir(bool deger) => _anahtar(
        () => StorageService.saveSifirlamaOnayi(deger),
        () => _sifirlamaOnayi = deger,
      );

  Future<void> _yontemDegistir(int deger) async {
    setState(() => _yontem = deger);
    await StorageService.saveHesaplamaYontemi(deger);
    widget.onVakitAyarlariDegisti();
  }

  Future<void> _mezhepDegistir(int deger) async {
    setState(() => _mezhep = deger);
    await StorageService.saveMezhep(deger);
    widget.onVakitAyarlariDegisti();
  }

  Future<void> _hicriKaydirmaDegistir(int deger) async {
    setState(() => _hicriKaydirma = deger);
    await StorageService.saveHicriKaydirma(deger);
    widget.onVakitAyarlariDegisti();
  }

  String _temaRengiEtiketi(String deger) => switch (deger) {
        'zumrut' => ceviri('tema_zumrut'),
        'safir' => ceviri('tema_safir'),
        'bakir' => ceviri('tema_bakir'),
        _ => ceviri('tema_altin'),
      };

  String _yontemEtiketi(int deger) => switch (deger) {
        13 => ceviri('yontem_diyanet'),
        3 => ceviri('yontem_mwl'),
        4 => ceviri('yontem_ummulqura'),
        5 => ceviri('yontem_misir'),
        1 => ceviri('yontem_karaci'),
        _ => ceviri('yontem_isna'),
      };

  String _mezhepEtiketi(int deger) =>
      deger == 0 ? ceviri('safi') : ceviri('hanefi');

  String _hicriDuzeltmeEtiketi(int deger) => switch (deger) {
        -1 => '-1',
        0 => '0',
        _ => '+1',
      };

  String _hatirlatmaEtiketi(int deger) =>
      deger == 0 ? ceviri('kapali') : '$deger ${ceviri('dk_once')}';

  Widget _bolum({
    required String baslik,
    required List<Widget> ogeler,
  }) {
    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 7),
            child: Text(
              baslik,
              textDirection: metinYonu,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                color: AppColors.textMuted,
              ),
            ),
          ),
          _AyarKarti(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < ogeler.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 46,
                      color: AppColors.border,
                    ),
                  ogeler[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, _, _) {
        final turkceMi = LanguageManager.current == 'tr';
        final bolumler = <Widget>[
          _bolum(
            baslik: ceviri('gorunum'),
            ogeler: [
              _SecimSatiri<String>(
                icon: Icons.palette_outlined,
                baslik: ceviri('tema_rengi'),
                secenekler: AppColors.temaRenkleri.keys.toList(growable: false),
                deger: _temaRengi,
                etiket: _temaRengiEtiketi,
                renkNoktasi: (anahtar) => AppColors.temaRenkleri[anahtar]!.vurgu,
                onChanged: _temaRengiDegistir,
              ),
            ],
          ),
          _bolum(
            baslik: ceviri('zikir_geri_bildirim'),
            ogeler: [
              _AnahtarSatiri(
                icon: Icons.vibration_rounded,
                baslik: ceviri('titresim'),
                deger: _titrexim,
                onChanged: _titreximDegistir,
              ),
              _AnahtarSatiri(
                icon: Icons.verified_user_outlined,
                baslik: ceviri('sifirlama_onayi'),
                altBaslik: ceviri('sifirlama_onayi_alt'),
                deger: _sifirlamaOnayi,
                onChanged: _sifirlamaOnayiDegistir,
              ),
            ],
          ),
          _bolum(
            baslik: ceviri('vakitler_bildirimler'),
            ogeler: [
              _Satir(
                icon: Icons.notifications_none_rounded,
                baslik: ceviri('bildirim_secenekleri'),
                altBaslik: ceviri('bildirim_secenekleri_alt'),
                onTap: widget.onBildirim,
              ),
              _SecimSatiri<int>(
                icon: Icons.notifications_active_outlined,
                baslik: ceviri('vakit_hatirlatma'),
                secenekler: _hatirlatmaSecenekleri,
                deger: _hatirlatma,
                etiket: _hatirlatmaEtiketi,
                onChanged: _hatirlatmaDegistir,
              ),
              if (!turkceMi || _yontem != 13)
                _SecimSatiri<int>(
                  icon: Icons.calculate_outlined,
                  baslik: ceviri('hesaplama_yontemi'),
                  altBaslik: ceviri('hesaplama_yontemi_alt'),
                  secenekler: _yontemler,
                  deger: _yontem,
                  etiket: _yontemEtiketi,
                  onChanged: _yontemDegistir,
                ),
              if (!turkceMi || _mezhep != 1)
                _SecimSatiri<int>(
                  icon: Icons.compare_arrows_rounded,
                  baslik: ceviri('mezhep'),
                  altBaslik: ceviri('mezhep_alt'),
                  secenekler: _mezhepler,
                  deger: _mezhep,
                  etiket: _mezhepEtiketi,
                  onChanged: _mezhepDegistir,
                ),
              _SecimSatiri<int>(
                icon: Icons.event_repeat_rounded,
                baslik: ceviri('hicri_kaydirma'),
                altBaslik: ceviri('hicri_kaydirma_alt'),
                secenekler: _hicriDuzeltmeleri,
                deger: _hicriKaydirma,
                etiket: _hicriDuzeltmeEtiketi,
                onChanged: _hicriKaydirmaDegistir,
              ),
            ],
          ),
          _bolum(
            baslik: ceviri('uygulama'),
            ogeler: [
              _Satir(
                icon: Icons.language_rounded,
                baslik: ceviri('dil'),
                altBaslik:
                    dunyaDilleriMap[LanguageManager.current] ?? ceviri('dil_alt'),
                onTap: widget.onDilSec,
              ),
              _Satir(
                icon: Icons.shield_outlined,
                baslik: ceviri('gizlilik'),
                altBaslik: ceviri('gizlilik_kisa'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PrivacyPage()),
                ),
              ),
            ],
          ),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(ceviri('ayarlar'), textDirection: metinYonu),
          ),
          body: AppBackground(
            showKaaba: false,
            child: SafeArea(
              top: false,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                itemCount: bolumler.length,
                separatorBuilder: (_, _) => const SizedBox(height: 18),
                itemBuilder: (context, index) => bolumler[index],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AyarKarti extends StatelessWidget {
  final Widget child;
  final Color? color;

  const _AyarKarti({required this.child, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: child,
      ),
    );
  }
}

class _SatirMetni extends StatelessWidget {
  final String baslik;
  final String? altBaslik;

  const _SatirMetni({
    required this.baslik,
    this.altBaslik,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          baslik,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.start,
          textDirection: metinYonu,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.25,
            color: AppColors.textPrimary,
          ),
        ),
        if (altBaslik != null) ...[
          const SizedBox(height: 2),
          Text(
            altBaslik!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            textDirection: metinYonu,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.3,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

class _Satir extends StatelessWidget {
  final IconData icon;
  final String baslik;
  final String? altBaslik;
  final VoidCallback onTap;

  const _Satir({
    required this.icon,
    required this.baslik,
    this.altBaslik,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.gold.withAlpha(14),
      highlightColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 11, 12, 11),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: _SatirMetni(
                  baslik: baslik,
                  altBaslik: altBaslik,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnahtarSatiri extends StatelessWidget {
  final IconData icon;
  final String baslik;
  final String? altBaslik;
  final bool deger;
  final ValueChanged<bool> onChanged;

  const _AnahtarSatiri({
    required this.icon,
    required this.baslik,
    this.altBaslik,
    required this.deger,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!deger),
      splashColor: AppColors.gold.withAlpha(14),
      highlightColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 8, 6),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: _SatirMetni(
                  baslik: baslik,
                  altBaslik: altBaslik,
                ),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                value: deger,
                onChanged: onChanged,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                activeTrackColor: AppColors.gold.withAlpha(120),
                activeThumbColor: AppColors.gold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecimSatiri<T> extends StatelessWidget {
  final IconData icon;
  final String baslik;
  final String? altBaslik;
  final List<T> secenekler;
  final T deger;
  final String Function(T) etiket;
  final Color Function(T)? renkNoktasi;
  final ValueChanged<T> onChanged;

  const _SecimSatiri({
    required this.icon,
    required this.baslik,
    this.altBaslik,
    required this.secenekler,
    required this.deger,
    required this.etiket,
    this.renkNoktasi,
    required this.onChanged,
  });

  T? get _guvenliDeger => secenekler.contains(deger)
      ? deger
      : (secenekler.isNotEmpty ? secenekler.first : null);

  Future<void> _secimPenceresiAc(BuildContext context, T? aktif) async {
    if (secenekler.isEmpty) return;
    final factor = (0.26 + secenekler.length * 0.09).clamp(0.42, 0.68);
    final secilen = await showAppSheet<T>(
      context: context,
      title: baslik,
      subtitle: altBaslik,
      heightFactor: factor,
      builder: (sheetContext) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          _AyarKarti(
            color: AppColors.surfaceElevated,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < secenekler.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 16,
                      color: AppColors.border,
                    ),
                  _secenekSatiri(
                    sheetContext,
                    secenekler[i],
                    secenekler[i] == aktif,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    if (secilen != null && secilen != aktif && context.mounted) {
      onChanged(secilen);
    }
  }

  Widget _secenekSatiri(BuildContext sheetContext, T secenek, bool secili) {
    return InkWell(
      onTap: () => Navigator.of(sheetContext).pop(secenek),
      splashColor: AppColors.gold.withAlpha(14),
      highlightColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 11, 12, 11),
          child: Row(
            children: [
              if (renkNoktasi != null) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: renkNoktasi!(secenek),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  etiket(secenek),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  textDirection: metinYonu,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
                    color: secili ? AppColors.gold : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                secili
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: secili
                    ? AppColors.gold
                    : AppColors.textMuted.withAlpha(110),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aktif = _guvenliDeger;
    return InkWell(
      onTap: () => _secimPenceresiAc(context, aktif),
      splashColor: AppColors.gold.withAlpha(14),
      highlightColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 12, 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxDegerGenisligi =
                  (constraints.maxWidth * 0.38).clamp(88.0, 168.0);
              return Row(
                children: [
                  Icon(icon, size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SatirMetni(
                      baslik: baslik,
                      altBaslik: altBaslik,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (aktif != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxDegerGenisligi),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (renkNoktasi != null) ...[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: renkNoktasi!(aktif),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              etiket(aktif),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              textDirection: metinYonu,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
