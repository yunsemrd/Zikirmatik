import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/esmaul_husna_page.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_takip_servisi.dart';
import 'package:zikirmatik/kamu_spotu_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/ramazan_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/tesbihat_page.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/app_drawer.dart';
import 'package:zikirmatik/widgets/common/kavram_bilgi_sheet.dart';

Widget _rtlDarApp(Widget child) {
  return MaterialApp(
    key: UniqueKey(),
    theme: AppTheme.dark,
    builder: (context, inner) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          size: const Size(360, 640),
          textScaler: const TextScaler.linear(1.3),
        ),
        child: inner!,
      );
    },
    home: child,
  );
}

List<Map<String, String>> _ornekAylikListe() {
  final bugun = DateTime(2026, 3, 15);
  String iki(int v) => v.toString().padLeft(2, '0');
  return List.generate(30, (i) {
    final gun = bugun.add(Duration(days: i));
    final dk = iki(10 + (i % 40));
    return {
      'tarih': '${iki(gun.day)}.${iki(gun.month)}.${gun.year}',
      'iso': '${gun.year}-${iki(gun.month)}-${iki(gun.day)}',
      'imsak': '05:$dk',
      'gunes': '06:$dk',
      'ogle': '12:$dk',
      'ikindi': '15:$dk',
      'aksam': '18:$dk',
      'yatsi': '19:$dk',
    };
  });
}

Future<void> _hatasizCalistir(
  WidgetTester tester,
  Future<void> Function() islem,
) async {
  final hatalar = <FlutterErrorDetails>[];
  final eskiIsleyici = FlutterError.onError;
  FlutterError.onError = hatalar.add;

  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;

  try {
    await islem();
    expect(hatalar, isEmpty);
    expect(tester.takeException(), isNull);
  } finally {
    FlutterError.onError = eskiIsleyici;
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    KamuSpotuTakipServisi.debugReset();
    PrayerService.debugResetCaches();
    await StorageService.init();
    await KamuSpotuTakipServisi.init();
    LanguageManager.init('ar');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  tearDown(() {
    StorageService.debugReset();
    KamuSpotuTakipServisi.debugReset();
    PrayerService.debugResetCaches();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  group('İkincil özellikler 360x640 1.3x ve RTL (ar) sıfır taşma denetimi', () {
    testWidgets(
      'AppDrawer, EsmaulHusnaPage ve RamazanPage (İmsakiye dahil) taşmasız açılır',
      (tester) async {
        await _hatasizCalistir(tester, () async {
          await tester.pumpWidget(
            _rtlDarApp(
              Scaffold(
                drawer: AppDrawer(
                  seciliSehir: 'İSTANBUL',
                  hicriTarih: '15 رمضان 1447',
                  onSehirSec: () {},
                  onAyarlar: () {},
                  onRamazan: () {},
                ),
                body: const SizedBox.shrink(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
          await tester.pumpAndSettle();
          await tester.drag(
            find
                .descendant(
                  of: find.byType(Drawer),
                  matching: find.byType(Scrollable),
                )
                .first,
            const Offset(0, -350),
          );
          await tester.pumpAndSettle();

          await tester.pumpWidget(_rtlDarApp(const EsmaulHusnaPage()));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Allâh'));
          await tester.pumpAndSettle();
          Navigator.of(tester.element(find.byType(EsmaulHusnaPage))).pop();
          await tester.pumpAndSettle();

          final aylik = _ornekAylikListe();
          await tester.pumpWidget(
            _rtlDarApp(
              RamazanPage(
                sehir: 'MEKKE (MECCA)',
                veriYukleyici: (_) async => aylik,
                baslangicSekme: 1,
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.pumpWidget(
            _rtlDarApp(
              const RamazanPage(
                vakitler: {'Fajr': '05:15', 'Maghrib': '18:25'},
                sehir: 'İSTANBUL',
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
          await tester.pumpAndSettle();
        });
      },
    );

    testWidgets(
      'TesbihatPage 360x640 1.3x RTL taşmasız çalışır',
      (tester) async {
        await _hatasizCalistir(tester, () async {
          await tester.pumpWidget(_rtlDarApp(const TesbihatPage()));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('tesbihat_dokun_butonu')));
          await tester.pump();
        });
      },
    );

    testWidgets(
      'KamuSpotuPage (liste + detay) ve KavramBilgi sheet 360x640 1.3x RTL taşmasız çalışır',
      (tester) async {
        await KamuSpotuTakipServisi.takipBaslat('sigara', gunlukMaliyet: 80);

        await _hatasizCalistir(tester, () async {
          await tester.pumpWidget(_rtlDarApp(const KamuSpotuPage()));
          await tester.pumpAndSettle();

          final sigaraKarti = find.byKey(const Key('kamu_spotu_karti_sigara'));
          final dikeyScrollable = find
              .byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              )
              .last;
          await tester.scrollUntilVisible(
            sigaraKarti,
            200,
            scrollable: dikeyScrollable,
          );
          await tester.ensureVisible(sigaraKarti);
          await tester.pumpAndSettle();
          await tester.tap(sigaraKarti);
          await tester.pumpAndSettle();

          await tester.pumpWidget(
            _rtlDarApp(
              Scaffold(
                body: Builder(
                  builder: (ctx) => Center(
                    child: TextButton(
                      key: const Key('rtl_kavram_ac'),
                      onPressed: () => KavramBilgi.goster(ctx, 'kerahat'),
                      child: const Text('Ac'),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('rtl_kavram_ac')));
          await tester.pumpAndSettle();
          expect(
            find.text(KavramBilgi.icerik('kerahat', 'ar')!.baslik),
            findsOneWidget,
          );
        });
      },
    );
  });
}
