import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'languages.dart';
import 'theme/app_theme.dart';
import 'widgets/common/app_sheet.dart';

class GorselKartPaylas {
  GorselKartPaylas._();

  static Future<void> goster({
    required BuildContext context,
    required String kategori,
    required String baslik,
    required String metin,
    TextDirection? baslikYonu,
    String? arapca,
    String? kaynak,
  }) {
    return showAppSheet<void>(
      context: context,
      title: _sheetBaslik(),
      heightFactor: 0.84,
      builder: (sheetContext) {
        return _GorselKartSheetIcerigi(
          kategori: kategori,
          baslik: baslik,
          baslikYonu: baslikYonu,
          metin: metin,
          arapca: arapca,
          kaynak: kaynak,
        );
      },
    );
  }

  static String duzMetinOlustur({
    required String baslik,
    required String metin,
    String? arapca,
    String? kaynak,
  }) {
    final satirlar = <String>[
      if (baslik.trim().isNotEmpty) baslik.trim(),
      if (arapca != null && arapca.trim().isNotEmpty) arapca.trim(),
      if (metin.trim().isNotEmpty) metin.trim(),
      if (kaynak != null && kaynak.trim().isNotEmpty) '— ${kaynak.trim()}',
      'Zikirmatik',
    ];
    return satirlar.join('\n');
  }

  static String _sheetBaslik() {
    return switch (LanguageManager.current) {
      'tr' => 'Görsel Kart Paylaş',
      'ar' => 'مشاركة البطاقة',
      'de' => 'Bildkarte teilen',
      'fr' => 'Partager la carte',
      'ru' => 'Поделиться карточкой',
      'az' => 'Şəkilli kartı paylaş',
      'uz' => 'Kartani ulashish',
      'kk' => 'Картаны бөлісу',
      'fa' => 'اشتراک‌گذاری کارت تصویری',
      'ur' => 'تصویری کارڈ شیئر کریں',
      'id' => 'Bagikan Kartu Gambar',
      'ms' => 'Kongsi Kad Gambar',
      'es' => 'Compartir tarjeta',
      'it' => 'Condividi scheda',
      'nl' => 'Kaart delen',
      'bs' => 'Podijeli karticu',
      'sq' => 'Ndaj kartën',
      'en' || _ => 'Share Card',
    };
  }

  static String _pngPaylasEtiket() {
    return switch (LanguageManager.current) {
      'tr' => 'Görsel Olarak Paylaş (PNG)',
      'ar' => 'مشاركة كصورة (PNG)',
      'de' => 'Als Bild teilen (PNG)',
      'fr' => 'Partager en image (PNG)',
      'ru' => 'Поделиться как изображение (PNG)',
      'az' => 'Şəkil kimi paylaş (PNG)',
      'uz' => 'Rasm sifatida ulashish (PNG)',
      'kk' => 'Сурет ретінде бөлісу (PNG)',
      'fa' => 'اشتراک‌گذاری به‌عنوان تصویر (PNG)',
      'ur' => 'بطور تصویر شیئر کریں (PNG)',
      'id' => 'Bagikan sebagai Gambar (PNG)',
      'ms' => 'Kongsi sebagai Imej (PNG)',
      'es' => 'Compartir como imagen (PNG)',
      'it' => 'Condividi come immagine (PNG)',
      'nl' => 'Delen als afbeelding (PNG)',
      'bs' => 'Podijeli kao sliku (PNG)',
      'sq' => 'Ndaj si imazh (PNG)',
      'en' || _ => 'Share as Image (PNG)',
    };
  }

  static String _metinKopyalaEtiket() {
    return switch (LanguageManager.current) {
      'tr' => 'Metin Olarak Kopyala',
      'ar' => 'نسخ كنص',
      'de' => 'Als Text kopieren',
      'fr' => 'Copier en texte',
      'ru' => 'Копировать как текст',
      'az' => 'Mətn kimi kopyala',
      'uz' => 'Matn sifatida nusxalash',
      'kk' => 'Мәтін ретінде көшіру',
      'fa' => 'کپی به‌عنوان متن',
      'ur' => 'بطور متن کاپی کریں',
      'id' => 'Salin sebagai Teks',
      'ms' => 'Salin sebagai Teks',
      'es' => 'Copiar como texto',
      'it' => 'Copia come testo',
      'nl' => 'Kopiëren als tekst',
      'bs' => 'Kopiraj kao tekst',
      'sq' => 'Kopjo si tekst',
      'en' || _ => 'Copy as Text',
    };
  }

  static String _kopyalamaHataMesaji() {
    return switch (LanguageManager.current) {
      'tr' => 'Metin kopyalanamadı.',
      'ar' => 'تعذّر نسخ النص.',
      'de' => 'Text konnte nicht kopiert werden.',
      'fr' => 'Impossible de copier le texte.',
      'ru' => 'Не удалось скопировать текст.',
      'az' => 'Mətn kopyalana bilmədi.',
      'uz' => 'Matnni nusxalab bo‘lmadi.',
      'kk' => 'Мәтінді көшіру мүмкін болмады.',
      'fa' => 'کپی متن ممکن نشد.',
      'ur' => 'متن کاپی نہیں ہو سکا۔',
      'id' => 'Tidak dapat menyalin teks.',
      'ms' => 'Tidak dapat menyalin teks.',
      'es' => 'No se pudo copiar el texto.',
      'it' => 'Impossibile copiare il testo.',
      'nl' => 'Tekst kon niet worden gekopieerd.',
      'bs' => 'Tekst nije moguće kopirati.',
      'sq' => 'Teksti nuk u kopjua dot.',
      'en' || _ => 'Could not copy text.',
    };
  }

  static String _paylasimHataMesaji() {
    return switch (LanguageManager.current) {
      'tr' => 'Görsel paylaşımı şu an başlatılamadı.',
      'ar' => 'تعذّرت مشاركة الصورة حالياً.',
      'de' => 'Das Bild kann derzeit nicht geteilt werden.',
      'fr' => "Impossible de partager l'image pour le moment.",
      'ru' => 'Не удалось поделиться изображением прямо сейчас.',
      'az' => 'Şəkil paylaşımı hazırda başladılmadı.',
      'uz' => 'Hozircha rasmni ulashib bo‘lmadi.',
      'kk' => 'Қазір суретті бөлісу мүмкін болмады.',
      'fa' => 'در حال حاضر اشتراک‌گذاری تصویر ممکن نیست.',
      'ur' => 'اس وقت تصویر شیئر نہیں کی جا سکی۔',
      'id' => 'Tidak dapat membagikan gambar saat ini.',
      'ms' => 'Tidak dapat berkongsi imej buat masa ini.',
      'es' => 'No se pudo compartir la imagen en este momento.',
      'it' => 'Impossibile condividere l’immagine al momento.',
      'nl' => 'Afbeelding kon nu niet worden gedeeld.',
      'bs' => 'Trenutno nije moguće podijeliti sliku.',
      'sq' => 'Imazhi nuk u nda dot tani.',
      'en' || _ => 'Could not share image right now.',
    };
  }
}

class GorselPaylasimKarti extends StatelessWidget {
  static final RegExp _rtlKarakterDeseni =
      RegExp(r'[\u0590-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]');

  final String kategori;
  final String baslik;
  final TextDirection? baslikYonu;
  final String metin;
  final String? arapca;
  final String? kaynak;

  const GorselPaylasimKarti({
    super.key,
    required this.kategori,
    required this.baslik,
    this.baslikYonu,
    required this.metin,
    this.arapca,
    this.kaynak,
  });

  TextDirection _baslikYonuBelirle(String temizBaslik) {
    if (baslikYonu != null) return baslikYonu!;
    if (metinYonu == TextDirection.rtl &&
        !_rtlKarakterDeseni.hasMatch(temizBaslik)) {
      return TextDirection.ltr;
    }
    return metinYonu;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, _, _) {
        final gold = AppColors.gold;
        final goldBright = AppColors.goldBright;
        final temizArapca = arapca?.trim() ?? '';
        final temizKaynak = kaynak?.trim() ?? '';
        final temizBaslik = baslik.trim();

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.background,
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                AppColors.surfaceElevated,
                AppColors.background,
                AppColors.background,
              ],
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: gold.withAlpha(190),
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: gold.withAlpha(24),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          padding: const EdgeInsets.all(10),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: gold.withAlpha(65),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (kategori.trim().isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: gold.withAlpha(24),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: gold.withAlpha(110)),
                    ),
                    child: Text(
                      kategori.trim(),
                      textDirection: metinYonu,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: goldBright,
                      ),
                    ),
                  ),
                if (temizBaslik.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    temizBaslik,
                    textDirection: _baslikYonuBelirle(temizBaslik),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
                if (temizArapca.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    temizArapca,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                      color: goldBright,
                    ),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          color: gold.withAlpha(55),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 14,
                          color: gold.withAlpha(190),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: gold.withAlpha(55),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  metin,
                  textDirection: metinYonu,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15.5,
                    height: 1.7,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (temizKaynak.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    temizKaynak,
                    textDirection: metinYonu,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: gold,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  height: 1,
                  width: 80,
                  color: gold.withAlpha(50),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.nights_stay_outlined,
                      size: 14,
                      color: gold.withAlpha(200),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Zikirmatik',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: gold.withAlpha(215),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GorselKartSheetIcerigi extends StatefulWidget {
  final String kategori;
  final String baslik;
  final TextDirection? baslikYonu;
  final String metin;
  final String? arapca;
  final String? kaynak;

  const _GorselKartSheetIcerigi({
    required this.kategori,
    required this.baslik,
    this.baslikYonu,
    required this.metin,
    this.arapca,
    this.kaynak,
  });

  @override
  State<_GorselKartSheetIcerigi> createState() =>
      _GorselKartSheetIcerigiState();
}

class _GorselKartSheetIcerigiState extends State<_GorselKartSheetIcerigi> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _paylasiliyor = false;
  String? _durumMesaji;
  bool _durumHata = false;
  Timer? _durumTimer;

  @override
  void dispose() {
    _durumTimer?.cancel();
    super.dispose();
  }

  void _mesajGoster(String mesaj, {bool hata = false}) {
    if (!mounted) return;
    _durumTimer?.cancel();
    setState(() {
      _durumMesaji = mesaj;
      _durumHata = hata;
    });
    _durumTimer = Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      setState(() {
        _durumMesaji = null;
        _durumHata = false;
      });
    });
  }

  static const double _hedefPixelRatio = 2.5;
  static const double _maksimumGorselBoyut = 4096;
  static const double _maksimumGorselPiksel = 12000000;

  double _gorselPixelRatioHesapla(Size boyut) {
    if (!boyut.width.isFinite ||
        !boyut.height.isFinite ||
        boyut.width <= 0 ||
        boyut.height <= 0) {
      return _hedefPixelRatio;
    }
    var oran = _hedefPixelRatio;
    final uzunKenar = math.max(boyut.width, boyut.height);
    if (uzunKenar * oran > _maksimumGorselBoyut) {
      oran = _maksimumGorselBoyut / uzunKenar;
    }
    final toplamPiksel = boyut.width * boyut.height * oran * oran;
    if (toplamPiksel > _maksimumGorselPiksel) {
      oran *= math.sqrt(_maksimumGorselPiksel / toplamPiksel);
    }
    return oran.clamp(0.05, _hedefPixelRatio);
  }

  Future<void> _pngPaylas() async {
    if (_paylasiliyor) return;
    _durumTimer?.cancel();
    setState(() {
      _paylasiliyor = true;
      _durumMesaji = null;
      _durumHata = false;
    });
    try {
      RenderObject? renderObj = _boundaryKey.currentContext?.findRenderObject();
      if (renderObj is! RenderRepaintBoundary) {
        _mesajGoster(GorselKartPaylas._paylasimHataMesaji(), hata: true);
        return;
      }

      RenderRepaintBoundary sinir = renderObj;
      for (var deneme = 0; deneme < 3; deneme++) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;
        renderObj = _boundaryKey.currentContext?.findRenderObject();
        if (renderObj is! RenderRepaintBoundary) {
          _mesajGoster(GorselKartPaylas._paylasimHataMesaji(), hata: true);
          return;
        }
        sinir = renderObj;
        if (!sinir.debugNeedsPaint) break;
      }

      final paylasimKutusu = context.findRenderObject();
      final paylasimKonumu = paylasimKutusu is RenderBox &&
              paylasimKutusu.hasSize
          ? paylasimKutusu.localToGlobal(Offset.zero) & paylasimKutusu.size
          : null;
      final pixelRatio = _gorselPixelRatioHesapla(sinir.size);
      final ui.Image image = await sinir.toImage(pixelRatio: pixelRatio);
      ByteData? byteData;
      try {
        byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose();
      }

      if (byteData == null) {
        _mesajGoster(GorselKartPaylas._paylasimHataMesaji(), hata: true);
        return;
      }

      final pngBytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
      final paylasimMetni = GorselKartPaylas.duzMetinOlustur(
        baslik: widget.baslik,
        metin: widget.metin,
        arapca: widget.arapca,
        kaynak: widget.kaynak,
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              pngBytes,
              mimeType: 'image/png',
              name: 'zikirmatik_kart.png',
            ),
          ],
          text: paylasimMetni,
          sharePositionOrigin: paylasimKonumu,
        ),
      );
    } catch (e) {
      debugPrint('Görsel kart paylaşım hatası: $e');
      _mesajGoster(GorselKartPaylas._paylasimHataMesaji(), hata: true);
    } finally {
      if (mounted) {
        setState(() => _paylasiliyor = false);
      }
    }
  }

  Future<void> _metinKopyala() async {
    final metin = GorselKartPaylas.duzMetinOlustur(
      baslik: widget.baslik,
      metin: widget.metin,
      arapca: widget.arapca,
      kaynak: widget.kaynak,
    );
    try {
      await Clipboard.setData(ClipboardData(text: metin));
      _mesajGoster(ceviri('kopyalandi'));
    } catch (e) {
      debugPrint('Metin kopyalama hatası: $e');
      _mesajGoster(GorselKartPaylas._kopyalamaHataMesaji(), hata: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, _, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final kartBolumu = Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: RepaintBoundary(
                key: _boundaryKey,
                child: GorselPaylasimKarti(
                  kategori: widget.kategori,
                  baslik: widget.baslik,
                  baslikYonu: widget.baslikYonu,
                  metin: widget.metin,
                  arapca: widget.arapca,
                  kaynak: widget.kaynak,
                ),
              ),
            );
            final aksiyonBolumu = Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_durumMesaji != null) ...[
                    Container(
                      key: const Key('gorsel_kart_durum_mesaji'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: (_durumHata
                                ? AppColors.error
                                : AppColors.success)
                            .withAlpha(28),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: (_durumHata
                                  ? AppColors.error
                                  : AppColors.success)
                              .withAlpha(110),
                        ),
                      ),
                      child: Row(
                        textDirection: metinYonu,
                        children: [
                          Icon(
                            _durumHata
                                ? Icons.error_outline_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 16,
                            color: _durumHata
                                ? AppColors.error
                                : AppColors.success,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _durumMesaji!,
                              textDirection: metinYonu,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  FilledButton.icon(
                    key: const Key('gorsel_kart_png_paylas_buton'),
                    onPressed: _paylasiliyor ? null : _pngPaylas,
                    icon: _paylasiliyor
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.background,
                            ),
                          )
                        : const Icon(Icons.image_outlined, size: 19),
                    label: Text(
                      GorselKartPaylas._pngPaylasEtiket(),
                      textDirection: metinYonu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    key: const Key('gorsel_kart_kopyala_buton'),
                    onPressed: _metinKopyala,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderStrong),
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    icon: const Icon(Icons.copy_all_rounded, size: 18),
                    label: Text(
                      GorselKartPaylas._metinKopyalaEtiket(),
                      textDirection: metinYonu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
            if (constraints.maxHeight.isFinite && constraints.maxHeight < 360) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [kartBolumu, aksiyonBolumu],
                ),
              );
            }
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(child: kartBolumu),
                ),
                aksiyonBolumu,
              ],
            );
          },
        );
      },
    );
  }
}
