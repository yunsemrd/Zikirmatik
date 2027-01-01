import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'baglanti_hata_mesaji.dart';
import 'kaynaklar_icerik.dart';
import 'languages.dart';
import 'theme/app_theme.dart';
import 'widgets/common/app_background.dart';
import 'widgets/common/app_card.dart';

class KaynaklarPage extends StatelessWidget {
  final String uygulamaSurum;
  final Future<void> Function(Uri uri)? urlAcici;

  const KaynaklarPage({super.key, required this.uygulamaSurum, this.urlAcici});

  Future<void> _urlAc(BuildContext context, String rawUrl) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    var acildi = false;
    try {
      final uri = Uri.tryParse(rawUrl);
      if (uri != null && uri.scheme == 'https') {
        final ozel = urlAcici;
        if (ozel != null) {
          await ozel(uri);
          acildi = true;
        } else if (await canLaunchUrl(uri)) {
          acildi = await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      }
    } catch (e) {
      debugPrint('Bağlantı açma hatası: $e');
    }
    if (!acildi && messenger != null && messenger.mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            baglantiAcilamadiMesaji(),
            textDirection: metinYonu,
          ),
        ),
      );
    }
  }

  Widget _bolumBasligi(String baslik) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, dil, _) {
        final metin = kaynaklarMetniForDil(dil);
        final metinTemasi = Theme.of(context).textTheme;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            leading: IconButton(
              key: const Key('kaynaklar_geri_buton'),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: ceviri('geri'),
            ),
            title: Text(ceviri('kaynaklar'), textDirection: metinYonu),
          ),
          body: AppBackground(
            showKaaba: false,
            child: SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                    child: Text(
                      metin.giris,
                      textDirection: metinYonu,
                      style: metinTemasi.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.55,
                      ),
                    ),
                  ),
                  _bolumBasligi(metin.bolumKuran),
                  _KaynakKarti(
                    key: const Key('kaynaklar_tanzil_kart'),
                    baslik: metin.kuranArapcaBaslik,
                    aciklama: metin.kuranArapcaAciklama,
                    telifNotu: tanzilTelifBildirimi,
                    urlEtiketi: 'tanzil.net',
                    onTap: () => _urlAc(context, 'https://tanzil.net'),
                  ),
                  _KaynakKarti(
                    key: const Key('kaynaklar_alquran_kart'),
                    baslik: metin.kuranApiBaslik,
                    aciklama: metin.kuranApiAciklama,
                    urlEtiketi: 'api.alquran.cloud/v1/quran/',
                    onTap: () => _urlAc(context, 'https://alquran.cloud'),
                  ),
                  _KaynakKarti(
                    key: const Key('kaynaklar_turkce_meal_kart'),
                    baslik: metin.kuranTrBaslik,
                    aciklama: metin.kuranTrAciklama,
                    urlEtiketi: 'tr.wikisource.org',
                    onTap: () => _urlAc(context, 'https://tr.wikisource.org'),
                  ),
                  _KaynakKarti(
                    key: const Key('kaynaklar_ingilizce_meal_kart'),
                    baslik: metin.kuranEnBaslik,
                    aciklama: metin.kuranEnAciklama,
                  ),
                  _bolumBasligi(metin.bolumVakitler),
                  _KaynakKarti(
                    key: const Key('kaynaklar_vakit_paketi_kart'),
                    baslik: metin.vakitPaketBaslik,
                    aciklama: metin.vakitPaketAciklama,
                    urlEtiketi: 'github.com/yunsemrd/Zikirmatik',
                    onTap: () => _urlAc(
                      context,
                      'https://github.com/yunsemrd/Zikirmatik/releases/tag/vakit-data',
                    ),
                  ),
                  _KaynakKarti(
                    key: const Key('kaynaklar_imsakiyem_kart'),
                    baslik: metin.vakitImsakiyemBaslik,
                    aciklama: metin.vakitImsakiyemAciklama,
                    urlEtiketi: 'ezanvakti.imsakiyem.com',
                    onTap: () => _urlAc(context, 'https://ezanvakti.imsakiyem.com'),
                  ),
                  _KaynakKarti(
                    key: const Key('kaynaklar_diyanet_kart'),
                    baslik: metin.vakitDiyanetBaslik,
                    aciklama: metin.vakitDiyanetAciklama,
                    urlEtiketi: 'namazvakti.mtopal.dev',
                    onTap: () => _urlAc(context, 'https://namazvakti.mtopal.dev'),
                  ),
                  _KaynakKarti(
                    key: const Key('kaynaklar_aladhan_kart'),
                    baslik: metin.vakitAladhanBaslik,
                    aciklama: metin.vakitAladhanAciklama,
                    urlEtiketi: 'api.aladhan.com',
                    onTap: () => _urlAc(context, 'https://aladhan.com'),
                  ),
                  _bolumBasligi(metin.bolumYaziTipleri),
                  AppCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: EdgeInsets.zero,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _BaglantiSatiri(
                          key: const Key('kaynaklar_font_lora'),
                          icon: Icons.font_download_outlined,
                          baslik: 'Lora',
                          baslikYonu: TextDirection.ltr,
                          altBaslik: 'The Lora Project Authors • SIL OFL 1.1',
                          altBaslikYonu: TextDirection.ltr,
                          trailingIcon: Icons.open_in_new_rounded,
                          onTap: () => _urlAc(
                            context,
                            'https://github.com/cyrealtype/Lora-Cyrillic',
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 46,
                          color: AppColors.border,
                        ),
                        _BaglantiSatiri(
                          key: const Key('kaynaklar_font_inter'),
                          icon: Icons.font_download_outlined,
                          baslik: 'Inter',
                          baslikYonu: TextDirection.ltr,
                          altBaslik: 'The Inter Project Authors • SIL OFL 1.1',
                          altBaslikYonu: TextDirection.ltr,
                          trailingIcon: Icons.open_in_new_rounded,
                          onTap: () => _urlAc(context, 'https://github.com/rsms/inter'),
                        ),
                        const Divider(
                          height: 1,
                          indent: 46,
                          color: AppColors.border,
                        ),
                        _BaglantiSatiri(
                          key: const Key('kaynaklar_font_amiri'),
                          icon: Icons.font_download_outlined,
                          baslik: 'Amiri',
                          baslikYonu: TextDirection.ltr,
                          altBaslik: 'The Amiri Project Authors • SIL OFL 1.1',
                          altBaslikYonu: TextDirection.ltr,
                          trailingIcon: Icons.open_in_new_rounded,
                          onTap: () => _urlAc(
                            context,
                            'https://github.com/aliftype/amiri',
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 46,
                          color: AppColors.border,
                        ),
                        _BaglantiSatiri(
                          key: const Key('kaynaklar_font_ofl'),
                          icon: Icons.gavel_rounded,
                          baslik: 'SIL Open Font License 1.1 (OFL-1.1)',
                          baslikYonu: TextDirection.ltr,
                          altBaslik: 'scripts.sil.org/OFL',
                          altBaslikYonu: TextDirection.ltr,
                          trailingIcon: Icons.open_in_new_rounded,
                          onTap: () => _urlAc(context, 'https://scripts.sil.org/OFL'),
                        ),
                      ],
                    ),
                  ),
                  _bolumBasligi(metin.bolumLisanslar),
                  AppCard(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: EdgeInsets.zero,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _BaglantiSatiri(
                          key: const Key(
                            'kaynaklar_acik_kaynak_lisanslari_buton',
                          ),
                          icon: Icons.description_outlined,
                          baslik: ceviri('acik_kaynak_lisanslari'),
                          baslikYonu: metinYonu,
                          altBaslik: metin.acikKaynakAltBaslik,
                          altBaslikYonu: metinYonu,
                          trailingIcon: Icons.chevron_right_rounded,
                          onTap: () => showLicensePage(
                            context: context,
                            applicationName: 'Zikirmatik',
                            applicationVersion: 'v$uygulamaSurum',
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 46,
                          color: AppColors.border,
                        ),
                        _BaglantiSatiri(
                          key: const Key('kaynaklar_kabe_gorsel'),
                          icon: Icons.photo_outlined,
                          baslik: 'Kaaba Photo: Ishan (@seefromthesky)',
                          baslikYonu: TextDirection.ltr,
                          altBaslik: 'Unsplash License • unsplash.com',
                          altBaslikYonu: TextDirection.ltr,
                          trailingIcon: Icons.open_in_new_rounded,
                          onTap: () => _urlAc(
                            context,
                            'https://unsplash.com/photos/kaaba-in-mecca-with-crowd-66Tu10CxYY0',
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 46,
                          color: AppColors.border,
                        ),
                        _BaglantiSatiri(
                          key: const Key('kaynaklar_github_buton'),
                          icon: Icons.code_rounded,
                          baslik: 'GitHub',
                          baslikYonu: TextDirection.ltr,
                          altBaslik: 'github.com/yunsemrd • MIT',
                          altBaslikYonu: TextDirection.ltr,
                          trailingIcon: Icons.open_in_new_rounded,
                          onTap: () => _urlAc(context, 'https://github.com/yunsemrd'),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          metin.telifNotu,
                          textDirection: metinYonu,
                          style: metinTemasi.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Zikirmatik v$uygulamaSurum',
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.center,
                          style: metinTemasi.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _KaynakKarti extends StatelessWidget {
  final String baslik;
  final String aciklama;
  final String? telifNotu;
  final String? urlEtiketi;
  final VoidCallback? onTap;

  const _KaynakKarti({
    super.key,
    required this.baslik,
    required this.aciklama,
    this.telifNotu,
    this.urlEtiketi,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metinTemasi = Theme.of(context).textTheme;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            textDirection: metinYonu,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  baslik,
                  textDirection: metinYonu,
                  style: metinTemasi.titleMedium?.copyWith(
                    color: AppColors.gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.open_in_new_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            aciklama,
            textDirection: metinYonu,
            style: metinTemasi.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
          if (telifNotu != null) ...[
            const SizedBox(height: 8),
            Text(
              telifNotu!,
              textDirection: TextDirection.ltr,
              style: metinTemasi.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ],
          if (urlEtiketi != null) ...[
            const SizedBox(height: 8),
            Text(
              urlEtiketi!,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: metinTemasi.bodySmall?.copyWith(
                color: AppColors.gold,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BaglantiSatiri extends StatelessWidget {
  final IconData icon;
  final String baslik;
  final TextDirection baslikYonu;
  final String altBaslik;
  final TextDirection altBaslikYonu;
  final IconData trailingIcon;
  final VoidCallback onTap;

  const _BaglantiSatiri({
    super.key,
    required this.icon,
    required this.baslik,
    required this.baslikYonu,
    required this.altBaslik,
    required this.altBaslikYonu,
    required this.trailingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metinTemasi = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.gold.withAlpha(12),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 19),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      baslik,
                      textDirection: baslikYonu,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      altBaslik,
                      textDirection: altBaslikYonu,
                      style: metinTemasi.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(trailingIcon, size: 18, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
