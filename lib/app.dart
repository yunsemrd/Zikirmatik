import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'languages.dart';
import 'storage_service.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _sistemDiliniAl();
  }

  Future<void> _sistemDiliniAl() async {
    final data = await StorageService.loadAll();
    final String? kaydedilenDil = data['language'] as String?;

    if (kaydedilenDil != null && dunyaDilleriMap.containsKey(kaydedilenDil)) {
      LanguageManager.setLanguage(kaydedilenDil);
    } else {
      final sistemDili =
          WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      if (dilSozlugu.containsKey(sistemDili)) {
        LanguageManager.setLanguage(sistemDili);
      } else {
        LanguageManager.setLanguage("en");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, currentLanguage, _) {
        return MaterialApp(
          title: 'Zikirmatik',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.yellow),
            useMaterial3: true,
          ),
          home: const MyHomePage(title: 'Zikirmatik'),
        );
      },
    );
  }
}
