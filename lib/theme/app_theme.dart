import 'package:flutter/material.dart';

class TemaPaleti {
  const TemaPaleti({required this.vurgu, required this.parlak});

  final Color vurgu;
  final Color parlak;
}

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.gold,
    required this.goldBright,
  });

  final Color gold;
  final Color goldBright;

  static const AppThemeColors varsayilan = AppThemeColors(
    gold: Color(0xFFD6B36A),
    goldBright: Color(0xFFE8CE97),
  );

  static AppThemeColors of(BuildContext context) {
    return Theme.of(context).extension<AppThemeColors>() ?? varsayilan;
  }

  @override
  AppThemeColors copyWith({
    Color? gold,
    Color? goldBright,
  }) {
    return AppThemeColors(
      gold: gold ?? this.gold,
      goldBright: goldBright ?? this.goldBright,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      gold: Color.lerp(gold, other.gold, t) ?? gold,
      goldBright: Color.lerp(goldBright, other.goldBright, t) ?? goldBright,
    );
  }
}

class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0B0B0C);
  static const Color backgroundSoft = Color(0xFF101012);
  static const Color surface = Color(0xFF151517);
  static const Color surfaceElevated = Color(0xFF1B1B1E);
  static const Color surfaceHigh = Color(0xFF232327);

  static const String varsayilanTemaRengi = 'altin';

  static const Map<String, TemaPaleti> temaRenkleri = {
    'altin': TemaPaleti(vurgu: Color(0xFFD6B36A), parlak: Color(0xFFE8CE97)),
    'zumrut': TemaPaleti(vurgu: Color(0xFF47B881), parlak: Color(0xFF7AD4A6)),
    'safir': TemaPaleti(vurgu: Color(0xFF5B9BD5), parlak: Color(0xFF8EC0EB)),
    'bakir': TemaPaleti(vurgu: Color(0xFFD98A5C), parlak: Color(0xFFECB08C)),
  };

  static Color _gold = const Color(0xFFD6B36A);
  static Color _goldBright = const Color(0xFFE8CE97);

  static Color get gold => _gold;
  static Color get goldBright => _goldBright;

  static void temaRengiUygula(String anahtar) {
    final palet = temaRenkleri[anahtar] ?? temaRenkleri[varsayilanTemaRengi]!;
    _gold = palet.vurgu;
    _goldBright = palet.parlak;
  }

  static const Color textPrimary = Color(0xFFF2F1EE);
  static const Color textSecondary = Color(0xFFA6A6A6);
  static const Color textMuted = Color(0xFF8E8E8E);

  static const Color border = Color(0x14FFFFFF);
  static const Color borderStrong = Color(0x24FFFFFF);

  static const Color success = Color(0xFF55C58A);
  static const Color error = Color(0xFFE06C75);
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadius {
  AppRadius._();

  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

class AppTheme {
  AppTheme._();

  static const String baslikFontu = 'Lora';

  static const String govdeFontu = 'Inter';

  static const String arapcaFontu = 'Amiri';

  static const List<String> _fontYedegi = [arapcaFontu];

  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: baslikFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 64,
      fontWeight: FontWeight.w600,
      letterSpacing: -2,
      color: AppColors.textPrimary,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    displayMedium: TextStyle(
      fontFamily: baslikFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 40,
      fontWeight: FontWeight.w600,
      letterSpacing: -1,
      color: AppColors.textPrimary,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    headlineLarge: TextStyle(
      fontFamily: baslikFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 28,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.4,
      color: AppColors.textPrimary,
    ),
    headlineMedium: TextStyle(
      fontFamily: baslikFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      color: AppColors.textPrimary,
    ),
    titleLarge: TextStyle(
      fontFamily: baslikFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: baslikFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontFamily: govdeFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 16,
      height: 1.55,
      color: AppColors.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontFamily: govdeFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 14,
      height: 1.5,
      color: AppColors.textSecondary,
    ),
    bodySmall: TextStyle(
      fontFamily: govdeFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 12,
      height: 1.4,
      color: AppColors.textMuted,
    ),
    labelLarge: TextStyle(
      fontFamily: govdeFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    labelMedium: TextStyle(
      fontFamily: govdeFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    ),
    labelSmall: TextStyle(
      fontFamily: govdeFontu,
      fontFamilyFallback: _fontYedegi,
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    ),
  );

  static final Map<String, ThemeData> _temaOnbellegi = {};

  static ThemeData olustur({
    String temaRengi = AppColors.varsayilanTemaRengi,
  }) {
    final anahtar = AppColors.temaRenkleri.containsKey(temaRengi)
        ? temaRengi
        : AppColors.varsayilanTemaRengi;
    final palet = AppColors.temaRenkleri[anahtar]!;
    AppColors.temaRengiUygula(anahtar);
    return _temaOnbellegi.putIfAbsent(anahtar, () => _darkOlustur(palet));
  }

  static ThemeData get dark {
    final palet = TemaPaleti(
      vurgu: AppColors.gold,
      parlak: AppColors.goldBright,
    );
    return _darkOlustur(palet);
  }

  static ThemeData _darkOlustur(TemaPaleti palet) {
    final vurgu = palet.vurgu;
    final parlak = palet.parlak;
    final colorScheme = ColorScheme.dark(
      primary: vurgu,
      onPrimary: AppColors.background,
      primaryContainer: AppColors.surfaceHigh,
      onPrimaryContainer: parlak,
      secondary: AppColors.textSecondary,
      onSecondary: AppColors.background,
      secondaryContainer: AppColors.surfaceHigh,
      onSecondaryContainer: AppColors.textPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.error,
      onError: AppColors.background,
      outline: AppColors.textMuted,
      outlineVariant: AppColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      extensions: [
        AppThemeColors(gold: vurgu, goldBright: parlak),
      ],
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      splashFactory: InkRipple.splashFactory,
      textTheme: _textTheme,
      primaryTextTheme: _textTheme,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: const AppBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.textPrimary, size: 22),
        titleTextStyle: TextStyle(
          fontFamily: govdeFontu,
          fontFamilyFallback: _fontYedegi,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: AppColors.border),
        ),
        titleTextStyle: _textTheme.titleLarge,
        contentTextStyle: _textTheme.bodyMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceElevated,
        contentTextStyle: const TextStyle(
          fontFamily: govdeFontu,
          fontFamilyFallback: _fontYedegi,
          color: AppColors.textPrimary,
          fontSize: 13,
        ),
        actionTextColor: vurgu,
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(color: AppColors.borderStrong),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: vurgu,
          foregroundColor: AppColors.background,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: govdeFontu,
            fontFamilyFallback: _fontYedegi,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: vurgu,
          textStyle: const TextStyle(
            fontFamily: govdeFontu,
            fontFamilyFallback: _fontYedegi,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          highlightColor: vurgu.withAlpha(20),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.surfaceElevated,
        hintStyle: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 14,
        ),
        prefixIconColor: AppColors.textMuted,
        suffixIconColor: AppColors.textMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: vurgu, width: 1.4),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.textSecondary,
        textColor: AppColors.textPrimary,
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
        minLeadingWidth: 24,
        horizontalTitleGap: 12,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: vurgu,
        linearTrackColor: AppColors.border,
        circularTrackColor: AppColors.border,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        textStyle: const TextStyle(
          fontFamily: govdeFontu,
          fontFamilyFallback: _fontYedegi,
          color: AppColors.textPrimary,
          fontSize: 12,
        ),
      ),
      dividerColor: AppColors.border,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
