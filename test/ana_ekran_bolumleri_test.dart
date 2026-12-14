import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
  });

  test('Varsayılan olarak ana ekranda hiçbir bölüm gizli değil', () async {
    await StorageService.init();
    expect(StorageService.gizliBolumler(), isEmpty);
  });

  test('Gizli bölümler kaydedilir ve geri okunur', () async {
    await StorageService.init();
    await StorageService.saveGizliBolumler(['kerahat_ozeti', 'vakit_seridi']);

    expect(
      StorageService.gizliBolumler(),
      {'kerahat_ozeti', 'vakit_seridi'},
    );
  });

  test('Bilinmeyen bölüm anahtarları yok sayılır', () async {
    SharedPreferences.setMockInitialValues({
      'ayar_sadelestirme_v1': true,
      'ayar_sadelestirme_v2': true,
      'ayar_sadelestirme_v3': true,
      'ayar_sadelestirme_v4': true,
      'ayar_sadelestirme_v5': true,
      'ayar_sadelestirme_v6': true,
      'gizli_bolumler': ['kerahat_ozeti', 'olmayan_bolum'],
    });
    StorageService.debugReset();
    await StorageService.init();

    expect(StorageService.gizliBolumler(), {'kerahat_ozeti'});
  });

  test('Eski kerahat tercihi yeni anahtara devredilir',
      () async {
    SharedPreferences.setMockInitialValues({
      'ayar_sadelestirme_v1': true,
      'ayar_sadelestirme_v2': true,
      'ayar_sadelestirme_v3': true,
      'ayar_sadelestirme_v4': true,
      'ayar_sadelestirme_v5': true,
      'ayar_sadelestirme_v6': true,
      'gorunum_kerahat_gizle': true,
    });
    StorageService.debugReset();
    await StorageService.init();

    expect(
      StorageService.gizliBolumler(),
      {'kerahat_ozeti'},
    );
  });

  test('v6 migrasyonu olmadan baslayan init eski ozellestirme anahtarlarini temizler',
      () async {
    SharedPreferences.setMockInitialValues({
      'gizli_bolumler': ['vakit_karti', 'kerahat_ozeti'],
      'gorunum_kerahat_gizle': true,
      'ana_ekran_bolum_sirasi': ['zikir_halkasi', 'vakit_karti'],
    });
    StorageService.debugReset();
    await StorageService.init();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('ayar_sadelestirme_v6'), isTrue);
    expect(prefs.containsKey('gizli_bolumler'), isFalse);
    expect(prefs.containsKey('gorunum_kerahat_gizle'), isFalse);
    expect(prefs.containsKey('ana_ekran_bolum_sirasi'), isFalse);
    expect(StorageService.gizliBolumler(), isEmpty);
    expect(StorageService.bolumSirasi(), StorageService.varsayilanBolumSirasi);
  });

  test('Yeni anahtar kaydedilince eski kerahat anahtarı da eşitlenir', () async {
    await StorageService.init();
    await StorageService.saveGizliBolumler(['kerahat_ozeti']);

    expect(StorageService.kerahatGizle(), isTrue);

    await StorageService.saveGizliBolumler(const []);

    expect(StorageService.kerahatGizle(), isFalse);
  });

  test('Zikir halkası kapatılabilir bölümler arasında değil', () {
    expect(StorageService.anaEkranBolumleri, isNotEmpty);
    expect(StorageService.anaEkranBolumleri, isNot(contains('zikir_halkasi')));
    expect(
      StorageService.anaEkranBolumleri.toSet().length,
      StorageService.anaEkranBolumleri.length,
    );
  });

  test('Bölüm sırası varsayılan tüm 4 bölümü içerir ve zikir halkasını kapsar',
      () async {
    await StorageService.init();
    expect(StorageService.varsayilanBolumSirasi.length, 4);
    expect(
      StorageService.varsayilanBolumSirasi,
      contains(StorageService.zikirHalkasiBolumu),
    );
    expect(StorageService.bolumSirasi(), StorageService.varsayilanBolumSirasi);
  });

  test('saveBolumSirasi sıralamayı kaydeder, bilinmeyenleri atar, eksikleri tamamlar',
      () async {
    await StorageService.init();
    await StorageService.saveBolumSirasi([
      'zikir_halkasi',
      'olmayan_bolum',
      'zikir_halkasi',
      'vakit_karti',
    ]);

    final sonuc = StorageService.bolumSirasi();
    expect(sonuc.take(2).toList(), [
      'zikir_halkasi',
      'vakit_karti',
    ]);
    expect(sonuc.length, 4);
    expect(sonuc, containsAll(StorageService.varsayilanBolumSirasi));
  });

  test('Tema rengi tercihi kaydedilir ve reload ile tazelenir', () async {
    await StorageService.init();
    expect(StorageService.temaRengi(), 'altin');

    await StorageService.saveTemaRengi('zumrut');
    expect(StorageService.temaRengi(), 'zumrut');
    expect(StorageService.temaRengiNotifier.value, 'zumrut');

    await StorageService.saveTemaRengi('gecersiz');
    expect(StorageService.temaRengi(), 'altin');

    await StorageService.saveTemaRengi('safir');
    await StorageService.reload();
    expect(StorageService.temaRengi(), 'safir');
  });
}
