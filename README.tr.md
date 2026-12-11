**Türkçe** | [English](README.md)

# Zikirmatik & Ezan Vakitleri

Zikir sayacı, namaz vakitleri, kıble pusulası, 3 dilli Kur'an-ı Kerim okuyucu,
Esmaül Hüsna, namaz tesbihatı ve Ramazan imsakiyesi sunan, reklamsız ve gizlilik
odaklı bir Flutter uygulaması.

<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/1.jpg" width="23%" alt="Ana Ekran" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/2.jpg" width="23%" alt="Kıble" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/3.jpg" width="23%" alt="Kur'an" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/4.jpg" width="23%" alt="Tesbihat" />
</p>

## İndirme

- **En son sürüm (arm64 APK):** [GitHub Releases — latest](https://github.com/yunsemrd/Zikirmatik/releases/latest)
- **Tüm sürümler:** [GitHub Releases](https://github.com/yunsemrd/Zikirmatik/releases)

## Özellikler

- **Gece & Altın arayüz**: Koyu yeşil/siyah zemin, sıcak altın vurgular,
  seçilebilir tema renkleri ve çok soluk Kâbe dokusuyla tasarlanmış ekranlar;
  18 dilde, RTL düzenlerde ve cihazın sistem diliyle otomatik açılış desteğiyle
  çalışır.
- **Zikir sayacı**: Büyük dairesel halkaya dokunarak zikir çekme, titreşimli
  geri bildirim, sıfırlama onayı ve 400 ms gecikmeli güvenli kayıt.
- **Namaz vakitleri**: Türkiye'deki 81 il merkezi için öncelikli olarak
  GitHub Releases (`vakit-data`, `tr_{yil}.json.gz`) üzerinden yıllık
  Diyanet / İmsakiyem uyumlu toplu paket anonim olarak indirilir ve
  `Isolate.run` ile doğrulandıktan sonra cihazda çevrimdışı saklanır (yedek
  zinciri: `ezanvakti.imsakiyem.com` → `ezanvakti.emushaf.net` →
  `namazvakti.mtopal.dev` → `api.aladhan.com`); dünya şehirleri, özel
  şehirler, GPS koordinatları ve genel yedek hesaplamalar için
  `api.aladhan.com` desteği. Çekilen vakitler yıllık olarak cihazda çevrimdışı
  önbelleklenir. Türkçe arayüzde Diyanet varsayılanı kullanıldığı için hesaplama
  yöntemi ve mezhep ayarları gizlenir; diğer dillerde kullanıcı tarafından
  Ayarlar'dan seçilebilir.
- **Sonraki vakit geri sayımı & kerahat vakitleri**: Ana ekranda bir sonraki
  vakte kalan süre (seçili şehir farklı saat dilimindeyse şehrin duvar saatine
  göre hesaplanır) ile sabah, öğle ve akşam kerahat aralıkları.
- **Kıble pusulası**: Cihaz sensörleriyle, konum tamamen cihaz üzerinde
  hesaplanır.
- **3 dilli Kur'an-ı Kerim okuyucu**: Türkçe, İngilizce ve Arapça PDF Kur'an-ı
  Kerim; sure ve 30 cüz listesi, çoklu yer imleri, tam ekran okuma modu,
  sayfaya gitme ve "kaldığın yerden devam" özelliği.
- **Esmaül Hüsna**: Allah'ın 99 ismi, anlamları, favoriler ve seçilen ismi
  doğrudan zikir sayacına aktarma.
- **Namaz Tesbihatı**: 7 adımlı rehberli namaz tesbihatı.
- **Birleşik Ramazan & Aylık İmsakiye**: Sahur ve iftar geri sayımı, sahur
  alarmı, aylık imsakiye görünümü ve oruç takibi.
- **Kamu Spotu & bırakma takibi**: Toplumsal farkındalık içerikleri ve
  alışkanlık bırakma takip aracı.
- **Kaynaklar & Lisanslar**: Kur'an metinleri, namaz vakti servisleri, yazı
  tipleri ve açık kaynak paket lisanslarını 18 dilde sunan bilgi ekranı.
- **18 dil**: Türkçe, İngilizce, Arapça, Almanca, Fransızca, Rusça, Azerice,
  Özbekçe, Kazakça, Farsça, Urduca, Endonezce, Malayca, İspanyolca, İtalyanca,
  Hollandaca, Boşnakça ve Arnavutça.
- **Bildirimler & Gizlilik**: Vakit bildirimleri ve sahur alarmı cihazda yerel
  olarak planlanır; izin yoksa uygulama kullanıcıyı bilgilendirir. Reklam,
  analitik ve izleme SDK'sı yoktur. Ayrıntılar:
  [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md).

## Gereksinimler

- Flutter 3.41+ (Dart 3)
- Android: `compileSdk` / `targetSdk` 36, Java 17

## Kurulum

```bash
flutter pub get
flutter run --flavor play
```

## Doğrulama

```bash
flutter analyze
flutter test
```

Testler; çeviri bütünlüğünü, bildirim metinlerini, kerahat hesabını, namaz
vakti servisini, geri sayım hesabını ve sayaç davranışını kapsar.

## Yayın

Release imzası `android/key.properties` üzerinden yapılandırılır. Dosya yoksa
release APK imzasız üretilir (F-Droid APK'yı kendi imzalar); yalnızca yerel test
için `-PallowDebugSigning=true` parametresiyle debug imzası kullanılabilir.

İki dağıtım kanalı (Gradle flavor) vardır:

- `play`: GitHub / Google Play dağıtımı; uygulama içi güncelleyici etkin.
- `fdroid`: F-Droid derlemesi; Google Play Services yok, uygulama içi
  güncelleyici kapalı ve `REQUEST_INSTALL_PACKAGES` izni kaldırılmış.
  `--dart-define=FDROID=true` ile derlenir.

```bash
flutter build appbundle --release --flavor play
```

Telefona doğrudan kurmak için tek arm64 APK (`build/app/outputs/flutter-apk/app-play-release.apk`):

```bash
flutter build apk --release --flavor play --target-platform android-arm64
```

F-Droid derlemesini yerel olarak doğrulamak için:

```bash
flutter build apk --release --flavor fdroid --dart-define=FDROID=true
```

> Split APK (`--split-per-abi`) kullanılmıyor; güncel telefonlar için tek arm64 dosyası yeterli.

> **Kurulum notu:** GitHub Releases üzerinden indirilen APK dosyaları Google Play dışından kurulduğu için Android "Bilinmeyen kaynaklar" veya "Google Play Protect" uyarısı gösterebilir. Bu uyarı, uygulamanın açık kaynak olarak doğrudan derlenip dağıtılmasından kaynaklanır; kaynak kodun tamamı bu depoda incelenebilir.

> `android/key.properties` ve `*.jks` dosyaları **asla** commit edilmemelidir.
> Keystore kaybolursa uygulama güncellenemez; mutlaka yedekleyin.

## Proje yapısı

```text
.github/
  scripts/vakit_uret.py       81 il yıllık tr_{yil}.json.gz üreticisi
  workflows/                  CI ve yıllık vakit verisi güncelleme iş akışları
lib/
  app.dart                    MaterialApp, tema, yerelleştirme
  main.dart                   Açılış, dil ve bildirim izinleri
  home_screen.dart            Zikir halkası ve ana ekran
  prayer_service.dart         Namaz vakitleri (Diyanet + Aladhan)
  notification_service.dart   Yerel vakit ve sahur bildirimleri
  kerahat_service.dart        Kerahat vakitleri hesabı
  sonraki_vakit.dart          Geri sayım hesabı
  cities.dart                 Türkiye ve dünya şehir listesi
  quran_page.dart             3 dilli PDF Kur'an-ı Kerim okuyucu
  quran_sureler.dart          Sure ve cüz verileri
  esmaul_husna_page.dart      Esmaül Hüsna (99 isim, favoriler, zikre aktarma)
  tesbihat_page.dart          7 adımlı Namaz Tesbihatı
  ramazan_page.dart           Birleşik Ramazan & Aylık İmsakiye
  qibla_page.dart             Kıble pusulası
  kamu_spotu_page.dart        Kamu Spotu ve bırakma takibi
  kamu_spotu/                 Kamu Spotu içerik ve takip servisleri
  kaynaklar_page.dart         Kaynaklar & Lisanslar ekranı
  kaynaklar_icerik.dart       18 dilde kaynak ve lisans metinleri
  settings_page.dart          Ayarlar ekranı
  privacy_page.dart           Uygulama içi gizlilik ekranı
  storage_service.dart        SharedPreferences depolama
  translations.dart           18 dilde uygulama metinleri
  languages.dart              Dil yönetimi ve RTL yardımcıları
  theme/                      Renk, boşluk ve tema sistemi
  widgets/                    Tekleşmiş çekmece, dialoglar, common/ ve home/
test/                         Birim ve widget testleri
```

## Veri ve gizlilik

- Zikir sayısı, dil, şehir ve son Kur'an sayfası yalnızca cihazda saklanır.
- Namaz vakitleri için seçilen şehir/koordinat ilgili vakit servisine
  gönderilir; kıble hesabı tamamen cihazda yapılır.
- Ayrıntılı metin: [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md).

## Kaynaklar ve Lisanslar

Bu uygulama tamamen ücretsiz ve reklamsız olarak, ticari olmayan amaçla
geliştirilmiştir. İçeriklerde kullanılan metinler, servisler ve yazı tipleri
aşağıdaki kaynaklardan alınmıştır:

- **Arapça Kur'ân-ı Kerîm:** [Tanzil Project](https://tanzil.net) —
  [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/), metin üzerinde
  değişiklik yapılmadan (verbatim) kullanılmıştır (`Tanzil Quran Text Copyright
  © Tanzil Project`); veri API'si: [Al Quran Cloud](https://alquran.cloud)
  (`api.alquran.cloud/v1/quran/`), `assets/Kuran_Arapca.pdf`.
- **Türkçe Meâl:** Elmalılı Muhammed Hamdi Yazır'ın 1935 orijinal meâli
  (*Hak Dini Kur'an Dili*, kamu malı — 5846 sayılı FSEK m. 27) ve Vikikaynak
  düzenlemesi ([CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/),
  [tr.wikisource.org](https://tr.wikisource.org)), `assets/turkcequran.pdf`.
- **İngilizce Çeviri:** Marmaduke Pickthall, *The Meaning of the Glorious
  Qur'an* (1930, public domain),
  `assets/Kuran_Ingilizce_Duzeltilmis_Final.pdf`.
- **Namaz Vakitleri:** Türkiye'deki 81 il için yıllık toplu vakit paketi
  (`tr_{yil}.json.gz`, GitHub Releases `vakit-data` üzerinden anonim dağıtım;
  kaynak: GPL-3.0 açık kaynaklı [İmsakiyem API](https://ezanvakti.imsakiyem.com)
  / Diyanet uyumlu veriler); Türkiye canlı yedek kaynakları olarak
  `ezanvakti.imsakiyem.com`,
  [ezanvakti.emushaf.net](https://ezanvakti.emushaf.net) ve
  [namazvakti.mtopal.dev](https://namazvakti.mtopal.dev); dünya şehirleri,
  GPS koordinatları ve yedek hesaplamalar için
  [Aladhan Prayer Times API](https://aladhan.com) (`api.aladhan.com`).
- **Yazı Tipleri:** Lora, Inter ve Amiri —
  [SIL Open Font License 1.1 (SIL OFL 1.1)](https://scripts.sil.org/OFL).
  Lisans metinleri depoda `assets/fonts/OFL-*.txt` olarak yer alır.
- **Kâbe Görseli (`assets/kabe.jpg` ve uygulama ikonu):** Fotoğraf:
  [Ishan (@seefromthesky)](https://unsplash.com/photos/kaaba-in-mecca-with-crowd-66Tu10CxYY0),
  [Unsplash](https://unsplash.com) —
  [Unsplash Lisansı](https://unsplash.com/license).

> Telif, gizlilik veya içerik bildirimi için
> [github.com/yunsemrd](https://github.com/yunsemrd) üzerinden ulaşabilirsiniz;
> hak sahibi talebi hâlinde ilgili metin veya görsel derhal kaldırılır ya da
> güncellenir.

## Lisans

Bu depodaki uygulama kaynak kodu [MIT Lisansı](LICENSE) ile lisanslanmıştır.
Türkçe Elmalılı meal PDF dosyası (`assets/turkcequran.pdf`)
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) lisansı ile
dağıtılmaktadır. `assets/` dizinindeki diğer üçüncü taraf içerikler (Kur'an
PDF'leri, yazı tipleri ve Kâbe fotoğrafı) MIT kapsamı dışındadır ve yukarıda
belirtilen kendi lisanslarına tabidir.
