---
name: yorumsuz-kod
description: >-
  Enforces strictly zero code comments across Dart, Kotlin, and Gradle files in
  the Zikirmatik workspace. Activate whenever writing, editing, refactoring, or
  reviewing any source or test file.
---

# Yorumsuz Kod Kuralı

Bu projede kaynak ve test dosyalarında **asla** `//`, `///` veya `/* ... */` yorumu bırakılmaz.

## Kurallar

1. **Sıfır Yorum:** Dart (`lib/`, `test/`), Kotlin (`android/app/src/main/kotlin/`) ve Gradle (`android/app/build.gradle.kts`) dosyalarında hiçbir açıklama, bölüm başlığı, TODO, değişiklik notu veya yorumlanmış eski kod yazma.
2. **Kendini Anlatan Kod:** Nedenini veya amacını yorumla anlatmak yerine anlaşılır fonksiyon, değişken ve sınıf adları kullan; uzun blokları anlamlı küçük yardımcılara böl.
3. **URL İstisnası:** Yalnızca gerçek `http://` veya `https://` adresleri geçerlidir; satır içi `//` yorumu kesinlikle yasaktır.

## Doğrulama

Değişiklikten hemen sonra tüm kod ve test dosyalarında yorum kalmadığını şu PowerShell komutuyla doğrula:

```powershell
$py = @'
import glob, re
paths = sorted(glob.glob('lib/**/*.dart', recursive=True) + glob.glob('test/**/*.dart', recursive=True) + glob.glob('android/app/src/main/kotlin/**/*.kt', recursive=True) + ['android/app/build.gradle.kts'])
found = []
for p in paths:
    for ln, line in enumerate(open(p, encoding='utf-8'), 1):
        cleaned = re.sub(r'https?://\S+', '', line)
        if '//' in cleaned or '/*' in cleaned:
            found.append(f'{p}:{ln}: {line.strip()[:90]}')
print(f'Yorum sayisi: {len(found)}')
for f in found:
    print(f)
'@
$py | python -
```

Çıktı `Yorum sayisi: 0` olmalıdır; 0 değilse commit atmadan önce kalan satırları temizle.
