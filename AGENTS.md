# Proje Kuralları — Zikirmatik

## Sürüm Numarası Politikası
- Her yeni sürümde (yeni özellikler, hata düzeltme paketleri veya yayın hazırlıkları tamamlandığında) uygulama sürümünü **birer birer** artır (`PATCH` ve `BUILD` numaraları +1; örneğin `1.3.1+7` → `1.3.2+8`).
- Sürüm artışını mutlaka şu iki dosyada birlikte uygula ve eşitle:
  1. `pubspec.yaml` (`version: X.Y.Z+B`)
  2. `lib/widgets/app_drawer.dart` (`static const String _surum = 'X.Y.Z';`)
- Sürüm numarasını artırmadan veya iki dosya arasında uyumsuzluk bırakarak yeni sürüm commit'i / derlemesi yapma.

## Git Commit Politikası
- Tamamlanan her işten, özellikten, hata düzeltmesinden veya yapılandırma düzenlemesinden sonra (`flutter analyze` ve ilgili testler geçtikten hemen sonra) çalışma ağacını açıkta bırakma; değişiklikleri anlamlı bir mesajla yerel olarak **`git commit`** ile kaydet.
- Kullanıcı açıkça istemedikçe uzak sunucuya (`git push`) gönderme; yalnızca yerel commit at.

## Derleme ve RAM Politikası
- Kullanıcı açıkça istemedikçe `flutter build apk` / `appbundle` derlemesi çalıştırma; yalnızca kod değişikliği, `flutter analyze` ve `flutter test` ile doğrulama yap.
- `android/gradle.properties` içindeki bellek sınırını (`-Xmx2G`) ve `org.gradle.daemon=false` ayarını koru; derleme bitince Gradle arka planda RAM tutmasın.
