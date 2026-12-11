[Türkçe](README.tr.md) | **English**

# Zikirmatik & Prayer Times

A Flutter app offering a dhikr counter, prayer times, a qibla compass, a
trilingual Quran reader, the 99 Names of Allah (Asma ul-Husna), prayer
tesbihat guidance and a Ramadan imsakiye calendar — ad-free and
privacy-focused.

<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/1.jpg" width="23%" alt="Home" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/2.jpg" width="23%" alt="Qibla" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/3.jpg" width="23%" alt="Quran" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/4.jpg" width="23%" alt="Tesbihat" />
</p>

## Download

- **Latest version (arm64 APK):** [GitHub Releases — latest](https://github.com/yunsemrd/Zikirmatik/releases/latest)
- **All versions:** [GitHub Releases](https://github.com/yunsemrd/Zikirmatik/releases)

## Features

- **Night & Gold interface**: screens designed with a dark green/black
  background, warm gold accents, selectable theme colors and a very faint Kaaba
  texture; works in 18 languages, with RTL layouts and automatic startup in the
  device's system language.
- **Dhikr counter**: count by tapping the large circular ring, with haptic
  feedback, reset confirmation and a safe 400 ms delayed save.
- **Prayer times**: for the 81 provincial centers in Türkiye, an annual
  Diyanet / Imsakiyem-compatible bulk package is downloaded anonymously,
  primarily from GitHub Releases (`vakit-data`, `tr_{year}.json.gz`), and
  stored offline on the device after verification with `Isolate.run` (fallback
  chain: `ezanvakti.imsakiyem.com` → `ezanvakti.emushaf.net` →
  `namazvakti.mtopal.dev` → `api.aladhan.com`); `api.aladhan.com` support for
  world cities, custom cities, GPS coordinates and general fallback
  calculations. Fetched times are cached offline on the device for a year.
  In the Turkish interface, since the Diyanet default is used, the calculation
  method and madhab (Asr school) settings are hidden; in other languages they
  can be selected by the user under Settings.
- **Next prayer countdown & kerahat times**: the time remaining until the next
  prayer on the home screen (calculated by the selected city's wall clock if it
  is in a different time zone), plus the morning, noon and evening kerahat
  intervals.
- **Qibla compass**: uses device sensors; the location is computed entirely on
  the device.
- **Trilingual Quran reader**: Turkish, English and Arabic PDF Qurans; surah
  and 30 juz lists, multiple bookmarks, full-screen reading mode, go to page and
  "continue where you left off".
- **Asma ul-Husna**: the 99 names of Allah, their meanings, favorites, and
  sending the selected name directly to the dhikr counter.
- **Prayer Tesbihat**: a 7-step guided prayer tesbihat.
- **Unified Ramadan & Monthly Imsakiye**: sahur and iftar countdown, sahur
  alarm, monthly imsakiye view and fasting tracking.
- **Public Service Ads & quitting tracker**: social awareness content and a
  habit-quitting tracker.
- **Sources & Licenses**: an info screen presenting Quran texts, prayer time
  services, fonts and open-source package licenses in 18 languages.
- **18 languages**: Turkish, English, Arabic, German, French, Russian,
  Azerbaijani, Uzbek, Kazakh, Persian, Urdu, Indonesian, Malay, Spanish,
  Italian, Dutch, Bosnian and Albanian.
- **Notifications & Privacy**: prayer notifications and the sahur alarm are
  scheduled locally on the device; the app informs the user if permission is
  missing. There are no ads, analytics or tracking SDKs. Details:
  [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md)

## Requirements

- Flutter 3.41+ (Dart 3)
- Android: `compileSdk` / `targetSdk` 36, Java 17

## Installation

```bash
flutter pub get
flutter run --flavor play
```

## Verification

```bash
flutter analyze
flutter test
```

The tests cover translation completeness, notification texts, kerahat
calculation, the prayer time service, the countdown calculation and counter
behavior.

## Release

Release signing is configured via `android/key.properties`. If the file is
missing, the release APK is produced unsigned (F-Droid signs the APK itself);
for local testing only, the debug signature can be used with the
`-PallowDebugSigning=true` parameter.

There are two distribution channels (Gradle flavors):

- `play`: GitHub / Google Play distribution; the in-app updater is enabled.
- `fdroid`: F-Droid build; no Google Play Services, in-app updater disabled and
  the `REQUEST_INSTALL_PACKAGES` permission removed. Built with
  `--dart-define=FDROID=true`.

```bash
flutter build appbundle --release --flavor play
```

To install directly on a phone, a single arm64 APK
(`build/app/outputs/flutter-apk/app-play-release.apk`):

```bash
flutter build apk --release --flavor play --target-platform android-arm64
```

To verify the F-Droid build locally:

```bash
flutter build apk --release --flavor fdroid --dart-define=FDROID=true
```

> Split APKs (`--split-per-abi`) are not used; a single arm64 file is enough for
> current phones.

> **Installation note:** APK files downloaded from GitHub Releases are installed
> outside Google Play, so Android may show an "Unknown sources" or "Google Play
> Protect" warning. This warning stems from the app being compiled and
> distributed directly as open source; the entire source code can be inspected
> in this repository.

> `android/key.properties` and `*.jks` files must **never** be committed.
> If the keystore is lost, the app can no longer be updated; always back it up.

## Project structure

```text
.github/
  scripts/vakit_uret.py       Annual tr_{year}.json.gz generator for 81 provinces
  workflows/                  CI and annual prayer time data update workflows
lib/
  app.dart                    MaterialApp, theme, localization
  main.dart                   Startup, language and notification permissions
  home_screen.dart            Dhikr ring and home screen
  prayer_service.dart         Prayer times (Diyanet + Aladhan)
  notification_service.dart   Local prayer and sahur notifications
  kerahat_service.dart        Kerahat times calculation
  sonraki_vakit.dart          Countdown calculation
  cities.dart                 Türkiye and world city list
  quran_page.dart             Trilingual PDF Quran reader
  quran_sureler.dart          Surah and juz data
  esmaul_husna_page.dart      Asma ul-Husna (99 names, favorites, send to dhikr)
  tesbihat_page.dart          7-step Prayer Tesbihat
  ramazan_page.dart           Unified Ramadan & Monthly Imsakiye
  qibla_page.dart             Qibla compass
  kamu_spotu_page.dart        Public Service Ads and quitting tracker
  kamu_spotu/                 Public Service Ads content and tracking services
  kaynaklar_page.dart         Sources & Licenses screen
  kaynaklar_icerik.dart       Source and license texts in 18 languages
  settings_page.dart          Settings screen
  privacy_page.dart           In-app privacy screen
  storage_service.dart        SharedPreferences storage
  translations.dart           App strings in 18 languages
  languages.dart              Language management and RTL helpers
  theme/                      Color, spacing and theme system
  widgets/                    Shared drawer, dialogs, common/ and home/
test/                         Unit and widget tests
```

## Data and privacy

- The dhikr count, language, city and last Quran page are stored only on the
  device.
- For prayer times, the selected city/coordinates are sent to the relevant
  prayer time service; the qibla calculation is done entirely on the device.
- Full text: [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md).

## Sources and Licenses

This app is developed completely free and ad-free for non-commercial purposes.
The texts, services and fonts used in its content come from the following
sources:

- **Arabic Quran:** [Tanzil Project](https://tanzil.net) —
  [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/), used verbatim
  without modification (`Tanzil Quran Text Copyright © Tanzil Project`); data
  API: [Al Quran Cloud](https://alquran.cloud) (`api.alquran.cloud/v1/quran/`),
  `assets/Kuran_Arapca.pdf`.
- **Turkish Translation (Meâl):** Elmalılı Muhammed Hamdi Yazır's original 1935
  translation (*Hak Dini Kur'an Dili*, public domain — Turkish Copyright Act No.
  5846, art. 27) and the Wikisource edition
  ([CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/),
  [tr.wikisource.org](https://tr.wikisource.org)), `assets/turkcequran.pdf`.
- **English Translation:** Marmaduke Pickthall, *The Meaning of the Glorious
  Qur'an* (1930, public domain),
  `assets/Kuran_Ingilizce_Duzeltilmis_Final.pdf`.
- **Prayer Times:** annual bulk prayer time package for the 81 provinces in
  Türkiye (`tr_{year}.json.gz`, distributed anonymously via GitHub Releases
  `vakit-data`; source: GPL-3.0 open-source
  [Imsakiyem API](https://ezanvakti.imsakiyem.com) / Diyanet-compatible data);
  live Turkish fallback sources include `ezanvakti.imsakiyem.com`,
  [ezanvakti.emushaf.net](https://ezanvakti.emushaf.net) and
  [namazvakti.mtopal.dev](https://namazvakti.mtopal.dev); for world cities, GPS
  coordinates and fallback calculations,
  [Aladhan Prayer Times API](https://aladhan.com) (`api.aladhan.com`).
- **Fonts:** Lora, Inter and Amiri —
  [SIL Open Font License 1.1 (SIL OFL 1.1)](https://scripts.sil.org/OFL).
  License texts are included in the repository as `assets/fonts/OFL-*.txt`.
- **Kaaba Image (`assets/kabe.jpg` and the app icon):** Photo:
  [Ishan (@seefromthesky)](https://unsplash.com/photos/kaaba-in-mecca-with-crowd-66Tu10CxYY0),
  [Unsplash](https://unsplash.com) —
  [Unsplash License](https://unsplash.com/license).

> For copyright, privacy or content notices, you can reach out via
> [github.com/yunsemrd](https://github.com/yunsemrd); at a rights holder's
> request, the relevant text or image will be removed or updated immediately.

## License

The application source code in this repository is licensed under the
[MIT License](LICENSE). The Turkish Elmalılı translation PDF
(`assets/turkcequran.pdf`) is distributed under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). Other
third-party content in the `assets/` directory (Quran PDFs, fonts and the Kaaba
photo) is outside the scope of MIT and is subject to its own licenses stated
above.
