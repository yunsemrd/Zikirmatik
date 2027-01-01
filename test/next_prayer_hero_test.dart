import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/widgets/home/next_prayer_hero.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
  });

  group('kalanMetni', () {
    test('saat, dakika ve saniye iki haneli yazılır', () {
      expect(
        kalanMetni(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '01:02:03',
      );
    });

    test('bir saatten az sürede saat alanı gösterilmez', () {
      expect(kalanMetni(const Duration(minutes: 2, seconds: 3)), '02:03');
      expect(kalanMetni(const Duration(seconds: 59)), '00:59');
    });

    test('geçmiş süre sıfıra sabitlenir', () {
      expect(kalanMetni(const Duration(seconds: -5)), '00:00');
      expect(kalanMetni(const Duration(hours: -1)), '00:00');
    });
  });

  testWidgets('kart sonraki vakti ve geri sayımı hatasız kurar', (tester) async {
    final simdi = DateTime(2026, 6, 15, 12, 0);
    final gecmis = simdi.subtract(const Duration(hours: 2));
    final ileri = simdi.add(const Duration(hours: 2));
    String saat(DateTime t) =>
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';

    final vakitler = <String, dynamic>{
      'Fajr': saat(gecmis),
      'Sunrise': saat(gecmis),
      'Dhuhr': saat(gecmis),
      'Asr': saat(gecmis),
      'Maghrib': saat(gecmis),
      'Isha': saat(ileri),
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NextPrayerHero(
            vakitler: vakitler,
            yukleniyor: false,
            hataMesaji: '',
            seciliSehir: 'DÜZCE',
            onRetry: () {},
            onTap: () {},
            simdiGetir: () => simdi,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.textContaining(':'), findsWidgets);
    expect(find.byIcon(Icons.nights_stay_rounded), findsNothing);

    await StorageService.saveRamazanModu(true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NextPrayerHero(
            key: const ValueKey('ramazan_acik'),
            vakitler: vakitler,
            yukleniyor: false,
            hataMesaji: '',
            seciliSehir: 'DÜZCE',
            onRetry: () {},
            onTap: () {},
            simdiGetir: () => simdi,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.nights_stay_rounded), findsOneWidget);

    final ogleVakitleri = <String, dynamic>{
      'Fajr': '00:00',
      'Sunrise': '00:00',
      'Dhuhr': '00:00',
      'Asr': '23:59',
      'Maghrib': '23:59',
      'Isha': '23:59',
    };
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NextPrayerHero(
            key: const ValueKey('ramazan_iftar'),
            vakitler: ogleVakitleri,
            yukleniyor: false,
            hataMesaji: '',
            seciliSehir: 'DÜZCE',
            onRetry: () {},
            onTap: () {},
            simdiGetir: () => simdi,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('İftar'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
