import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'home_screen.dart';
import 'languages.dart';
import 'storage_service.dart';
import 'theme/app_theme.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

final List<Locale> desteklenenLokaller = dunyaDilleriMap.keys
    .map((kod) => Locale(kod))
    .where(GlobalMaterialLocalizations.delegate.isSupported)
    .toList(growable: false);

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  static final Listenable _appListenable = Listenable.merge([
    LanguageManager.activeLanguage,
    StorageService.temaRengiNotifier,
  ]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _sistemDiliniGuncelle([List<Locale>? locales]) {
    final kayitliDil = StorageService.hazir
        ? StorageService.loadAllSync()['language'] as String?
        : null;
    if (kayitliDil != null && kayitliDil.trim().isNotEmpty) {
      return;
    }

    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final hasLocales = locales != null && locales.isNotEmpty;
    LanguageManager.sistemDiliniEsitle(
      kayitliDil: kayitliDil,
      sistemLocale: hasLocales ? locales.first : dispatcher.locale,
      sistemLokalleri: hasLocales ? locales : dispatcher.locales,
    );
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    _sistemDiliniGuncelle(locales);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _sistemDiliniGuncelle();
    }
  }

  Locale _flutterLokali(String kod) {
    final locale = Locale(kod);
    return GlobalMaterialLocalizations.delegate.isSupported(locale)
        ? locale
        : const Locale('en');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appListenable,
      builder: (context, _) {
        final currentLanguage = LanguageManager.activeLanguage.value;
        final tema = AppTheme.olustur(
          temaRengi: StorageService.temaRengiNotifier.value,
        );
        return MaterialApp(
          title: 'Zikirmatik',
          debugShowCheckedModeBanner: false,
          navigatorKey: appNavigatorKey,
          scaffoldMessengerKey: appMessengerKey,
          locale: _flutterLokali(currentLanguage),
          supportedLocales: desteklenenLokaller,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: tema,
          darkTheme: tema,
          themeMode: ThemeMode.dark,
          themeAnimationDuration: const Duration(milliseconds: 220),
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarIconBrightness: Brightness.light,
              systemNavigationBarContrastEnforced: false,
            ),
            child: Directionality(
              textDirection: metinYonu,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
          home: const MyHomePage(title: 'Zikirmatik'),
        );
      },
    );
  }
}
