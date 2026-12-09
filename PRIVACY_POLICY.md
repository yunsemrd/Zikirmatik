# Zikirmatik – Gizlilik Politikası / Privacy Policy

Son güncelleme / Last updated: 9 Aralık 2026 / 9 December 2026

## Türkçe

Zikirmatik & Ezan Vakitleri uygulaması, kullanıcılarından hiçbir kişisel veriyi
sunucularında toplamaz, saklamaz veya satmaz.

### Cihazda saklanan veriler
- Zikir sayısı, seçilen zikir, seçilen şehir ve uygulama dili, Kur'an son
  okunan sayfalar ve yer imleri, Esmaül Hüsna favorileri, Ramazan oruç kaydı
  ve Kamu Spotu alışkanlık bırakma takip verileri yalnızca cihazın yerel
  depolamasında (`SharedPreferences`) tutulur.
- Türkiye'deki 81 il için yıllık namaz vakti paketi (`tr_{yıl}.json.gz`)
  uygulama destek dizininde çevrimdışı dosya olarak saklanır (`SharedPreferences`
  içine yazılmaz); yeni yıla geçildiğinde bir önceki yılın paket dosyası
  otomatik temizlenir.
- Bu veriler uygulama kaldırıldığında cihazla birlikte silinir.
- Yedekleme (Android Auto Backup) açıksa işletim sistemi `SharedPreferences`
  verilerini kendi yedekleme servisine dahil edebilir; bu tamamen cihaz
  ayarlarınıza bağlıdır.

### Konum
- Kıble yönü, cihazın konum ve pusula sensörleri kullanılarak **cihaz üzerinde**
  hesaplanır. Konum hiçbir sunucuya gönderilmez.
- "Konumumu GPS ile Bul" özelliğini kullanırsanız koordinatlarınız namaz vakti
  hesaplanması için yalnızca `https://api.aladhan.com` servisine gönderilir;
  GitHub Releases vakit paketine ve Türkiye Diyanet vakit servislerine
  (`https://ezanvakti.imsakiyem.com`, `https://ezanvakti.emushaf.net`,
  `https://namazvakti.mtopal.dev`) GPS koordinatı iletilmez.
- Konum izni vermek zorunlu değildir; şehir listesinden manuel seçim yapabilirsiniz.

### Üçüncü taraf servisler
Namaz vakitlerini hesaplamak için seçiminize göre aşağıdaki kaynaklar kullanılır:
- `https://github.com/yunsemrd/Zikirmatik` (`vakit-data` Release, `tr_{yıl}.json.gz`) —
  Türkiye'deki 81 il merkezi için Diyanet / İmsakiyem kaynaklı yıllık toplu
  vakit paketidir. Dosya GitHub Releases (Fastly CDN) üzerinden anonim olarak
  indirilir; istekte şehir/ilçe kimliği, GPS koordinatı veya kişisel veri
  gönderilmez.
- `https://ezanvakti.imsakiyem.com` — Türkiye yıllık vakit paketinin veri
  kaynağı ve erişilememesi durumunda Türkiye şehirleri için ilk yedek
  servisidir; yalnızca Diyanet ilçe kimliği (ID) iletilir, GPS koordinatı
  gönderilmez.
- `https://ezanvakti.emushaf.net` ve `https://namazvakti.mtopal.dev` — Türkiye
  şehirleri için ek yedek servislerdir; yalnızca Diyanet ilçe kimliği (ID)
  iletilir, GPS koordinatı gönderilmez.
- `https://api.aladhan.com` — Dünya şehirleri, özel olarak eklenen şehirler ve
  GPS koordinatları için birincil servis; Türkiye şehirleri için son çare yedek
  hesaplama servisidir.

Bu servislere yalnızca şehir/ilçe kimliği veya koordinat bilgisi ve tarih
gönderilir; kimlik, reklam kimliği veya hesap bilgisi gönderilmez. Servislerin
kendi gizlilik politikaları geçerlidir.

### Bildirimler
- Bildirimler cihaz üzerinde planlanır (yerel bildirim).
- Bildirim izni vermezseniz hiçbir hatırlatıcı gönderilmez.
- Tam alarm izni verilmezse hatırlatıcılar birkaç dakika gecikebilir.

### Anonim sürüm kontrolü
- Uygulama, yeni bir sürüm olup olmadığını görmek için günde en fazla bir kez
  `https://api.github.com/repos/yunsemrd/Zikirmatik/releases/latest` adresine
  anonim bir istek gönderir. Bu istekte kişisel veri, konum, cihaz kimliği veya
  hesap bilgisi gönderilmez.
- Güncelleme dosyası yalnızca siz "Güncelle" satırına dokunduğunuzda indirilir.
  İndirmeyi iptal ederseniz yarım kalan `.apk` dosyası cihazdan silinir.

### Reklam ve analitik
Uygulamada reklam ağı, analitik veya izleme (tracking) SDK'sı bulunmaz.
Hiçbir veri üçüncü taraflarla paylaşılmaz veya satılmaz.

### Çocuklar
Uygulama çocuklara yönelik değildir ve bilerek çocuklardan veri toplamaz.

### İletişim
Sorularınız için: https://github.com/yunsemrd

---

## English

The Zikirmatik & Prayer Times app does not collect, store or sell any personal
data on its servers.

### Data stored on your device
- Dhikr count, selected dhikr, selected city and app language, Quran last-read
  pages and bookmarks, Esmaül Hüsna favorites, Ramadan fasting log, and Kamu
  Spotu habit-cessation tracking data are stored only in local storage
  (`SharedPreferences`).
- The yearly prayer times package for all 81 provinces in Turkey
  (`tr_{year}.json.gz`) is stored as an offline file in the application support
  directory (never in `SharedPreferences`), and the previous year's package file
  is automatically cleaned up once the new year's file is verified.
- This data is removed when the app is uninstalled.
- If Android Auto Backup is enabled, the operating system may include
  `SharedPreferences` data in its own backup service; this depends entirely on
  your device settings.

### Location
- The qibla direction is calculated **on your device** using its location and
  compass sensors. Your location is never sent to a server.
- If you use "Find my location with GPS", your coordinates are sent only to
  `https://api.aladhan.com` to calculate prayer times; the GitHub Releases
  prayer package and Turkey Diyanet services
  (`https://ezanvakti.imsakiyem.com`, `https://ezanvakti.emushaf.net`,
  `https://namazvakti.mtopal.dev`) do not receive GPS coordinates.
- Granting location permission is optional; you can pick a city manually.

### Third-party services
Depending on your selection, prayer times are fetched from the following
sources:
- `https://github.com/yunsemrd/Zikirmatik` (`vakit-data` Release,
  `tr_{year}.json.gz`) — yearly bundle for all 81 provincial centers in Turkey,
  sourced from Diyanet / İmsakiyem. Downloaded anonymously over GitHub Releases
  (Fastly CDN); no city/district ID, GPS coordinates, or personal data are
  transmitted.
- `https://ezanvakti.imsakiyem.com` — data source for the Turkey yearly package
  and primary live backup service for cities in Turkey; receives Diyanet
  district IDs only and does not receive GPS coordinates.
- `https://ezanvakti.emushaf.net` and `https://namazvakti.mtopal.dev` —
  additional backup services for cities in Turkey; receive Diyanet district IDs
  only and do not receive GPS coordinates.
- `https://api.aladhan.com` — primary service for worldwide cities, custom
  cities, and GPS coordinates; fallback service for cities in Turkey.

Only city/district ID or coordinates and date are sent; no identity,
advertising ID or account information is transmitted. The privacy policies of
these services apply.

### Notifications
- Notifications are scheduled locally on your device.
- If you do not grant notification permission, no reminders are sent.
- Without exact alarm permission, reminders may be delayed by a few minutes.

### Anonymous version check
- To check whether a new version is available, the app sends an anonymous
  request to
  `https://api.github.com/repos/yunsemrd/Zikirmatik/releases/latest` at most
  once a day. No personal data, location, device identifier, or account
  information is sent with this request.
- The update file is downloaded only when you tap the "Update" row. If you
  cancel the download, the partial `.apk` file is deleted from your device.

### Advertising and analytics
The app contains no advertising network, analytics or tracking SDKs. No data is
shared with or sold to third parties.

### Children
The app is not directed to children and does not knowingly collect data from
children.

### Contact
For questions: https://github.com/yunsemrd
