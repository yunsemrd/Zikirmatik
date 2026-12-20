# FPS ve Akıcılık İyileştirme Planı

Bu doküman, Zikirmatik uygulamasında gözlemlenen FPS değerlerinin nedenlerini ve dokunma / kaydırma anında 60 FPS altına düşüşleri azaltmak için planlanan değişiklikleri özetler.

## 1. Gözlem Özeti

- **AFK iken 1–5 FPS normaldir:** Flutter bir oyun motoru gibi sürekli kare üretmez; yalnızca ekranda değişiklik olduğunda (ör. saniyede bir geri sayım güncellemesi) çizim yapar. Boşta duran sayfayı zorla 60 FPS'e sabitlemek akıcılık sağlamaz, pili tüketir ve cihazı ısıtır.
- **Kıble ekranının sürekli 60 FPS görünmesi:** `lib/qibla_page.dart` içindeki `_yonTicker` sensör açıkken her karede tetiklendiği içindir.
- **Gerçek ölçüm modu:** `flutter run` (debug) ile alınan FPS değerleri gerçeği yansıtmaz. Ölçüm `flutter run --profile` veya `flutter build apk --release` ile yapılmalıdır.
- **Hedef:** AFK davranışı korunurken, dokunma ve kaydırma anlarında kare süresini 16.6 ms (60 FPS) altında tutmak.

## 2. Planlanan Değişiklikler

### 2.1 `lib/widgets/home/dhikr_ring.dart` — Zikir halkası animasyonu
- **Mevcut durum:** `AnimatedBuilder` + `Transform.scale` (satır 130–133) ve iç içe çift `FittedBox` (satır 163, 170 ve 237).
- **Yapılacak:** `ScaleTransition` kullanmak ve gereksiz çift `FittedBox` yapısını tek `FittedBox`'a indirmek.
- **Risk / ödün:** Yok. Çok haneli sayaç rakamları ve küçük ekranlar için taşma kontrolü widget testiyle doğrulanacak.

### 2.2 `lib/theme/app_theme.dart` — `ThemeData` önbellekleme
- **Mevcut durum:** `AppTheme.olustur(...)` her çağrıldığında `_darkOlustur()` yeniden çalışıyor (satır 176–185).
- **Yapılacak:** `temaRengi` anahtarına göre üretilen `ThemeData` nesnesini önbelleğe almak.
- **Risk / ödün:** Yok. Tema rengi değiştiğinde ilgili paletle yeni tema üretilir/döner.

### 2.3 `lib/quran_page.dart` — Kur'an PDF render çözünürlük tavanı
- **Mevcut durum:** `_yuksekCozunurlukRender` içinde sabit `const double maxBoyut = 2400.0;` (satır 768).
- **Yapılacak:** Render tavanını cihazın ekran genişliğine/çözünürlüğüne göre dinamik belirlemek (ör. telefonlarda `1600–1800 px`, yüksek çözünürlüklü ekran/tabletlerde `2400 px`'e kadar).
- **Risk / ödün:** Sabit düşük sınır yerine dinamik sınır kullanılırsa büyük ekranlarda ve yakınlaştırmada belirgin keskinlik kaybı olmaz; telefonlarda sayfa geçişi ve bellek kullanımı iyileşir.

### 2.4 `android/app/src/main/kotlin/com/yunsemrd/zikirmatik/MainActivity.kt` — Yüksek yenileme hızı (İsteğe bağlı)
- **Mevcut durum:** Yalnızca `WindowCompat.setDecorFitsSystemWindows(window, false)` ayarlı (satır 23).
- **Yapılacak:** İstenirse mevcut ekran çözünürlüğünde en yüksek yenileme hızını (`preferredDisplayModeId`) tercih etmek.
- **Risk / ödün:** 90/120 Hz ekranlarda animasyon ve kaydırma sırasında pil tüketimi bir miktar artabilir. Pil tasarrufu açıkken Android/OEM bu tercihi yok sayabilir. Pil önceliği yüksekse bu madde atlanabilir.

## 3. Uygulama ve Doğrulama Adımları

1. Seçilen maddeleri yorumsuz kod kuralına uygun olarak uygula.
2. `flutter analyze` çalıştır ve uyarı/hata olmadığından emin ol.
3. İlgili `flutter test` senaryolarını çalıştır (özellikle zikir halkası ve tema/kur'an testleri).
4. Sürüm paketi olarak yapılacaksa `pubspec.yaml` ve `lib/widgets/app_drawer.dart` sürüm numaralarını birlikte +1 artır.
5. Değişiklikleri yerel olarak `git commit` ile kaydet.
6. Cihaz üzerinde gerçek sonucu `--profile` veya release APK ile doğrula.
