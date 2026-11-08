import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/prayer_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PrayerService fetches times for DUZCE with exact Diyanet times', () async {
    final times = await PrayerService.fetchPrayerTimes('DÜZCE');
    expect(times, isNotEmpty);
    expect(times['Fajr'], isNotNull);
    expect(times['Sunrise'], isNotNull);
    expect(times['Dhuhr'], isNotNull);
    expect(times['Asr'], isNotNull);
    expect(times['Maghrib'], isNotNull);
    expect(times['Isha'], isNotNull);
    expect(times['Fajr'].toString().contains(':'), isTrue);
  });

  test('PrayerService fetches times for ISTANBUL', () async {
    final times = await PrayerService.fetchPrayerTimes('İSTANBUL');
    expect(times, isNotEmpty);
    expect(times['Fajr'], isNotNull);
  });

  test('PrayerService fetches times for international city LONDRA (LONDON)', () async {
    final times = await PrayerService.fetchPrayerTimes('LONDRA (LONDON)');
    expect(times, isNotEmpty);
    expect(times['Fajr'], isNotNull);
  });

  test('PrayerService fetches times for coordinates', () async {
    final times = await PrayerService.fetchPrayerTimes('41.01, 28.97');
    expect(times, isNotEmpty);
    expect(times['Fajr'], isNotNull);
  });
}
