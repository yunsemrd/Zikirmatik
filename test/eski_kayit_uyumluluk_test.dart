import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/esmaul_husna_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage/esma_favori_depolama.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  tearDown(() {
    StorageService.debugReset();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  test('Legacy zikir kaydi kurtarma ve yeni sayac yazma eski veriyi korur',
      () async {
    SharedPreferences.setMockInitialValues({
      'Zikir Sayisi': 47,
      'zikir tipi': 'elhamdulillah',
    });

    await StorageService.init();

    final tumu = StorageService.loadAllSync();
    expect(tumu['counter'], 47);
    expect(tumu['zikir'], 'elhamdulillah');
    expect(tumu['city'], StorageService.varsayilanSehir);
    expect(tumu['language'], isNull);

    expect(StorageService.zikirSayaclariSync(), {'elhamdulillah': 47});
    expect(StorageService.zikirSayaciFor('elhamdulillah'), 47);
    expect(StorageService.zikirSayaciFor('subhanallah'), 0);
    expect(StorageService.toplamZikir(), 47);

    await StorageService.saveZikirSayaci('subhanallah', 12);

    expect(StorageService.zikirSayaciFor('elhamdulillah'), 47);
    expect(StorageService.zikirSayaciFor('subhanallah'), 12);
    expect(StorageService.zikirSayaclariSync(), {
      'elhamdulillah': 47,
      'subhanallah': 12,
    });

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('Zikir Sayisi'), 47);
    expect(jsonDecode(prefs.getString('zikir_sayaclari')!), {
      'elhamdulillah': 47,
      'subhanallah': 12,
    });
  });

  test('Coklu zikir haritasi ve toplam_zikir okuma ve yazma uyumlu calisir',
      () async {
    SharedPreferences.setMockInitialValues({
      'zikir tipi': 'subhanallah',
      'Zikir Sayisi': 33,
      'zikir_sayaclari': jsonEncode({
        'subhanallah': 33,
        'elhamdulillah': 99,
        'allahu_ekber': 15,
      }),
      'toplam_zikir': 147,
    });

    await StorageService.init();

    expect(StorageService.zikirSayaclariSync(), {
      'subhanallah': 33,
      'elhamdulillah': 99,
      'allahu_ekber': 15,
    });
    expect(StorageService.zikirSayaciFor('subhanallah'), 33);
    expect(StorageService.zikirSayaciFor('elhamdulillah'), 99);
    expect(StorageService.zikirSayaciFor('allahu_ekber'), 15);
    expect(StorageService.toplamZikir(), 147);

    await StorageService.saveZikirDurumu(
      aktifZikir: 'allahu_ekber',
      sayaclar: {
        'subhanallah': 33,
        'elhamdulillah': 99,
        'allahu_ekber': 20,
      },
      toplamZikir: 152,
    );

    expect(StorageService.loadAllSync()['zikir'], 'allahu_ekber');
    expect(StorageService.loadAllSync()['counter'], 20);
    expect(StorageService.toplamZikir(), 152);
    expect(StorageService.zikirSayaciFor('allahu_ekber'), 20);

    await StorageService.saveToplamZikir(200);
    expect(StorageService.toplamZikir(), 200);
  });

  test('Tesbihat oturumu gecerli ve suresi dolmus kayitlari dogru okur',
      () async {
    final simdi = DateTime(2026, 12, 26, 14, 0);
    final gecerliZaman =
        simdi.subtract(const Duration(minutes: 15)).millisecondsSinceEpoch;

    SharedPreferences.setMockInitialValues({
      'tesbihat_durum': jsonEncode({
        'adim': 2,
        'sayaclar': [1, 33, 10, 0, 0, 0, 0],
        'zaman': gecerliZaman,
      }),
    });

    await StorageService.init();

    final gecerli = StorageService.tesbihatDurumuSync(simdi: simdi);
    expect(gecerli, isNotNull);
    expect(gecerli!.adimIndex, 2);
    expect(gecerli.sayaclar, [1, 33, 10, 0, 0, 0, 0]);
    expect(gecerli.zamanMs, gecerliZaman);

    StorageService.debugReset();
    final suresiDolmusZaman =
        simdi.subtract(const Duration(minutes: 31)).millisecondsSinceEpoch;
    SharedPreferences.setMockInitialValues({
      'tesbihat_durum': jsonEncode({
        'adim': 2,
        'sayaclar': [1, 33, 10, 0, 0, 0, 0],
        'zaman': suresiDolmusZaman,
      }),
    });

    await StorageService.init();
    expect(StorageService.tesbihatDurumuSync(simdi: simdi), isNull);

    await StorageService.saveTesbihatDurumu(
      adimIndex: 3,
      sayaclar: [1, 33, 33, 5, 0, 0, 0],
      simdi: simdi,
    );
    final kaydedilen = StorageService.tesbihatDurumuSync(
      simdi: simdi.add(const Duration(minutes: 5)),
    );
    expect(kaydedilen?.adimIndex, 3);
    expect(kaydedilen?.sayaclar, [1, 33, 33, 5, 0, 0, 0]);

    await StorageService.clearTesbihatDurumu();
    expect(StorageService.tesbihatDurumuSync(simdi: simdi), isNull);
  });

  test('Konum, dil, gorunum ve genel ayarlar eksiksiz okunur ve yazilir',
      () async {
    SharedPreferences.setMockInitialValues({
      'secili sehir': 'ANKARA',
      'sehir_son_ulke': 'Türkiye',
      'uygulama_dili': 'en',
      'tema_rengi': 'zumrut',
      'zikir_titrexim': false,
      'zikir_sifirlama_onayi': false,
      'izin_istendi': true,
      'izin_uyarisi_gosterildi': true,
    });

    await StorageService.init();

    final tumu = StorageService.loadAllSync();
    expect(tumu['city'], 'ANKARA');
    expect(tumu['language'], 'en');
    expect(StorageService.sehirSonUlke(), 'Türkiye');
    expect(StorageService.temaRengi(), 'zumrut');
    expect(StorageService.temaRengiNotifier.value, 'zumrut');
    expect(AppColors.gold, AppColors.temaRenkleri['zumrut']!.vurgu);
    expect(StorageService.titreximAcik(), isFalse);
    expect(StorageService.sifirlamaOnayi(), isFalse);
    expect(StorageService.flag('izin_istendi'), isTrue);
    expect(StorageService.flag('izin_uyarisi_gosterildi'), isTrue);

    await StorageService.saveCity('İZMİR');
    await StorageService.saveSehirSonUlke('Almanya');
    await StorageService.saveLanguage('de');
    await StorageService.saveTemaRengi('safir');
    await StorageService.saveTitreximAcik(true);
    await StorageService.saveSifirlamaOnayi(true);
    await StorageService.setFlag('izin_istendi', false);

    expect(StorageService.loadAllSync()['city'], 'İZMİR');
    expect(StorageService.loadAllSync()['language'], 'de');
    expect(StorageService.sehirSonUlke(), 'Almanya');
    expect(StorageService.temaRengi(), 'safir');
    expect(StorageService.temaRengiNotifier.value, 'safir');
    expect(StorageService.titreximAcik(), isTrue);
    expect(StorageService.sifirlamaOnayi(), isTrue);
    expect(StorageService.flag('izin_istendi'), isFalse);
  });

  test('Bildirim ayarlari eksiksiz okunur ve guncellenir', () async {
    SharedPreferences.setMockInitialValues({
      'ayar_sadelestirme_v1': true,
      'ayar_sadelestirme_v2': true,
      'ayar_sadelestirme_v3': true,
      'ayar_sadelestirme_v4': true,
      'ayar_sadelestirme_v5': true,
      'ayar_sadelestirme_v6': true,
      'ayar_sadelestirme_v7': true,
      'kapali_vakitler': ['0', '3', '5'],
      'sessiz_saatler': true,
      'sessiz_baslangic': 1350,
      'sessiz_bitis': 390,
      'vakit_hatirlatma_dk': 20,
      'bugun_sessiz_vakitler': ['2026-12-26:1', '2026-12-26:4'],
      'vakit_hatirlatmalari': ['0:15', '2:30'],
      'cuma_bildirimi': false,
    });

    await StorageService.init();

    expect(StorageService.kapaliVakitlerSync(), {0, 3, 5});
    expect(StorageService.sessizSaatlerAcik(), isTrue);
    expect(StorageService.sessizBaslangicDakika(), 1350);
    expect(StorageService.sessizBitisDakika(), 390);
    expect(StorageService.vakitHatirlatmaDakika(), 20);
    expect(
      StorageService.bugunSessizVakitler(gunIso: '2026-12-26'),
      {1, 4},
    );
    expect(StorageService.vakitHatirlatmalariSync(), {0: 15, 2: 30});
    expect(StorageService.vakitHatirlatmaDakikaFor(0), 15);
    expect(StorageService.vakitHatirlatmaDakikaFor(1), 20);
    expect(StorageService.cumaBildirimi(), isFalse);

    await StorageService.saveKapaliVakitler({1, 4});
    await StorageService.saveSessizSaatler(false);
    await StorageService.saveSessizAraligi(1400, 420);
    await StorageService.saveVakitHatirlatmaDakika(25);
    await StorageService.vakitSessizeAl(2, gunIso: '2026-12-26');
    await StorageService.saveVakitHatirlatmaFor(1, 35);
    await StorageService.saveCumaBildirimi(true);

    expect(StorageService.kapaliVakitlerSync(), {1, 4});
    expect(StorageService.sessizSaatlerAcik(), isFalse);
    expect(StorageService.sessizBaslangicDakika(), 1400);
    expect(StorageService.sessizBitisDakika(), 420);
    expect(StorageService.vakitHatirlatmaDakika(), 25);
    expect(
      StorageService.bugunSessizVakitler(gunIso: '2026-12-26'),
      {1, 2, 4},
    );
    expect(StorageService.vakitHatirlatmaDakikaFor(1), 35);
    expect(StorageService.cumaBildirimi(), isTrue);

    await StorageService.vakitHatirlatmalariniTemizle();
    expect(StorageService.vakitHatirlatmalariSync(), isEmpty);
  });

  test('Kuran PDF kayitlari uc surum icin birbirinden bagimsiz okunur ve yazilir',
      () async {
    SharedPreferences.setMockInitialValues({
      'kuran_son_sayfa': 123,
      'ingilizce_kuran_son_sayfa': 45,
      'arapca_kuran_son_sayfa': 589,
      'kuran_yer_imleri': ['12', '240'],
      'ingilizce_kuran_yer_imleri': ['5', '45'],
      'arapca_kuran_yer_imleri': ['100', '300'],
    });

    await StorageService.init();

    expect(await StorageService.loadKuranSayfa(), 123);
    expect(await StorageService.loadIngilizceKuranSayfa(), 45);
    expect(await StorageService.loadArapcaKuranSayfa(), 589);

    expect(StorageService.kuranYerImleriSync(), [12, 240]);
    expect(StorageService.ingilizceKuranYerImleriSync(), [5, 45]);
    expect(StorageService.arapcaKuranYerImleriSync(), [100, 300]);

    await StorageService.saveKuranSayfa(150);
    await StorageService.saveIngilizceKuranSayfa(60);
    await StorageService.saveArapcaKuranSayfa(600);
    expect(await StorageService.kuranYerImiDegistir(77), isTrue);
    expect(await StorageService.ingilizceKuranYerImiDegistir(5), isFalse);
    await StorageService.saveArapcaKuranYerImleri([500, 200]);

    expect(await StorageService.loadKuranSayfa(), 150);
    expect(await StorageService.loadIngilizceKuranSayfa(), 60);
    expect(await StorageService.loadArapcaKuranSayfa(), 600);
    expect(StorageService.kuranYerImleriSync(), [12, 77, 240]);
    expect(StorageService.ingilizceKuranYerImleriSync(), [45]);
    expect(StorageService.arapcaKuranYerImleriSync(), [200, 500]);
  });

  test('Ramazan ve Hicri kayitlari 4 ve 5 parcali formatlari dogru okur',
      () async {
    SharedPreferences.setMockInitialValues({
      'ayar_sadelestirme_v1': true,
      'ayar_sadelestirme_v2': true,
      'ayar_sadelestirme_v3': true,
      'ayar_sadelestirme_v4': true,
      'ayar_sadelestirme_v5': true,
      'ayar_sadelestirme_v6': true,
      'ayar_sadelestirme_v7': true,
      'ramazan_modu': true,
      'ramazan_sahur_alarmi': true,
      'ramazan_oruc_gunleri': ['2026-03-01', '2026-03-02'],
      'hicri_kaydirma': -1,
      'resmi_hicri_tarih': '2026-03-01|1|9|1447',
    });

    await StorageService.init();

    expect(StorageService.ramazanModu(), isTrue);
    expect(StorageService.sahurAlarmi(), isTrue);
    expect(StorageService.orucGunleriSync(), {'2026-03-01', '2026-03-02'});
    expect(StorageService.hicriKaydirma(), -1);

    final dortParcali = StorageService.resmiHicri();
    expect(dortParcali, isNotNull);
    expect(dortParcali!.iso, '2026-03-01');
    expect(dortParcali.gun, 1);
    expect(dortParcali.ay, 9);
    expect(dortParcali.yil, 1447);
    expect(dortParcali.sehir, isNull);

    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({
      'resmi_hicri_tarih': '2026-03-02|2|9|1447|İSTANBUL',
    });

    await StorageService.init();

    final besParcali = StorageService.resmiHicri();
    expect(besParcali, isNotNull);
    expect(besParcali!.iso, '2026-03-02');
    expect(besParcali.gun, 2);
    expect(besParcali.ay, 9);
    expect(besParcali.yil, 1447);
    expect(besParcali.sehir, 'İSTANBUL');

    await StorageService.saveRamazanModu(false);
    await StorageService.saveSahurAlarmi(false);
    await StorageService.orucDurumuDegistir(DateTime(2026, 3, 3));
    await StorageService.saveHicriKaydirma(2);
    await StorageService.saveResmiHicri(
      iso: '2026-03-03',
      gun: 3,
      ay: 9,
      yil: 1447,
      sehir: 'ANKARA',
    );

    expect(StorageService.ramazanModu(), isFalse);
    expect(StorageService.sahurAlarmi(), isFalse);
    expect(StorageService.orucGunleriSync(), {'2026-03-03'});
    expect(StorageService.hicriKaydirma(), 2);
    expect(StorageService.resmiHicri()?.sehir, 'ANKARA');
  });

  test('Migrasyon v1-v7 eski anahtarlari temizlerken gercek kullanici kayitlarini silmez',
      () async {
    SharedPreferences.setMockInitialValues({
      'yazi_tipi': 'serif',
      'zikir_gunluk_hedef': 99,
      'hatim_okunan_cuzler': ['1'],
      'dua_favorileri': ['2'],
      'gizli_bolumler': ['kerahat_ozeti'],
      'hesaplama_yontemi': 13,
      'son_bildirim_imzasi': 'eski_imza',
      'Zikir Sayisi': 88,
      'zikir tipi': 'subhanallah',
      'zikir_sayaclari': jsonEncode({'subhanallah': 88, 'elhamdulillah': 12}),
      'toplam_zikir': 100,
      'secili sehir': 'BURSA',
      'uygulama_dili': 'tr',
      'tema_rengi': 'bakir',
      'kuran_son_sayfa': 77,
      'ingilizce_kuran_son_sayfa': 33,
      'arapca_kuran_son_sayfa': 210,
      'kuran_yer_imleri': ['77'],
      'ingilizce_kuran_yer_imleri': ['33'],
      'arapca_kuran_yer_imleri': ['210'],
      'ramazan_modu': true,
      'ramazan_sahur_alarmi': true,
      'ramazan_oruc_gunleri': ['2026-03-05'],
      'favori_esmalar': ['1', '33', '99'],
      'kapali_vakitler': ['2'],
      'sessiz_saatler': true,
      'sessiz_baslangic': 1380,
      'sessiz_bitis': 360,
      'vakit_hatirlatma_dk': 15,
      'bugun_sessiz_vakitler': ['2026-12-26:0'],
      'resmi_hicri_tarih': '2026-03-05|5|9|1447|BURSA',
      'izin_istendi': true,
      'izin_uyarisi_gosterildi': true,
    });

    await StorageService.init();

    final prefs = await SharedPreferences.getInstance();
    for (var i = 1; i <= 7; i++) {
      expect(prefs.getBool('ayar_sadelestirme_v$i'), isTrue);
    }

    expect(prefs.containsKey('yazi_tipi'), isFalse);
    expect(prefs.containsKey('zikir_gunluk_hedef'), isFalse);
    expect(prefs.containsKey('hatim_okunan_cuzler'), isFalse);
    expect(prefs.containsKey('dua_favorileri'), isFalse);
    expect(prefs.containsKey('gizli_bolumler'), isFalse);
    expect(prefs.containsKey('hesaplama_yontemi'), isFalse);
    expect(prefs.containsKey('son_bildirim_imzasi'), isFalse);

    expect(prefs.getInt('Zikir Sayisi'), 88);
    expect(StorageService.zikirSayaclariSync(), {
      'subhanallah': 88,
      'elhamdulillah': 12,
    });
    expect(StorageService.toplamZikir(), 100);
    expect(StorageService.loadAllSync()['city'], 'BURSA');
    expect(StorageService.temaRengi(), 'bakir');
    expect(await StorageService.loadKuranSayfa(), 77);
    expect(await StorageService.loadIngilizceKuranSayfa(), 33);
    expect(await StorageService.loadArapcaKuranSayfa(), 210);
    expect(StorageService.kuranYerImleriSync(), [77]);
    expect(StorageService.ingilizceKuranYerImleriSync(), [33]);
    expect(StorageService.arapcaKuranYerImleriSync(), [210]);
    expect(StorageService.ramazanModu(), isTrue);
    expect(StorageService.sahurAlarmi(), isTrue);
    expect(StorageService.orucGunleriSync(), {'2026-03-05'});
    expect(prefs.getStringList('favori_esmalar'), ['1', '33', '99']);
    expect(StorageService.kapaliVakitlerSync(), {2});
    expect(StorageService.sessizSaatlerAcik(), isTrue);
    expect(StorageService.vakitHatirlatmaDakika(), 15);
    expect(StorageService.resmiHicri()?.sehir, 'BURSA');
    expect(StorageService.flag('izin_istendi'), isTrue);
    expect(StorageService.flag('izin_uyarisi_gosterildi'), isTrue);
  });

  test('StorageService.reload diskte degisen veriyi tum alt alanlara yansitir',
      () async {
    SharedPreferences.setMockInitialValues({
      'Zikir Sayisi': 5,
      'zikir tipi': 'subhanallah',
      'zikir_sayaclari': jsonEncode({'subhanallah': 5}),
      'toplam_zikir': 5,
      'kapali_vakitler': ['0'],
      'tema_rengi': 'altin',
      'ramazan_modu': false,
      'kuran_yer_imleri': ['10'],
    });

    await StorageService.init();
    expect(StorageService.zikirSayaciFor('subhanallah'), 5);
    expect(StorageService.kapaliVakitlerSync(), {0});
    expect(StorageService.temaRengi(), 'altin');
    expect(StorageService.ramazanModu(), isFalse);
    expect(StorageService.kuranYerImleriSync(), [10]);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('Zikir Sayisi', 42);
    await prefs.setString(
      'zikir_sayaclari',
      jsonEncode({'subhanallah': 42, 'elhamdulillah': 8}),
    );
    await prefs.setInt('toplam_zikir', 50);
    await prefs.setStringList('kapali_vakitler', ['1', '4']);
    await prefs.setString('tema_rengi', 'zumrut');
    await prefs.setBool('ramazan_modu', true);
    await prefs.setStringList('kuran_yer_imleri', ['10', '99']);
    await prefs.setInt('kuran_son_sayfa', 255);

    await StorageService.reload();

    expect(StorageService.zikirSayaciFor('subhanallah'), 42);
    expect(StorageService.zikirSayaciFor('elhamdulillah'), 8);
    expect(StorageService.toplamZikir(), 50);
    expect(StorageService.kapaliVakitlerSync(), {1, 4});
    expect(StorageService.temaRengi(), 'zumrut');
    expect(StorageService.temaRengiNotifier.value, 'zumrut');
    expect(AppColors.gold, AppColors.temaRenkleri['zumrut']!.vurgu);
    expect(StorageService.ramazanModu(), isTrue);
    expect(StorageService.kuranYerImleriSync(), [10, 99]);
    expect(await StorageService.loadKuranSayfa(), 255);
  });

  testWidgets(
      'Esma favorileri diskten eksiksiz okunur ve sirali string listesi olarak yazilir',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      favoriEsmalarKey: ['1', '33', '99'],
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const EsmaulHusnaPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favoriler'));
    await tester.pumpAndSettle();

    expect(find.text('3 / 99'), findsOneWidget);
    expect(find.text('Allâh'), findsOneWidget);
    expect(find.text('El-Halîm'), findsOneWidget);

    await tester.tap(find.text('Tümü'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.star_rounded).first);
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(favoriEsmalarKey), ['33', '99']);

    await tester.tap(find.byIcon(Icons.star_border_rounded).at(1));
    await tester.pumpAndSettle();

    expect(prefs.getStringList(favoriEsmalarKey), ['2', '33', '99']);
  });

  test('EsmaFavoriDepolama eski favori kaydini filtreler, siralar ve kaydeder',
      () async {
    SharedPreferences.setMockInitialValues({
      favoriEsmalarKey: ['0', '1', '33', '99', '100', 'gecersiz'],
    });

    final yuklenen = await EsmaFavoriDepolama.yukle();
    expect(yuklenen, {1, 33, 99});

    await EsmaFavoriDepolama.kaydet({99, 5, 1, 0, 100});

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(favoriEsmalarKey), ['1', '5', '99']);
  });
}
