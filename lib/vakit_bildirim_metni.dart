import 'languages.dart';
import 'vakit_anahtarlari.dart';

String vakitBildirimBasligi(int index) {
  switch (index) {
    case 0:
      return ceviri('bildirim_imsak');
    case 1:
      return ceviri('bildirim_gunes');
    default:
      final vakit = ceviri(vakitCeviriAnahtarlari[index]);
      final sablon = ceviri('v_geldi');
      if (sablon.contains('{vakit}')) {
        return sablon.replaceAll('{vakit}', vakit);
      }
      return '$vakit $sablon';
  }
}

String vakitBildirimGovdesi(int index, String saat) =>
    '${ceviri(vakitCeviriAnahtarlari[index])} • \u2066$saat\u2069';

String vakitHatirlatmaBasligi(int index) {
  if (index == 1) return ceviri('kerahat_sabah');
  return ceviri(vakitCeviriAnahtarlari[index]);
}
