import 'languages.dart';
import 'vakit_anahtarlari.dart';

String vakitBildirimBasligi(int index) {
  switch (index) {
    case 0:
      return ceviri('bildirim_imsak');
    case 1:
      return ceviri('bildirim_gunes');
    default:
      return '${ceviri(vakitCeviriAnahtarlari[index])} ${ceviri('v_geldi')}';
  }
}

String vakitBildirimGovdesi(int index, String saat) =>
    '${ceviri(vakitCeviriAnahtarlari[index])} • $saat';

String vakitHatirlatmaBasligi(int index) {
  if (index == 1) return ceviri('kerahat_sabah');
  return ceviri(vakitCeviriAnahtarlari[index]);
}
