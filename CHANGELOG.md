# Değişiklik Günlüğü

Bu dosya, kullanıcıya yansıyan önemli değişiklikleri listeler.

## [1.3.68] - 2027-01-01

### Eklendi

- Android Auto Backup ve veri aktarım kuralları (`android:allowBackup="true"`, `backup_rules.xml`, `data_extraction_rules.xml`) eklendi; `files/` dizinindeki yıllık vakit önbellek paketleri (`tr_*.json.gz` ve `.tmp`) yedekleme dışında bırakılırken `SharedPreferences` verileri korundu.
- Native Android konum kanalına (`MainActivity.kt`) aktif isteği temiz biçimde sonlandıran `konumIptal` yöntemi eklendi.
- CI (`ci.yml`) iş akışına `vakit_uret.py` için Python `py_compile` söz dizimi ve kronolojik sıra doğrulama adımı eklendi.
- `resmiRamazanDonemleri` tablosuna Diyanet 1449 (2028), 1450 (2029) ve 1451 (2030) Ramazan başlangıç ve uzunlukları eklendi.

### Düzeltildi

- **RTL ve BiDi:** `app.dart` kök `Directionality` artık aktif dil yönünü (`metinYonu`) izliyor; `AppDrawerHost` ve `AppDrawer` RTL'de başlangıç kenarından açılıyor; `EdgeInsetsDirectional` ve `AlignmentDirectional` geçişleri tamamlandı; bildirim metinlerindeki saatler ve Kur'an/Tesbihat oran metinleri BiDi/LTR izole edildi.
- **Bildirimler:** `schedulePrayerNotifications` artık önce yeni alarmları kurup sonra yalnızca artık ID'leri temizliyor; WorkManager periyodu `ExistingPeriodicWorkPolicy.keep` olarak güncellendi; Android varsayılan çok günlük plan süresi 14 güne çıkarıldı; tümü atlanan planlarda imza kaydedilmiyor.
- **Depolama ve Vakit Servisi:** `StorageService` tüm senkron okuyucularında tip-güvenli `try/catch`, tek seri yazma kuyruğu, `isFinite` kontrolü, `reload()` kilidi ve v1–v6 `remove()` doğrulaması uygulandı; `PrayerService` `.json.gz` indirme/açma akış tabanlı boyut sınırlarına (12 MB / 32 MB), JSON yanıt limitine (4 MB), in-flight aylık nesil takibine ve Aladhan `429` / `HttpDate` `Retry-After` desteğine kavuştu; `sonraki_vakit.dart` şehir `_timezone` ve DST `fold` geçişlerini doğru hesaplıyor.
- **Ekranlar, Tema ve Erişilebilirlik:** `HomeScreen`, `RamazanPage`, `QuranPage`, `QiblaPage`, `EsmaulHusnaPage`, `KamuSpotuPage`, `AppDialogs`, `AppSheet` (rota bazlı çift tıklama kilidi), `SettingsPage` ve `AppThemeColors` içindeki yarış durumları, PDF bellek tavanı (1600px), kıble histerezisi, `48dp` dokunma hedefleri, `Semantics`, 320px/2.0x yerleşim ve sayı normalizasyonu (`٫` ondalık / çoklu ayırıcı reddi) düzeltildi.
- **İçerik ve Çeviri:** İngilizce kamu spotundan Türkiye yardım hatları kaldırıldı; Arapça acil adımına `112` eklendi; Farsça `kerahat_aksam`, İtalyanca `v_gunes`, Arnavutça/Boşnakça/Rusça `v_geldi`, Azerbaycanca `Şəban`, Boşnakça `jutarnji kerahet`, Felemenkçe `Mogen` ve Kur'an `الانفطار`/`الانشقاق` imlaları düzeltildi.
- `android/app/build.gradle.kts` içinde release `storeFile` yolu `rootProject.file(...)` ile `android/` köküne göre çözümlenecek şekilde düzeltildi (`key.properties.example` açıklaması güncellendi); kullanılmayan `buildFeatures { buildConfig = true }` bloğu kaldırıldı.
- `MainActivity.kt` içinde `onProviderDisabled` sırasında etkin sağlayıcı kalmadığında dinleyici/zaman aşımı temizlenip Flutter tarafına temiz hata dönülüyor; `sonBilinenKonum` ve anlık konum güncellemelerine tazelik (1 saat) ve doğruluk (5000 m / ince izin için 150 m hedef) filtreleri eklendi.
- `.github/scripts/vakit_uret.py` içinde günlük vakitlere kesin artan dakika kontrolü (`imsak < gunes < ogle < ikindi < aksam < yatsi`), release taramasında `draft`/`prerelease` filtresi ve `/yearly` API yanıtında `"success"` anahtarı varsa `True` şartı eklendi.
- `.github/workflows/vakit-veri-guncelle.yml` içinde `gh release view` hatalarını sessizce yutan `2>/dev/null` kaldırıldı; "release bulunamadı" durumu gerçek ağ/yetki hatalarından ayrıldı.
- `README.tr.md` içindeki eski uygulama içi güncelleyici ve `--dart-define=FDROID=true` ifadeleri `README.md` ile eşitlendi; eksik `1.3.63`–`1.3.67` değişiklik günlüğü kayıtları ve Fastlane `74.txt` notu eklendi.

## [1.3.67] - 2026-12-31

### Düzeltildi

- Arka plan gün değişimi yenilemesi, özel şehir kıble koordinat hesabı ve imsakiye kaydırma davranışı düzeltildi.

## [1.3.66] - 2026-12-25

### Düzeltildi

- Yıl sonu vakit paketi, hicri takvim, tema, bildirim ve Kur'an kayıt hataları düzeltildi.
- Kilitli depolama (locked-storage) çökmelerini önlemek amacıyla `AndroidManifest.xml` içindeki `ScheduledNotificationBootReceiver` alıcısından Direct Boot (`directBootAware`), `LOCKED_BOOT_COMPLETED` ve `SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED` yapılandırmaları bilinçli olarak kaldırıldı (`test/tam_alarm_izin_test.dart` ile korundu).

## [1.3.65] - 2026-12-20

### Düzeltildi

- Kur'an çekmece kapatma, şehir takvimi, Ramazan saat dilimi ve uçan istek yarışı sorunları düzeltildi.

## [1.3.64] - 2026-12-20

### Düzeltildi

- Çok günlük sessize alma, kamu spotu yazma yarışı ve şehir gece yenilemesi düzeltildi.

## [1.3.63] - 2026-12-20

### Düzeltildi

- Kıble eğim sapması, saat dilimi, bildirim ve yarış durumu hataları düzeltildi.

## [1.3.62] - 2026-12-20

### Performans

- Çekmece animasyonları `FadeTransition` ve `SlideTransition` ile GPU katmanına taşındı; `DhikrRing`, `QuranPage` sayfa/slider geçişleri, `RamazanPage` geri sayımı ve `EsmaulHusnaPage` favori yıldızı yaprak düzeyinde izole edildi.
- `AppTheme.olustur` önbelleklendi, Kâbe arka plan görseli açılışta `precacheImage` ile önbelleğe alındı ve Kur'an PDF render tavanı ekran çözünürlüğüne göre dinamik hale getirildi.
- `DhikrRing` içinde `ScaleTransition` ve tek `FittedBox` kullanıldı; İmsakiye ve Kur'an çekmece listeleri `cacheExtent: 480` ve `addAutomaticKeepAlives: false` ile iyileştirildi.

### Düzeltildi

- `NotificationService` Android bildirim detaylarına alarm kategorisi/görünürlüğü/ses özniteliği eklendi; `AndroidManifest.xml` alıcısına `directBootAware`, `LOCKED_BOOT_COMPLETED` ve `SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED` eklendi.
- `StorageService` içinde `init()` memoize edildi, `reload()` sırası, `v7` migrasyonu (`_kYuksekEnlem` ve silme doğrulaması), sıralı toplam zikir yazımı, `saveKapaliVakitler` kopya güvenliği, sessiz aralık/hatırlatma sınırları, `resmiHicri` ISO doğrulaması ve `saveTemaRengi` yazma kontrolü düzeltildi.
- `PrayerService` takvim doğrulamaları `DateTime.utc` ile yapıldı; koordinat doğrulaması ve `-0.0` normalizasyonu eklendi; `ClockService` gözlemci temizliği ve korumasız `unawaited` hata yakalamaları tamamlandı.
- WCAG AA kontrastı (`textMuted`, `onError`), 48dp dokunma hedefleri (`DhikrRing`, `QiblaPage`), Kur'an ikon `tooltip`'leri ve Farsça/Urduca arama normalizasyonu iyileştirildi; `QuranPage` aktif sure vurgusu, `AppDrawerHost` `endDrawer` durum dinleyicisi, `sehirSeciciAc` çift seçim kilidi, ana ekran sıfırlama çift diyalog kilidi ve `RamazanPage` gün değişimi yenilemesi düzeltildi.
- `kamu_spotu_fa`, `kamu_spotu_az`, `kamu_spotu_en` metin düzeltmeleri, `BirakmaTakibi` UTC/maliyet temizliği, `_sakinBaslik` rune-güvenli dilimlemesi, `tesbihat_page` güvenli metin yedeklemesi ile `PRIVACY_POLICY.md` / `privacy_page.dart` temizliği ve tarih güncellemesi yapıldı.

## [1.3.59] - 2026-12-20

### Düzeltildi

- Resmî Diyanet Hicri takvim düzeltmeleriyle Ramazan başlangıcı, süresi ve bayram tarihleri güncellendi; kıble yönünde 180° ters dönme ve geçersiz sensör değerleri giderildi.
- Namaz vakitleri servisinde Aladhan Hicri/tarih ayrıştırması, paket boyut sınırları, atomik yazma ve üstel geri çekilme eklendi; saat dilimi DST/offset yedeği iyileştirildi.
- Bildirim planlamada eski veri tek seferlik olarak ele alındı, hatırlatmalar asıl zamana sabitlendi, izin durumu güvenli hale getirildi ve Android arka plan yenilemesi eklendi.
- Tesbihat ekranında eksik adımlar atlanarak bitirilince ilerlemenin kaybolması önlendi, eksik adıma dönüş ve 48dp adım çipleri eklendi.
- Esmaül Hüsna favori kaydı sıralı ve hata toleranslı hale getirildi; Arapça arama normalizasyonu genişletildi; görsel kart paylaşımı güvenli boyutlandırma ve hata geri bildirimiyle güncellendi.
- Dış bağlantı açma hataları yakalandı; Quran sayfası geri yükleme/sayfa kaydı kenar durumları, çekmece RTL kenarlığı, sistem hareket alanı, kenardan kenara görünüm, ProGuard/imza ayarları ve CI/veri güncelleme akışları düzeltildi.
- Kerahat terimlerindeki çeviri tutarsızlıkları giderildi.

## [1.3.58] - 2026-12-19

### Kaldırıldı

- Uygulama içi APK indirme ve güncelleyici tüm derlemelerden (`play` ve `fdroid`) kaldırıldı; `REQUEST_INSTALL_PACKAGES` izni, `FileProvider` ve sürüm kontrolü gizlilik maddesi temizlendi.

### Düzeltildi

- Bildirim planlamada async gecikme sonrası geçmişe düşen tek seferlik alarmların hata vermesi, eski tarihli verinin bugüne etiketlenmesi, boş saat tutarlılığı, negatif saat farkı ve şehir tarihine göre sessize alma düzeltildi.
- `PrayerService` disk önbelleği atomik JSON kayıt ve şehir nesil kontrolüyle yarış durumlarına karşı korundu; eski parçalı anahtarlarla geri uyumluluk korundu; takvim geçerliliği (`2026-02-31` gibi) ve `Retry-After` üst sınırı eklendi.
- `sehirDuvarSaati` DST ofsetini koruyacak şekilde `tz.TZDateTime` döndürüyor; `NextPrayerHero`, `KerahatSummary`, `vakitPenceresiAc` ve `RamazanPage` gece yarısı/DST kenar durumları düzeltildi.
- `AppDrawerHost`, `AppDialogs`, `EsmaulHusnaPage`, `QuranPage`, `QiblaPage`, `GorselKartPaylas` ve `HomeScreen` içindeki çift dokunma, yarış durumu, wakelock dispose, taşma ve Arapça hizalama sorunları giderildi.
- Kamu spotu maliyet girişinde `Infinity`/`NaN` ve binlik/ondalık ayraç hataları düzeltildi; `gununSpotu` ay/yıl geçişi, Farsça/Urduca `ی`/`ک` araması ve 17 dildeki delil/ayet/hadis seti TR ile eşitlendi.
- 18 dilde `v_geldi` bildirimi `{vakit}` yer tutuculu doğal cümlelere çevrildi; `imsak_geri_sayim`, `sahur_alarmi_alt`, `az`/`ur`/`bs`/`sq`/`uz` çeviri ve yazım hataları düzeltildi.

## [1.3.57] - 2026-12-15

### Düzeltildi

- Çok günlük vakit bildirimlerinde 7. gün tekrarının bugünden itibaren çift bildirim üretmesi düzeltildi.
- Tüm 18 dilde sabah kerahati bildiriminden "Güneş doğdu" ibaresi kaldırıldı ve ön hatırlatma başlıkları vakit adına göre güncellendi.
- Vakit veya sabah kerahati başladığında tüm vakitler için ön hatırlatma bildirimlerinin bildirim panelinden otomatik silinmesi sağlandı.

## [1.3.56] - 2026-12-14

### Düzeltildi

- **Zikir değiştirme yarış durumu**: Hızlı zikir artırma ve zikir değiştirme
  sırasındaki paralel yazmalar sıralı ve atomik `saveZikirDurumu` ile
  birleştirildi.
- **Çok günlük bildirim imzası ve bugün kaybı**: Aynı gün içinde vakitler
  geçtikçe imzanın değişip tüm alarmları gereksiz yeniden kurması engellendi;
  önbellek yarından başlıyorsa bugünün kalan vakitleri de listeye eklendi.
- **Kur'an, Görsel Kart ve Ramazan sağlamlığı**: Kur'an sayfasından çıktıktan
  sonra SnackBar "Baştan Başla"ya basılırsa kayıtlı sayfanın silinmesi
  önlendi; görsel kart sheet'indeki çift alt boşluk kaldırıldı; Ramazan sahur
  alarmı değişiklikleri `try/catch` ile korundu.

## [1.3.55] - 2026-12-14

### Eklendi

- **Zikir başına bağımsız sayaç**: Her zikir kendi sayacını saklar; zikir
  değiştirildiğinde önceki zikrin sayacı korunur ve seçilen zikrin sayacından
  devam edilir.
- **Tesbihat kısa süreli devam**: Tesbihat ekranından çıkıp 30 dakika içinde
  geri dönüldüğünde kalınan adımdan ve sayıdan devam edilir.

### Temizlendi

- **Ölü kod ve çeviri temizliği**: Kaldırılan özelliklere ait 33 kullanılmayan
  çeviri anahtarı (18 dilde ~594 satır), kullanılmayan yardımcı metotlar ve
  kaynak/test dosyalarındaki tüm yorum satırları temizlendi.

## [1.3.54] - 2026-12-14

### Eklendi

- **Çok günlük kesin tarihli vakit bildirimleri**: Android'de 7 güne (iOS'ta 4
  güne) kadar her günün vakit ve hatırlatma alarmları artık önbellekteki gerçek
  tarih ve saatlere tek seferlik olarak kuruluyor; son güne yedek tekrarlayıcı
  ekleniyor. Uygulama uzun süre açılmasa bile mevsimsel vakit kaymaları
  yaşanmıyor.

### Değiştirildi

- **Ayarlar sadeleştirmesi**: Hesaplama yöntemi, mezhep ve Hicri gün kaydırma
  satırları Ayarlar ekranından kaldırıldı; eski kayıtlı değerler `v7`
  migrasyonuyla Diyanet / Hanefi / 0 varsayılanlarına temizleniyor.

## [1.3.53] - 2026-12-14

### Düzeltildi

- **Kamu Spotu detay sheet**: Maliyet giriş alanının yaşam döngüsü state içine
  alınarak kapatma animasyonu sırasındaki `TextEditingController` dispose
  hatası giderildi; çift alt boşluk kaldırıldı.
- **Android 12+ yaklaşık konum**: Yalnızca yaklaşık konum izni verildiğinde
  `GPS_PROVIDER` kaynaklı `SecurityException` yüzünden `NETWORK_PROVIDER`
  kayıtlarının atlanması önlendi; `onDestroy` temizliği eklendi.
- **Ana ekran & Türkçe vakit ayarları**: Kaldırılan ana ekran özelleştirme
  anahtarları `v6` migrasyonu ile temizlendi; Türkçe arayüzde varsayılan
  dışı hesaplama yöntemi veya mezhep kayıtlıysa geri alabilmek için ilgili
  satırlar görünür kılındı; `hicri_kaydirma` gereksiz migrasyon listesinden
  çıkarıldı.
- **Ramazan & Hicri tarih uyumu**: Diyanet resmi Hicri tarihi ile matematiksel
  hesap arasındaki 1 günlük kaymalarda oruç takvimi ve "Bugün Oruç Tuttum"
  butonu senkronize edildi.
- **Uygulama içi güncelleyici**: İptal sırasında tüm APK gövdesinin tüketilmesi
  engellendi, akış hareketsizlik zaman aşımı eklendi, `MissingPluginException`
  yakalandı ve kurulum hatalarının diyalog kapandıktan sonra kullanıcıya
  bildirilmesi sağlandı.
- **Esmaül Hüsna & Kıble & Şehir Seçici**: Esma detayında mini zikir
  sayacına doğrudan erişim eklendi; `QiblaPage` konum akışına eksik `mounted`
  kontrolleri eklendi; şehir seçicide kalıcı konum izni reddi için Ayarlar
  butonu eklendi.
- **Vakit paketi & Gizlilik & Mağaza metni**: `tr_{yıl}.json.gz` indirme
  sonrası çift gzip+JSON ayrıştırması kaldırıldı; `PrivacyPage` konum maddesi
  18 dilde `api.aladhan.com` istisnası ile hizalandı ve F-Droid derlemelerinde
  sürüm kontrolü maddesi gizlendi; Fastlane açıklaması ve changelog dosyaları
  güncellendi.

## [1.3.52] - 2026-12-11

### Değiştirildi

- **Vakit öncesi hatırlatma ayarı**: Bildirim sheeti yerine doğrudan Ayarlar
  ekranına, "Bildirim & Vakit Seçenekleri" satırının altına taşındı. Seçim
  yapıldığında vakit hatırlatmaları anında yeniden planlanır.
- **Ana ekranı özelleştir kaldırıldı**: Ayarlar'daki "Ana ekranı özelleştir"
  satırı ve ilgili bölüm paneli kaldırıldı; ana ekran varsayılan düzeni kullanır.

## [1.3.51] - 2026-12-11

### Değiştirildi

- **Türkçe arayüzde vakit ayarları**: Diyanet varsayılanı kullanıldığı için
  "Hesaplama yöntemi" ve "Mezhep" satırları Türkçe'de gizlenir; diğer dillerde
  görünmeye ve çalışmaya devam eder.
- **Lisans bilgisi**: README dosyalarında kaynak kodun MIT, Türkçe Elmalılı
  meal PDF'inin CC BY-SA 4.0 olduğu açıkça belirtildi.

## [1.3.50] - 2026-12-10

### Eklendi

- **Hicri gün düzeltmesi**: Ayarlar'a `-1 / 0 / +1` günlük basit düzeltme
  seçeneği eklendi. Diyanet kaynaklı vakit verisinde resmi Hicri tarih
  geliyorsa doğrudan o kullanılır; gelmiyorsa matematiksel hesaba bu düzeltme
  uygulanır.

### Düzeltildi

- **Kur'an üst barı**: "Sayfa: 1 / 664 • Fatiha • Cüz 1" biçimindeki başlıkta
  gereksiz "Sayfa:" ön eki kaldırıldı; Cüz bilgisi artık kesilmeden sığıyor.

### Değiştirildi

- **Varsayılan mezhep**: İkindi vakti hesabı için varsayılan mezhep Hanefi
  yapıldı (Türkiye/Diyanet varsayılanı). Daha önce Şafi seçmiş kullanıcıların
  tercihi korunur.

## [1.3.49] - 2026-12-10

### Eklendi

- **F-Droid hazırlığı**: `fastlane/metadata/android/en-US/` altına mağaza
  başlığı, kısa/uzun açıklama, 512x512 ikon ve `versionCode` 55 değişiklik
  notu eklendi. Uygulama MIT lisansıyla F-Droid'e başvuruya hazır.
- **`fdroid` derleme kanalı**: `play` (GitHub / Play) ve `fdroid` Gradle
  flavor'ları ayrıldı. F-Droid derlemesinde uygulama içi güncelleyici kapalı
  ve `REQUEST_INSTALL_PACKAGES` izni kaldırılmış durumda.
- **Google Play Services'siz konum**: Kıble pusulası ve GPS ile şehir bulma
  artık cihazın yerleşik Android `LocationManager` sağlayıcılarını
  (GPS + ağ) kullanan özel bir Kotlin kanalı üzerinden çalışıyor.

### Değiştirildi

- **`geolocator` bağımlılığı kaldırıldı**: `play-services-location` ve ilişkili
  özel mülk Google kütüphaneleri APK'ya artık girmiyor. 12 saniyelik zaman
  aşımında son bilinen konum yedeğine düşülüyor.
- **Release imzası**: `key.properties` yoksa release derlemesi durmak yerine
  imzasız APK üretiyor (F-Droid kendi imzalar).
- **CI**: Derleme komutları `--flavor play` ve yeni APK çıktı yoluyla
  güncellendi.

## [1.3.48] - 2026-12-10

### Düzeltildi

- **Kur'an sayfası desteklenmeyen platformlarda hata**: `pdfx` paketi PDF
  motoru desteklenmeyen platformlarda (ör. Linux masaüstü) `openAsset` içinde
  yakalanamayan bir `PlatformNotSupportedException` fırlatıyordu. PDF desteği
  artık önceden kontrol ediliyor; destek yoksa sayfa yakalanmamış hata yerine
  "Kur'an dosyası açılamadı" görünümünü gösteriyor.
- **CI testleri**: Linux'ta çalışan GitHub Actions testlerinde QuranPage açan
  testler bu hata yüzünden düşüyordu; makine saat dilimi UTC olduğunda Düzce
  vakit testi de yanlış güne baktığı için başarısız oluyordu. Vakit testi artık
  Türkiye saatine (UTC+3) göre tarih üretiyor.

### Eklendi

- **Regresyon testi**: PDF desteklenmeyen platform davranışını doğrulayan test
  (`QuranPage.debugPdfDestekKontrolu` kancasıyla).

## [1.3.47] - 2026-12-09

### Eklendi

- **Tam alarm izin akışı**: `NotificationService.tamAlarmIzniIste()`, başlangıç
  uyarısında `tamAlarmYok` durumu için doğrudan tam alarm izin ekranı yönlendirmesi
  ve Bildirim Seçenekleri ekranında canlı güncellenen `Tam alarm izni` satırı
  (18 dilde) eklendi; pil ayarları satırı korunup pil muafiyeti izni eklenmedi.
- **README kurulum notu**: GitHub Releases üzerinden indirilen APK'lar için
  Android "Bilinmeyen kaynaklar / Google Play Protect" uyarısını açıklayan not
  eklendi.

### Değiştirildi

- **Kaynaklar & Lisanslar sadeleştirmesi**: Türkçe metinlerdeki uzun tireler
  (`—`) ve aşırı resmi ifadeler sade, doğal Türkçeye çevrildi; tüm dillerde
  başlık ayırıcıları düzenlendi, Kâbe fotoğrafı Unsplash atfı temizlendi ve
  Kur'an PDF kaynak açıklamaları uygulama içindeki çevrimdışı PDF dosyalarıyla
  tutarlı hâle getirildi.

## [1.3.46] - 2026-12-09

### Eklendi

- **81 il yıllık `tr_{yil}.json.gz` vakit paketi ve GitHub Actions otomasyonu**:
  `.github/scripts/vakit_uret.py` ve `.github/workflows/vakit-veri-guncelle.yml`
  ile Türkiye'deki 81 il merkezinin yıllık Diyanet / İmsakiyem uyumlu namaz
  vakitleri tek bir `tr_{yil}.json.gz` dosyası olarak `vakit-data` GitHub
  Release'inde yayınlanır.
- **Çevrimdışı dosya önbelleği ve `Isolate.run` doğrulaması**: `PrayerService`
  paketi uygulama destek dizininde atomik olarak saklar, `Isolate.run` içinde
  açıp doğrular, yıl sonunda sonraki yıl paketini birleştirir ve eski yıl
  paketini temizler; erişilemezse `imsakiyem → emushaf → mtopal → Aladhan`
  zincirine düşer.
- **Kaynaklar & Gizlilik güncellemeleri**: 18 dilde Kaynaklar ekranı,
  Gizlilik ekranı, `PRIVACY_POLICY.md` ve `README.md` yıllık vakit paketini
  yansıtacak şekilde güncellendi.

## [1.3.45] - 2026-12-09

### Eklendi

- **GitHub Releases tabanlı uygulama içi güncelleme**: `AppDrawer` içinde yeni
  sürüm bildirimi, 24 saatlik kontrol önbelleği, ilerleme göstergeli APK
  indirme/kurulum akışı ve 18 dilde Gizlilik politikası güncellemesi eklendi.

## [1.3.44] - 2026-12-09

### Değiştirildi

- **1 yıllık vakit önbelleği ve sağlayıcı zinciri**: Türkiye şehirleri için
  birincil kaynak `ezanvakti.imsakiyem.com` yıllık endpoint'ine taşındı; yedek
  zinciri `imsakiyem → emushaf → mtopal → Aladhan` sırasıyla çalışır ve `429`
  durumunda `Retry-After` soğuma uygulanır.
- **Yıl sonu kesintisiz geçişi & Dünya yıllık Aladhan**: Aralık sonunda kalan
  gün azalınca Türkiye için `emushaf`, dünya şehirleri ve GPS için Aladhan
  sonraki yıl verisi otomatik birleştirilir; UTC tarih kayması önlendi.
- **Kaynaklar & Gizlilik güncellemeleri**: 18 dilde Kaynaklar ekranı,
  Gizlilik ekranı, `PRIVACY_POLICY.md` ve `README.md` yeni vakit sağlayıcılarını
  içerecek şekilde güncellendi.

## [1.3.43] - 2026-12-09

### Düzeltildi

- **Arka plan "Sessize Al" bildirimi**: Arka planda sessize alma aksiyonu artık
  eski tek günlük `cache_vakitler_json` kaydı yerine seçili şehir için
  `PrayerService.cachedPrayerTimes` (aylık önbellek dahil) üzerinden güncel
  vakitleri okuyarak alarmları yeniden planlar.
- **Kıble ekranı hata mesajı**: Konum alınamadığında ham teknik istisna metni
  yerine 18 dilde kullanıcı dostu yerel hata mesajı gösterilir.
- **Kur'an sure araması**: Arapça hareke/hemze varyantları ve Türkçe aksanlar
  normalize edilerek harekesiz ve aksansız sure araması desteklendi.

### Değiştirildi

- **Android uygulama kimliği**: `applicationId`, `namespace` ve `MainActivity`
  paketi `com.yunsemrd.zikirmatik` olarak güncellendi.
- **Depolama temizliği**: `StorageService` ve çağrı noktalarındaki artık
  kullanılmayan eski ayar kalıntıları temizlendi.

## [1.3.42] - 2026-12-07

### Değiştirildi

- **Aylık vakit önbelleği öncelikli okuma**: Ana ekran vakitleri artık önce
  aylık önbellekten okunur; geçerli veri bugünü içeriyorsa ağ isteği atılmaz.
  Ay sonuna 5 günden az kalınca veya veri 7 günden eskiyse arka planda sessizce
  yenilenir, hata durumunda mevcut veri korunur.
- **Ay/yıl geçişi dayanıklılığı**: Aladhan için sonraki ay verisi de çekilip
  tekrarsız ve sıralı biçimde birleştirilir; Diyanet verisi ay sonunda sınırlı
  olduğundan çevrimdışı geçişlerde sonraki günler hazır tutulur.

### Düzeltildi

- Aylık önbellek zamanı ve ay bilgisi ayrıca saklanır; eski kayıtlar geriye
  dönük uyumlu kalır ve gereksiz ağ isteği tetiklemez.

## [1.3.41] - 2026-12-06

### Değiştirildi

- **GitHub profil bağlantıları güncellendi**: Uygulama içi Kaynaklar, Gizlilik,
  Çekmece bağlantıları ve dokümanlardaki GitHub profil adresleri
  `https://github.com/yunsemrd` olarak güncellendi.

## [1.3.40] - 2026-12-05

### Düzeltildi

- **Kur'an-ı Kerim, Kamu Spotu ve RTL arayüz kenar durumları**: PDF okuyucu
  durum/yaşam döngüsü ve hata yönetimi sertleştirildi; harekesiz Arapça arama
  desteği eklendi; sağdan sola (RTL) dillerde başlık, alt sayfa, çekmece ve
  paylaşım kartı düzenleri iyileştirildi.
- **Vakit, saat biçimlendirme ve servis güvenilirliği**: Saat ayrıştırma ve
  negatif dakika sarma (`saat_format`), sonraki vakit hesaplaması, depolama,
  saat/zaman dilimi ve bildirim servislerindeki kenar durumlar giderildi.
- **Android Gradle, CI, gizlilik ve lisans uyumluluğu**: Release/ProGuard ve
  manifest temizliği yapıldı, CI doğrulamaları genişletildi, gizlilik politikası
  ve uygulama içi gizlilik ekranı güncellendi ve OFL font lisans dosyaları
  paket varlıklarına eklendi.

## [1.3.39] - 2026-12-05

### Düzeltildi

- **Kur'an-ı Kerim PDF okuyucu**: JPEG sayfa dönüştürmede siyah arka plan
  sorunu beyaz arka plan (`#FFFFFF`) ile giderildi; okuma modu geçişinde widget
  ağacı korunarak sayfa yeniden yükleme/titreme önlendi.
- **Bildirim ve namaz vakti planlama**: Tüm bildirim iptal/planlama işlemleri
  sıralı yürütmeye alındı, eksik/fazla yönetilen alarmlar doğrulandı, gün içi
  sessize alınan vakitler ve sahur alarmı için hatalı tekrarlar giderildi, arka
  plan sessize alma akışı güçlendirildi, izin uyarısı yalnızca arayüz hazır
  olduğunda işaretlendi ve şehir/vakit yenilemedeki yarış koşulları önlendi.
- **Kıble pusulası**: Kayıtlı şehir yokken Düzce/İstanbul varsayılanına düşme
  hatası kaldırıldı; dikey tutuşta pusula hesaplaması, ivmeölçer yumuşatma
  filtresi, sensör zaman aşımı ve GPS yenileme butonu eklendi.
- **Kamu Spotu ve sayfa içi geri bildirimler**: Temiz süre saat hesabı
  `gecenSaat % 24` olarak düzeltildi; görsel kart paylaşımı ve şehir seçici
  konum hataları alt sayfanın altında gizlenen SnackBar yerine sayfa içi durum
  mesajıyla gösterildi.
- **Android, alt sayfa ve CI iyileştirmeleri**: `AndroidManifest.xml` için
  `taskAffinity=""` ve `density|uiMode` eklendi, uçtan uca şeffaf gezinme
  çubuğu ve alt sayfa boşluk/klavye hesaplaması düzeltildi; CI iş akışına
  salt-okunur izinler, `ANDROID_HOME`/`ANDROID_SDK_ROOT` uyumu ve
  `ic_notification` / `ic_notification_large` APK kaynak doğrulaması eklendi.

## [1.3.38] - 2026-12-05

### Değiştirildi

- **Kaynaklar & Lisans güncellemeleri**: `README.md` içindeki eski özellik ve
  imza notları güncellendi, `assets/` dizini için lisans kapsamı netleştirildi,
  Kâbe görseli (`assets/kabe.jpg`) için Unsplash fotoğrafçısı Ishan
  (`@seefromthesky`) atfı hem `README.md` hem uygulama içi Kaynaklar ekranına
  eklendi ve kullanılmayan `StorageService.saveHedef` metodu temizlendi.

## [1.3.37] - 2026-12-05

### Eklendi

- **18 dilde Esmaül Hüsna, Tesbihat ve Kamu Spotu desteği**: 99 Esmaül Hüsna
  anlamı, 7 adımlı namaz tesbihatı başlık/meâlleri ve 18 Kamu Spotu içeriği
  desteklenen tüm 18 dilde (TR, EN ve 16 ek dünya dili) eksiksiz olarak sunuldu.

## [1.3.36] - 2026-12-04

### Düzeltildi

- **Android ProGuard ve Manifest uyumluluğu**: Release R8/ProGuard küçültmesinde
  paket sınıflarının korunması için kurallar eklendi ve manifest izin/yapılandırma
  ayarı güncellendi.
- **Bildirim ve namaz vakti servisleri**: Bildirim zamanlama/aksiyon kenar
  durumları ve namaz vakti hesaplama/önbellek hataları giderildi.
- **Kamu Spotu dayanıklılığı ve günün spotu**: `KamuSpotuTakipServisi` bozuk
  veya farklı türdeki `SharedPreferences` değerlerine karşı güvenli hâle
  getirildi; günün spotu seçimi dinamikleştirildi.
- **Kur'an, Kıble, Ramazan ve yardımcı ekran UX iyileştirmeleri**: PDF okuyucu,
  Kıble pusulası, Ramazan/İmsakiye, Esmaül Hüsna, Tesbihat ve diyaloglardaki
  etkileşim ve yaşam döngüsü hataları düzeltildi.
- **Ölü kod temizliği**: Kullanılmayan `StorageService` ve ayar kalıntıları ile
  ilgili eski testler temizlendi.

## [1.3.35] - 2026-12-04

### Eklendi

- **3 dilli PDF Kur'an-ı Kerim okuyucu**: Türkçe, İngilizce ve Arapça Kur'an-ı
  Kerim PDF desteği; aktif uygulama diline göre uygun mushaf/meâl ile açılış,
  sure ve 30 cüz listesi, yer imleri ve tam ekran okuma modu.
- **18 dilde Kaynaklar & Lisanslar ekranı**: Tanzil Project, Al Quran Cloud,
  Elmalılı M. Hamdi Yazır (1935) / Vikikaynak, Marmaduke Pickthall,
  Diyanet/Aladhan vakit servisleri, SIL OFL 1.1 yazı tipleri ve açık kaynak
  paket lisansları.
- **Sistem diliyle otomatik açılış**: Uygulama ilk açılışta cihazın sistem
  dilini algılayarak desteklenen 18 dil arasından otomatik başlar.

### Değişti

- **Tek birleşik çekmece ve birleştirilmiş Ramazan & İmsakiye**: Ayrı yan
  menüler tek sade çekmecede toplandı; Ramazan modu ve aylık imsakiye tek
  ekranda birleştirildi.
- **Dünya öncelikli şehir seçici**: Şehir seçici, uluslararası kullanım için
  Dünya bölümü öncelikli olacak şekilde güncellendi.
- **Kod tabanı, iOS ve dokümantasyon temizliği**: Ölü kodlar, gereksiz yorumlar
  ve kullanılmayan iOS proje kalıntıları temizlendi; `README.md`,
  `PRIVACY_POLICY.md` ve uygulama içi gizlilik tarihleri güncellendi.

### Düzeltildi

- **Gradle debug imzalama düzeltmesi**: Android derleme yapılandırmasındaki
  debug imzalama sorunu giderildi.
- **Özel şehirler için Aladhan `ByAddress` düzeltmesi**: Özel ve dünya
  şehirlerinde namaz vakti sorguları Aladhan `ByAddress` uç noktası ile
  düzeltildi.

### Kaldırıldı

- **Sadeleştirme kapsamında kaldırılan özellikler**: Dualar, Hatim, Hicri
  Takvim sayfası, Namaz Rehberi, ayrı "Diğer Özellikler" çekmecesi ve
  kullanılmayan ayarlar kaldırıldı.

## [1.3.25] - 2026-12-03

### Kaldırıldı

- **Ayetler özelliği tamamen kaldırıldı**: `lib/ayet_service.dart`, `assets/Ayetler.json`, `assets/ayetler_ceviriler.json`, `AppDrawer` içindeki Ayetler menü girişi, yedekleme/geri yükleme `ayet_favorileri` anahtarı, 18 dildeki ilgili 5 çeviri anahtarı ve ilişkili testler kaldırıldı.

## [1.3.23] - 2026-11-29

### Eklendi

- **Ana ekranı özelleştirme**: Ayarlar → Görünüm altındaki panelden vakit kartı,
  vakit şeridi, kerahat özeti, zikir programı şeridi, günün duası kartı ve hızlı
  erişim tek tek açılıp kapatılabiliyor. Değişiklik anında uygulanır; zikir
  halkası uygulamanın ana işlevi olduğu için kapatılamaz.
- **Kaza namazı takibi**: beş vakit için borç/ödenen sayaçları ve toplu
  sıfırlama.
- **Hicri takvim sayfası**: aylık hicri/miladi takvim, dini günler ve bugüne
  dönüş.
- **Ramazan modu**: imsak/iftar geri sayımı, sahur alarmı ve oruç takibi.
- **Zikir programları**: sabah, akşam, yatmadan önce ve cuma setleri; adımlar
  tamamlandıkça otomatik olarak sıradaki zikre geçilir ve kaldığı yerden
  sürdürülür.
- **Zikir geri bildirimi ayarları**: titreşim, tık sesi ve ekranı açık tutma.
- **Vakit öncesi hatırlatma** (kapalı / 5 / 10 / 15 dk) ve bildirimde
  "Sessize al" aksiyonu. Sessize alınan vakit o gün için susturulur.
- **Vakit hesaplama seçenekleri**: hesaplama yöntemi, mezhep (ikindi) ve
  yüksek enlem ayarı. Türkiye'de özel yöntem seçilirse Aladhan kullanılır.
- **Dualarda arama, favoriler, son okunanlar**, rastgele dua ve kopyalama.
- **Kur'an'da çoklu yer imi**, 30 cüzlük liste, okuma modu (tam ekran),
  ekranı açık tutma ve sayfa kaydırıcısı.
- **Yedeklemeyi dosyaya kaydetme, paylaşma ve dosyadan geri yükleme**.
- Yeni ayarlar ve özellikler için 18 dilde çeviri anahtarları.
- Şehir seçicide **Türkiye** ve **Dünya** ayrı açılır-kapanır bölümler oldu.
  Dünya şehirleri kıtalara, kıtalar ülkelere göre gruplandı.
- **Ayarlar sayfası**: dil, bildirim, yedekleme, gizlilik ve şehir seçici
  tercihleri tek yerde.
- **Genişletilmiş ayarlar**: ayarlarda arama; görünüm (yazı boyutu, 12/24 saat,
  kerahat gizleme, animasyon azaltma, günün duası kartı), ana ekran hızlı erişim
  seçimi, titreşim şiddeti, varsayılan zikir hedefi, vakit bazında hatırlatma,
  ezan bildirim sesi (ses + titreşim / yalnızca titreşim / sessiz), düzenlenebilir
  sessiz saat aralığı, Cuma ve günün duası bildirimleri, hicri tarih kaydırması,
  Kur'an'da kaldığı yerden devam anahtarı ve tüm verileri sıfırlama.
- Şehir seçici tercihleri: "Türkiye bölümü kapalı başlasın" ve "son kullanılan
  ülke açık kalsın".
- Dua listesi 15'ten 200'e çıkarıldı. Kur'an ayetlerinden dualar (Bakara,
  Âl-i İmrân, A'râf, Enbiyâ, Furkan, Tâhâ, Neml, Kasas, Ahkâf, İbrâhim, Haşr,
  Mü'min, Mümtehine, Nûh, Yûnus, Kehf, Secde, Sâd ve diğerleri) ile hadis
  kaynaklı dualar (Buhârî, Müslim, Tirmizî, İbn Mâce) eklendi. Her duanın
  kaynağı metnin sonunda parantez içinde yazılı.

### Değişti

- Menüde dil, bildirim, yedekleme ve gizlilik satırları Ayarlar sayfasına
  taşındı; istatistik zikir grubuna alındı.
- Şehir araması Türkçe karakterden bağımsız: "berlin" yazınca "BERLİN",
  "sam" yazınca "ŞAM" bulunuyor.
- Ana ekrandaki geri sayım kartı artık her saniye baştan kurulmuyor; yalnızca
  geri sayım yazısı ve ilerleme çubuğu yenileniyor.
- Ramazan sayfası saniyede bir tüm sayfayı yeniden kurmuyor; yalnızca
  imsak/iftar geri sayım yazıları yenileniyor. Oruç takvimi ve kartlar sabit
  kalıyor.
- Ana ekranda günün duası geldiğinde tüm ekran yerine yalnızca dua kartı
  yenileniyor. Hicri tarih ve görünüm tercihleri her çizimde yeniden
  okunmuyor; gece yarısında ve uygulamaya dönüşte tazeleniyor.
- Ayarlarda arama yaparken sayfa her tuşta yeniden kurulmuyor; kısa bir
  gecikmeyle filtre uygulanıyor.
- "Kerahat vakitlerini gizle" ve "günün duası kartı" anahtarları tek
  "Ana ekranı özelleştir" paneline taşındı; eski tercihler korunuyor.
- Kıble sayfası sensör olayı başına tüm ekranı yeniden çizmiyor; ibre ve açı
  göstergeleri ayrı katmanlarda güncelleniyor. Sensörler arka planda kapanıyor.
- Vakit şeridi ve kerahat özeti saniyede bir yerine dakikada bir uyanıyor.
- Aynı şehir için eşzamanlı vakit istekleri tek isteğe indirildi; başarısız
  istek 30 saniye boyunca tekrar denenmiyor ("Tekrar dene" bunu atlar).
- Günlük zikir sayıları bellekte tutuluyor; her kayıtta JSON baştan
  çözülmüyor.
- Uygulamaya dönüşte alarm doğrulaması en fazla 30 dakikada bir yapılıyor.
- Tema bir kez üretiliyor; zikir halkası animasyonu yalnızca halkayı boyuyor.
- Yedek sürümü 2'ye çıkarıldı; yeni ayarlar ve veriler yedeğe dahil.

### Düzeltildi

- Hicri ay adları artık seçili dilde gösteriliyor; önceden 18 dilde de Türkçe
  yazılıyordu. Dil değişince menüdeki hicri tarih anında tazeleniyor.
- Zikir halkasının ekran okuyucu etiketi çevrilmemiş "arttir" yerine seçili
  dilde; sayaç değeri ve "dokununca bir artar" ipucu da okunuyor. Ana ekran ve
  Ramazan geri sayımları "kalan süre" etiketiyle duyuruluyor.
- Küçük ekranlarda ve büyük yazı ölçeğinde zikir halkasının taşması giderildi.
- Vakit öncesi hatırlatma planlanırken geçmiş saate alarm kurulması engellendi.

### Kaldırıldı

- Kaldırılan yedekleme özelliğinden geriye kalan kullanılmayan `file_picker`
  bağımlılığı ve `yedek_paylas` / `yedek_dosya_ipucu` çeviri anahtarları
  temizlendi; paket sayısı ve izin beyanları azaldı.
- **Zekât Hesaplayıcı tamamen kaldırıldı.** "Diğer Özellikler" çekmecesindeki
  giriş, hesaplayıcı sayfası, canlı altın/döviz kuru servisi (`truncgil`,
  Fawaz XAU kaynakları), 46 çeviri anahtarı × 18 dil, "Nisap" kavram bilgisi
  penceresi ve ilgili testler silindi. Böylece kalan son harici finans API'si
  de uygulamadan çıktı.


## [1.2.1] - 2026-11-12

### Düzeltildi

- **Bildirimler release sürümde hiç çalışmıyordu.** R8/kaynak küçültme,
  `ic_notification` drawable'ını siliyor; bildirim servisi başlatılırken
  `invalid_icon` hatası alıyordu. `res/raw/keep.xml` ile kaynak korundu.
- Vakit alarmları sistemden silindiğinde (güncelleme, zorla durdurma, uyku
  modu) uygulama artık kendini onarıyor; imza tek başına yeterli değildi.
- Bildirim imzasındaki gün, cihaz saati yerine seçili şehrin saat diliminden
  hesaplanıyor.
- Ağ hatasında da önbellekteki vakitlerle bildirimler kuruluyor.

### Eklendi

- Vakit başına bildirim açma/kapama ve sessiz saatler.
- Zikir istatistikleri (bugün, toplam, 7 günlük grafik, seri).
- Özel zikir ekleme/silme.
- Yedekleme ve geri yükleme (panoya kopyalanan metinle).
- Menüde hicri tarih.
- Bildirim menüsüne "Pil ve uyku ayarları" yönlendirmesi.
- CI'a release derleme + bildirim ikonu kaynak kontrolü.

### Değişti

- Sürüm `1.2.1+4`.
- `key.properties` yoksa release derleme hata veriyor; yerel test için
  `-PallowDebugSigning=true` gerekiyor.
- Bildirim izni yalnızca ilk açılışta isteniyor, uyarı bir kez gösteriliyor.
- Açılışta dil, ilk kareden önce yükleniyor (dil değişme titremesi bitti).
- Çok büyük yazı ölçeğinde ana ekran taşma yerine kaydırmaya geçiyor.

## [1.2.0] - 2026-11-11

### Değişti

- Arayüz baştan aşağı **Gece & Altın** tasarım diliyle yenilendi: koyu
  yeşil/siyah zemin, sıcak altın vurgular ve çok soluk Kâbe dokusu.
- Ana ekran; şehir/tarih/menü üst çubuğu, bir sonraki vakit hero kartı,
  geri sayım, altı vakit şeridi, büyük dairesel zikir halkası, hızlı
  aksiyonlar, günün duası ve kerahat özetiyle yeniden tasarlandı.
- Menü; gökkuşağı renkleri ve iç içe açılır bölümler yerine gruplu, sade
  satırlara dönüştürüldü.
- Şehir, dil, zikir hedefi, vakitler ve bildirim seçimleri `AlertDialog`
  yerine alttan açılan modern sheet'lere taşındı.
- Kur'an-ı Kerim, kıble pusulası, dua/ayet ve gizlilik sayfaları yeni tema
  ve bileşenlerle uyumlu hale getirildi.
- Zikir halkasına dokunma animasyonu, hedef ilerleme yayı ve tamamlanma
  kutlaması eklendi.
- Ana ekran ve menüdeki hızlı erişimler yeniden düzenlendi.

### Korundu

- 18 dil, RTL desteği ve mevcut tüm özellikler.
- Diyanet/Aladhan vakit mantığı, kerahat hesabı, bildirim planlama,
  kıble sensör hesabı, Kur'an'da kaldığın yerden devam ve gizlilik metni.
- Yeni bir çeviri anahtarı eklenmedi; mevcut 88 anahtar kullanıldı.

### Kaldırıldı

- Yeni ana ekranda kullanılmayan eski widget'lar: `PrayerHeader`,
  `NextPrayerCountdown`, `KerahatCard`, `VakitKutusu`, `VakitSatiri`.

### Sürüm

- `1.2.0+3`.

## [1.1.0] - 2026-11-10

### Eklendi

- Ana ekranda bir sonraki vakte kalan süre sayacı.
- Zikir hedefi (33 / 99 / 1000) ve hedef ilerleme çubuğu; hedefe her
  ulaşıldığında kutlama ve titreşim.
- Kur'an-ı Kerim'de son okunan sayfayı kaydetme ve "kaldığın yerden devam"
  seçeneği.
- Zikir sayacında dokunma titreşimi.
- GitHub Actions CI: analiz, test ve Android derleme kontrolü.
- Proje README'si ve bu değişiklik günlüğü.

### Değişti

- Sürüm `1.1.0+2` olarak güncellendi.
- Menüdeki sürüm bilgisi güncellendi.

## [1.0.0] - 2026-11-10

### Eklendi

- 18 dilde arayüz ve cihaz diline göre otomatik seçim.
- Diyanet vakitleri ve Aladhan yedek servisi.
- Kerahat vakitleri, kıble pusulası, Kur'an PDF görüntüleyici, dua ve ayet
  sayfaları.
- Yerel bildirimler; bildirim ve tam alarm izni durumunda kullanıcı
  bilgilendirmesi.
- Gizlilik politikası sayfası.

### Düzeltildi

- Syncfusion PDF görüntüleyici yerine lisans gerektirmeyen `pdfx` kullanımı.
- `USE_EXACT_ALARM` izni kaldırıldı; izin yoksa yaklaşık alarm kullanımı.
- Kerahat hesabı yaz saati geçişlerinden bağımsız hale getirildi.
- Zikir sayacı diske her dokunuşta değil, gecikmeli ve güvenli şekilde
  yazılıyor.
- Koyu arayüzle uyumlu açılış ekranı ve tema.
- Paket adı `com.yunusgdr.zikirmatik`; release imzası ve R8/ProGuard
  yapılandırması.
