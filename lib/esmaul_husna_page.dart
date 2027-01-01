import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'esmaul_husna_ceviriler.dart';
import 'gorsel_kart_paylas.dart';
import 'languages.dart';
import 'storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common/app_background.dart';
import 'widgets/common/app_card.dart';
import 'widgets/common/app_sheet.dart';
import 'widgets/common/kavram_bilgi_sheet.dart';

const String favoriEsmalarKey = 'favori_esmalar';

class EsmaItem {
  final int sira;
  final String arapca;
  final String okunusu;
  final String turkceAnlam;
  final String ingilizceAnlam;
  final int ebced;

  const EsmaItem({
    required this.sira,
    required this.arapca,
    required this.okunusu,
    required this.turkceAnlam,
    required this.ingilizceAnlam,
    required this.ebced,
  });

  String anlam([String? dilKodu]) {
    final aktif = dilKodu ?? LanguageManager.current;
    if (aktif == 'tr') return turkceAnlam;
    if (aktif == 'en') return ingilizceAnlam;
    final liste = esmaAnlamlari[aktif];
    if (liste != null && sira >= 1 && sira <= liste.length) {
      return liste[sira - 1];
    }
    return ingilizceAnlam;
  }
}

const List<EsmaItem> esmaulHusnaListesi = [
  EsmaItem(
    sira: 1,
    arapca: 'اللَّهُ',
    okunusu: 'Allâh',
    turkceAnlam: 'Varlığı zorunlu olan, bütün övgülere lâyık tek ilah.',
    ingilizceAnlam:
        'The One and Only God, Creator and Sustainer of the universe.',
    ebced: 66,
  ),
  EsmaItem(
    sira: 2,
    arapca: 'الرَّحْمَنُ',
    okunusu: 'Er-Rahmân',
    turkceAnlam:
        'Dünyada ayrım gözetmeksizin bütün mahlûkata merhamet eden.',
    ingilizceAnlam: 'The Most Gracious, The Exceedingly Compassionate.',
    ebced: 298,
  ),
  EsmaItem(
    sira: 3,
    arapca: 'الرَّحِيمُ',
    okunusu: 'Er-Rahîm',
    turkceAnlam: 'Ahirette yalnızca müminlere rahmet ve nimet ihsan eden.',
    ingilizceAnlam: 'The Most Merciful, The Bestower of Mercy.',
    ebced: 258,
  ),
  EsmaItem(
    sira: 4,
    arapca: 'الْمَلِكُ',
    okunusu: 'El-Melik',
    turkceAnlam: 'Mülkün ve bütün kâinatın mutlak sahibi ve hükümdarı.',
    ingilizceAnlam: 'The King, The Sovereign Lord of all dominion.',
    ebced: 90,
  ),
  EsmaItem(
    sira: 5,
    arapca: 'الْقُدُّوسُ',
    okunusu: 'El-Kuddûs',
    turkceAnlam: 'Her türlü eksiklikten ve kusurdan uzak, mutlak temizlik sahibi.',
    ingilizceAnlam: 'The Most Holy, The Pure and Free from any imperfection.',
    ebced: 170,
  ),
  EsmaItem(
    sira: 6,
    arapca: 'السَّلَامُ',
    okunusu: 'Es-Selâm',
    turkceAnlam: 'Her türlü âfetten uzak, kullarına esenlik ve huzur veren.',
    ingilizceAnlam: 'The Source of Peace and Safety.',
    ebced: 131,
  ),
  EsmaItem(
    sira: 7,
    arapca: 'الْمُؤْمِنُ',
    okunusu: "El-Mü'min",
    turkceAnlam: 'Gönüllere iman nuru veren, güven ve emniyet bahşeden.',
    ingilizceAnlam: 'The Giver of Faith, The Granter of Security.',
    ebced: 136,
  ),
  EsmaItem(
    sira: 8,
    arapca: 'الْمُهَيْمِنُ',
    okunusu: 'El-Müheymin',
    turkceAnlam: 'Bütün varlıkları görüp gözeten, koruyup kollayan.',
    ingilizceAnlam: 'The Guardian, The Preserver, The Watchful Overseer.',
    ebced: 145,
  ),
  EsmaItem(
    sira: 9,
    arapca: 'الْعَزِيزُ',
    okunusu: 'El-Azîz',
    turkceAnlam: 'İzzet sahibi, mağlup edilmesi imkânsız mutlak galip.',
    ingilizceAnlam: 'The Almighty, The All-Powerful, The Invincible.',
    ebced: 94,
  ),
  EsmaItem(
    sira: 10,
    arapca: 'الْجَبَّارُ',
    okunusu: 'El-Cebbâr',
    turkceAnlam: 'İradesini her durumda yürüten, kırılanları onaran.',
    ingilizceAnlam: 'The Compeller, The Restorer, The Irresistible.',
    ebced: 206,
  ),
  EsmaItem(
    sira: 11,
    arapca: 'الْمُتَكَبِّرُ',
    okunusu: 'El-Mütekebbir',
    turkceAnlam: 'Büyüklük ve azamet yalnızca kendisine mahsus olan.',
    ingilizceAnlam: 'The Supreme, The Majestic, The Possessor of Greatness.',
    ebced: 662,
  ),
  EsmaItem(
    sira: 12,
    arapca: 'الْخَالِقُ',
    okunusu: 'El-Hâlık',
    turkceAnlam: 'Her şeyi yoktan, örneği olmadan yaratan.',
    ingilizceAnlam: 'The Creator, Who brings everything into existence.',
    ebced: 731,
  ),
  EsmaItem(
    sira: 13,
    arapca: 'الْبَارِئُ',
    okunusu: "El-Bâri'",
    turkceAnlam: 'Eşyayı kusursuz ve birbiriyle uyumlu olarak yaratan.',
    ingilizceAnlam: 'The Evolver, The Maker of Order and Harmony.',
    ebced: 213,
  ),
  EsmaItem(
    sira: 14,
    arapca: 'الْمُصَوِّرُ',
    okunusu: 'El-Musavvir',
    turkceAnlam: 'Her varlığa en uygun şekil ve sûreti veren.',
    ingilizceAnlam: 'The Fashioner, The Shaper of Forms.',
    ebced: 336,
  ),
  EsmaItem(
    sira: 15,
    arapca: 'الْغَفَّارُ',
    okunusu: 'El-Gaffâr',
    turkceAnlam: 'Günahları tekrar tekrar ve çokça bağışlayan, örten.',
    ingilizceAnlam: 'The Constant Forgiver, The All-Forgiving.',
    ebced: 1281,
  ),
  EsmaItem(
    sira: 16,
    arapca: 'الْقَهَّارُ',
    okunusu: 'El-Kahhâr',
    turkceAnlam: 'Her şeye galip gelen, mutlak kudret sahibi.',
    ingilizceAnlam: 'The Subduer, The Dominant, The Ever-Dominating.',
    ebced: 306,
  ),
  EsmaItem(
    sira: 17,
    arapca: 'الْوَهَّابُ',
    okunusu: 'El-Vehhâb',
    turkceAnlam: 'Karşılıksız olarak bol bol nimet ve lütuf bağışlayan.',
    ingilizceAnlam: 'The Supreme Bestower, The Giver of All.',
    ebced: 14,
  ),
  EsmaItem(
    sira: 18,
    arapca: 'الرَّزَّاقُ',
    okunusu: 'Er-Rezzâk',
    turkceAnlam: 'Bütün canlıların rızkını yaratan ve ulaştıran.',
    ingilizceAnlam: 'The Provider, The Sustainer of all creatures.',
    ebced: 308,
  ),
  EsmaItem(
    sira: 19,
    arapca: 'الْفَتَّاحُ',
    okunusu: 'El-Fettâh',
    turkceAnlam: 'Her türlü zorluğu ve kapalı kapıları hikmetle açan.',
    ingilizceAnlam: 'The Opener, The Judge, The Granter of Victory.',
    ebced: 489,
  ),
  EsmaItem(
    sira: 20,
    arapca: 'الْعَلِيمُ',
    okunusu: 'El-Alîm',
    turkceAnlam: 'Gizli ve açık her şeyi bütün incelikleriyle bilen.',
    ingilizceAnlam: 'The All-Knowing, The Omniscient.',
    ebced: 150,
  ),
  EsmaItem(
    sira: 21,
    arapca: 'الْقَابِضُ',
    okunusu: 'El-Kâbıd',
    turkceAnlam: 'Dilediğine rızkı daraltan, her şeyi kudret elinde tutan.',
    ingilizceAnlam: 'The Constrictor, The Withholder.',
    ebced: 903,
  ),
  EsmaItem(
    sira: 22,
    arapca: 'الْبَاسِطُ',
    okunusu: 'El-Bâsıt',
    turkceAnlam: 'Dilediğine rızkı ve rahmeti genişletip açan.',
    ingilizceAnlam: 'The Expander, The Enlarger of Sustenance and Mercy.',
    ebced: 72,
  ),
  EsmaItem(
    sira: 23,
    arapca: 'الْخَافِضُ',
    okunusu: 'El-Hâfıd',
    turkceAnlam: 'Kibirlenen ve hak etmeyenleri alçaltan.',
    ingilizceAnlam: 'The Abaser, The Humbler of the Arrogant.',
    ebced: 1481,
  ),
  EsmaItem(
    sira: 24,
    arapca: 'الرَّافِعُ',
    okunusu: "Er-Râfi'",
    turkceAnlam: 'İnananları ve dilediği kullarını yükselten, şeref veren.',
    ingilizceAnlam: 'The Exalter, The Elevator of Ranks.',
    ebced: 351,
  ),
  EsmaItem(
    sira: 25,
    arapca: 'الْمُعِزُّ',
    okunusu: 'El-Muizz',
    turkceAnlam: 'Dilediğine izzet, şeref ve üstünlük veren.',
    ingilizceAnlam: 'The Honourer, The Bestower of Honor.',
    ebced: 117,
  ),
  EsmaItem(
    sira: 26,
    arapca: 'الْمُذِلُّ',
    okunusu: 'El-Müzill',
    turkceAnlam: 'Dilediğini zillete düşüren, hor ve hakir kılan.',
    ingilizceAnlam: 'The Dishonourer, The Humiliator.',
    ebced: 770,
  ),
  EsmaItem(
    sira: 27,
    arapca: 'السَّمِيعُ',
    okunusu: "Es-Semî'",
    turkceAnlam: 'Gizli ve açık her sesi, her duayı hakkıyla işiten.',
    ingilizceAnlam: 'The All-Hearing.',
    ebced: 180,
  ),
  EsmaItem(
    sira: 28,
    arapca: 'الْبَصِيرُ',
    okunusu: 'El-Basîr',
    turkceAnlam: 'Her şeyi en ince ayrıntısına kadar gören.',
    ingilizceAnlam: 'The All-Seeing.',
    ebced: 302,
  ),
  EsmaItem(
    sira: 29,
    arapca: 'الْحَكَمُ',
    okunusu: 'El-Hakem',
    turkceAnlam: 'Mutlak hüküm ve adalet sahibi, son hükmü veren.',
    ingilizceAnlam: 'The Judge, The Arbitrator of Ultimate Truth.',
    ebced: 68,
  ),
  EsmaItem(
    sira: 30,
    arapca: 'الْعَدْلُ',
    okunusu: 'El-Adl',
    turkceAnlam: 'Mutlak adalet sahibi, asla zulmetmeyen.',
    ingilizceAnlam: 'The Utterly Just.',
    ebced: 104,
  ),
  EsmaItem(
    sira: 31,
    arapca: 'اللَّطِيفُ',
    okunusu: 'El-Latîf',
    turkceAnlam: 'En ince işlerin hikmetini bilen, lütuf ve ihsanı bol olan.',
    ingilizceAnlam: 'The Subtle One, The Most Gentle.',
    ebced: 129,
  ),
  EsmaItem(
    sira: 32,
    arapca: 'الْخَبِيرُ',
    okunusu: 'El-Habîr',
    turkceAnlam: 'Her şeyin iç yüzünden ve gizli taraflarından haberdar olan.',
    ingilizceAnlam: 'The All-Aware.',
    ebced: 812,
  ),
  EsmaItem(
    sira: 33,
    arapca: 'الْحَلِيمُ',
    okunusu: 'El-Halîm',
    turkceAnlam: 'Kullarına yumuşak davranan, cezalandırmakta acele etmeyen.',
    ingilizceAnlam: 'The Forbearing, The Indulgent.',
    ebced: 88,
  ),
  EsmaItem(
    sira: 34,
    arapca: 'الْعَظِيمُ',
    okunusu: 'El-Azîm',
    turkceAnlam: 'Zâtı ve sıfatları pek yüce ve ulu olan.',
    ingilizceAnlam: 'The Magnificent, The Supreme.',
    ebced: 1020,
  ),
  EsmaItem(
    sira: 35,
    arapca: 'الْغَفُورُ',
    okunusu: 'El-Gafûr',
    turkceAnlam: 'Affı ve mağfireti sınırsız olan.',
    ingilizceAnlam: 'The Great Forgiver, The All-Forgiving.',
    ebced: 1286,
  ),
  EsmaItem(
    sira: 36,
    arapca: 'الشَّكُورُ',
    okunusu: 'Eş-Şekûr',
    turkceAnlam: 'Az iyiliğe bile kat kat karşılık veren.',
    ingilizceAnlam: 'The Most Appreciative, The Rewarder of Thankfulness.',
    ebced: 526,
  ),
  EsmaItem(
    sira: 37,
    arapca: 'الْعَلِيُّ',
    okunusu: 'El-Aliyy',
    turkceAnlam: 'Yücelikte sınırı olmayan, her şeyin üstünde olan.',
    ingilizceAnlam: 'The Most High, The Exalted.',
    ebced: 110,
  ),
  EsmaItem(
    sira: 38,
    arapca: 'الْكَبِيرُ',
    okunusu: 'El-Kebîr',
    turkceAnlam: 'Büyüklüğü kavranamayacak kadar yüce olan.',
    ingilizceAnlam: 'The Most Great, The Incomparably Great.',
    ebced: 232,
  ),
  EsmaItem(
    sira: 39,
    arapca: 'الْحَفِيظُ',
    okunusu: 'El-Hafîz',
    turkceAnlam: 'Her şeyi koruyup gözeten ve amelleri eksiksiz muhafaza eden.',
    ingilizceAnlam: 'The Preserver, The All-Protecting.',
    ebced: 998,
  ),
  EsmaItem(
    sira: 40,
    arapca: 'الْمُقِيتُ',
    okunusu: 'El-Mukît',
    turkceAnlam: 'Her yaratılmışa beden ve ruh gıdasını veren, güç yetiren.',
    ingilizceAnlam: 'The Sustainer, The Nourisher.',
    ebced: 550,
  ),
  EsmaItem(
    sira: 41,
    arapca: 'الْحَسِيبُ',
    okunusu: 'El-Hasîb',
    turkceAnlam: 'Kullarının bütün amellerinin hesabını en ince şekilde gören.',
    ingilizceAnlam: 'The Reckoner, The Sufficient.',
    ebced: 80,
  ),
  EsmaItem(
    sira: 42,
    arapca: 'الْجَلِيلُ',
    okunusu: 'El-Celîl',
    turkceAnlam: 'Celâl, azamet ve ululuk sahibi.',
    ingilizceAnlam: 'The Majestic.',
    ebced: 73,
  ),
  EsmaItem(
    sira: 43,
    arapca: 'الْكَرِيمُ',
    okunusu: 'El-Kerîm',
    turkceAnlam: 'Cömertliği ve keremi sonsuz olan, karşılıksız ikram eden.',
    ingilizceAnlam: 'The Most Generous, The Most Esteemed.',
    ebced: 270,
  ),
  EsmaItem(
    sira: 44,
    arapca: 'الرَّقِيبُ',
    okunusu: 'Er-Rakîb',
    turkceAnlam: 'Bütün varlıkları ve işleri her an gözetim altında tutan.',
    ingilizceAnlam: 'The Watchful, The All-Observant.',
    ebced: 312,
  ),
  EsmaItem(
    sira: 45,
    arapca: 'الْمُجِيبُ',
    okunusu: 'El-Mucîb',
    turkceAnlam: 'Kendisine yönelenlerin dua ve isteklerine icabet eden.',
    ingilizceAnlam: 'The Responsive One, The Answerer of Prayers.',
    ebced: 55,
  ),
  EsmaItem(
    sira: 46,
    arapca: 'الْوَاسِعُ',
    okunusu: "El-Vâsi'",
    turkceAnlam: 'İlmi, rahmeti ve kudreti her şeyi kuşatan.',
    ingilizceAnlam: 'The All-Encompassing, The Boundless.',
    ebced: 137,
  ),
  EsmaItem(
    sira: 47,
    arapca: 'الْحَكِيمُ',
    okunusu: 'El-Hakîm',
    turkceAnlam: 'Her işi ve emri hikmetli, yerli yerinde olan.',
    ingilizceAnlam: 'The All-Wise.',
    ebced: 78,
  ),
  EsmaItem(
    sira: 48,
    arapca: 'الْوَدُودُ',
    okunusu: 'El-Vedûd',
    turkceAnlam: 'İyi kullarını çok seven ve sevilmeye en lâyık olan.',
    ingilizceAnlam: 'The Most Loving.',
    ebced: 20,
  ),
  EsmaItem(
    sira: 49,
    arapca: 'الْمَجِيدُ',
    okunusu: 'El-Mecîd',
    turkceAnlam: 'Şanı yüce, kerem ve ihsanı sonsuz olan.',
    ingilizceAnlam: 'The Glorious, The Most Honorable.',
    ebced: 57,
  ),
  EsmaItem(
    sira: 50,
    arapca: 'الْبَاعِثُ',
    okunusu: 'El-Bâis',
    turkceAnlam: 'Ölüleri yeniden dirilten, peygamberler gönderen.',
    ingilizceAnlam: 'The Resurrector, The Awakener.',
    ebced: 573,
  ),
  EsmaItem(
    sira: 51,
    arapca: 'الشَّهِيدُ',
    okunusu: 'Eş-Şehîd',
    turkceAnlam: 'Her şeye şahit olan, her yerde hazır ve nâzır bulunan.',
    ingilizceAnlam: 'The All-Witnessing.',
    ebced: 319,
  ),
  EsmaItem(
    sira: 52,
    arapca: 'الْحَقُّ',
    okunusu: 'El-Hakk',
    turkceAnlam: 'Varlığı hiç değişmeden duran gerçek, hakkın kendisi.',
    ingilizceAnlam: 'The Absolute Truth.',
    ebced: 108,
  ),
  EsmaItem(
    sira: 53,
    arapca: 'الْوَكِيلُ',
    okunusu: 'El-Vekîl',
    turkceAnlam: 'Kendisine güvenip dayananların işlerini en iyi yoluna koyan.',
    ingilizceAnlam: 'The Trustee, The Disposer of Affairs.',
    ebced: 66,
  ),
  EsmaItem(
    sira: 54,
    arapca: 'الْقَوِيُّ',
    okunusu: 'El-Kaviyy',
    turkceAnlam: 'Gücü ve kuvveti sınırsız olan, asla yorulmayan.',
    ingilizceAnlam: 'The All-Strong.',
    ebced: 116,
  ),
  EsmaItem(
    sira: 55,
    arapca: 'الْمَتِينُ',
    okunusu: 'El-Metîn',
    turkceAnlam: 'Kuvveti çok şiddetli, sarsılmaz ve sağlam olan.',
    ingilizceAnlam: 'The Firm One, The Steadfast.',
    ebced: 500,
  ),
  EsmaItem(
    sira: 56,
    arapca: 'الْوَلِيُّ',
    okunusu: 'El-Veliyy',
    turkceAnlam: 'Müminlerin dostu, yardımcısı ve koruyucusu.',
    ingilizceAnlam: 'The Protecting Friend, The Patron and Helper.',
    ebced: 46,
  ),
  EsmaItem(
    sira: 57,
    arapca: 'الْحَمِيدُ',
    okunusu: 'El-Hamîd',
    turkceAnlam: 'Bütün övgülere lâyık, her halükârda hamd edilen.',
    ingilizceAnlam: 'The Praiseworthy.',
    ebced: 62,
  ),
  EsmaItem(
    sira: 58,
    arapca: 'الْمُحْصِي',
    okunusu: 'El-Muhsî',
    turkceAnlam: 'Her şeyin sayısını ve miktarını tek tek bilen.',
    ingilizceAnlam: 'The Accounter, The All-Enumerating.',
    ebced: 148,
  ),
  EsmaItem(
    sira: 59,
    arapca: 'الْمُبْدِئُ',
    okunusu: "El-Mübdi'",
    turkceAnlam: 'Mahlûkatı örneksiz ve maddesiz olarak ilk defa yaratan.',
    ingilizceAnlam: 'The Originator, The Initiator of Creation.',
    ebced: 56,
  ),
  EsmaItem(
    sira: 60,
    arapca: 'الْمُعِيدُ',
    okunusu: 'El-Muîd',
    turkceAnlam: 'Yaratılmışları öldükten sonra tekrar dirilten.',
    ingilizceAnlam: 'The Restorer, The Reinstater.',
    ebced: 124,
  ),
  EsmaItem(
    sira: 61,
    arapca: 'الْمُحْيِي',
    okunusu: 'El-Muhyî',
    turkceAnlam: 'Canlılara hayat ve can veren, kalpleri imanla dirilten.',
    ingilizceAnlam: 'The Giver of Life.',
    ebced: 68,
  ),
  EsmaItem(
    sira: 62,
    arapca: 'الْمُمِيتُ',
    okunusu: 'El-Mümît',
    turkceAnlam: 'Her canlıya ölümü tattıran, ölümü yaratan.',
    ingilizceAnlam: 'The Creator of Death, The Bringer of Death.',
    ebced: 490,
  ),
  EsmaItem(
    sira: 63,
    arapca: 'الْحَيُّ',
    okunusu: 'El-Hayy',
    turkceAnlam: 'Ezelî ve ebedî olarak diri olan, hayat sahibi.',
    ingilizceAnlam: 'The Ever-Living.',
    ebced: 18,
  ),
  EsmaItem(
    sira: 64,
    arapca: 'الْقَيُّومُ',
    okunusu: 'El-Kayyûm',
    turkceAnlam: 'Kendi kendine var olan, bütün kâinatı ayakta tutan.',
    ingilizceAnlam: 'The Self-Subsisting, The Sustainer of All Existence.',
    ebced: 156,
  ),
  EsmaItem(
    sira: 65,
    arapca: 'الْوَاجِدُ',
    okunusu: 'El-Vâcid',
    turkceAnlam: 'Hiçbir şeye muhtaç olmayan, dilediğini her an bulan.',
    ingilizceAnlam: 'The Finder, The Perceiver, The Resourceful.',
    ebced: 14,
  ),
  EsmaItem(
    sira: 66,
    arapca: 'الْمَاجِدُ',
    okunusu: 'El-Mâcid',
    turkceAnlam: 'Şanı yüce, keremi ve cömertliği pek büyük olan.',
    ingilizceAnlam: 'The Illustrious, The Noble.',
    ebced: 48,
  ),
  EsmaItem(
    sira: 67,
    arapca: 'الْوَاحِدُ',
    okunusu: 'El-Vâhid',
    turkceAnlam: 'Zâtında, sıfatlarında ve fiillerinde tek olup ortağı olmayan.',
    ingilizceAnlam: 'The One, The Unique Without Partner.',
    ebced: 19,
  ),
  EsmaItem(
    sira: 68,
    arapca: 'الصَّمَدُ',
    okunusu: 'Es-Samed',
    turkceAnlam: 'Her şey kendisine muhtaç olup kendisi hiçbir şeye muhtaç olmayan.',
    ingilizceAnlam: 'The Eternal Refuge, The Self-Sufficient.',
    ebced: 134,
  ),
  EsmaItem(
    sira: 69,
    arapca: 'الْقَادِرُ',
    okunusu: 'El-Kâdir',
    turkceAnlam: 'Dilediği her şeyi dilediği gibi yapmaya gücü yeten.',
    ingilizceAnlam: 'The All-Powerful, The Able.',
    ebced: 305,
  ),
  EsmaItem(
    sira: 70,
    arapca: 'الْمُقْتَدِرُ',
    okunusu: 'El-Muktedir',
    turkceAnlam: 'Kuvvet ve kudret sahipleri üzerinde dilediği gibi tasarruf eden.',
    ingilizceAnlam: 'The Omnipotent, The Determiner of All Power.',
    ebced: 744,
  ),
  EsmaItem(
    sira: 71,
    arapca: 'الْمُقَدِّمُ',
    okunusu: 'El-Mukaddim',
    turkceAnlam: 'Dilediğini öne geçiren, ilerletip yükselten.',
    ingilizceAnlam: 'The Expediter, He Who Brings Forward.',
    ebced: 184,
  ),
  EsmaItem(
    sira: 72,
    arapca: 'الْمُؤَخِّرُ',
    okunusu: 'El-Muahhir',
    turkceAnlam: 'Dilediğini hikmeti gereği geriye bırakan, erteleyen.',
    ingilizceAnlam: 'The Delayer, He Who Puts Back.',
    ebced: 846,
  ),
  EsmaItem(
    sira: 73,
    arapca: 'الْأَوَّلُ',
    okunusu: 'El-Evvel',
    turkceAnlam: 'Başlangıcı olmayan, her şeyden önce var olan.',
    ingilizceAnlam: 'The First, Without Beginning.',
    ebced: 37,
  ),
  EsmaItem(
    sira: 74,
    arapca: 'الْآخِرُ',
    okunusu: 'El-Âhir',
    turkceAnlam: 'Sonu olmayan, her şeyden sonra da baki kalan.',
    ingilizceAnlam: 'The Last, Without End.',
    ebced: 801,
  ),
  EsmaItem(
    sira: 75,
    arapca: 'الظَّاهِرُ',
    okunusu: 'Ez-Zâhir',
    turkceAnlam: 'Varlığı ve birliği sayısız delille apaçık görünen.',
    ingilizceAnlam: 'The Manifest, The Evident.',
    ebced: 1106,
  ),
  EsmaItem(
    sira: 76,
    arapca: 'الْبَاطِنُ',
    okunusu: 'El-Bâtın',
    turkceAnlam: 'Zâtı duyularla idrak edilemeyen, gizli her şeyi bilen.',
    ingilizceAnlam: 'The Hidden One, The Innermost.',
    ebced: 62,
  ),
  EsmaItem(
    sira: 77,
    arapca: 'الْوَالِي',
    okunusu: 'El-Vâlî',
    turkceAnlam: 'Bütün kâinatı tek başına yöneten ve idare eden.',
    ingilizceAnlam: 'The Sole Governor, The Patron.',
    ebced: 47,
  ),
  EsmaItem(
    sira: 78,
    arapca: 'الْمُتَعَالِي',
    okunusu: 'El-Müteâlî',
    turkceAnlam: 'Yaratılmışların sıfatlarından münezzeh, son derece yüce.',
    ingilizceAnlam: 'The Self-Exalted, The Most High.',
    ebced: 551,
  ),
  EsmaItem(
    sira: 79,
    arapca: 'الْبَرُّ',
    okunusu: 'El-Berr',
    turkceAnlam: 'Kullarına karşı iyilik, lütuf ve merhameti çok olan.',
    ingilizceAnlam: 'The Source of All Goodness, The Kind.',
    ebced: 202,
  ),
  EsmaItem(
    sira: 80,
    arapca: 'التَّوَّابُ',
    okunusu: 'Et-Tevvâb',
    turkceAnlam: 'Tövbeleri kabul edip günahları bağışlayan.',
    ingilizceAnlam: 'The Ever-Relenting, The Accepter of Repentance.',
    ebced: 409,
  ),
  EsmaItem(
    sira: 81,
    arapca: 'الْمُنْتَقِمُ',
    okunusu: 'El-Müntakim',
    turkceAnlam: 'Suçlulara ve zalimlere hak ettikleri cezayı veren.',
    ingilizceAnlam: 'The Avenger, Who Retributes with Justice.',
    ebced: 630,
  ),
  EsmaItem(
    sira: 82,
    arapca: 'الْعَفُوُّ',
    okunusu: 'El-Afüvv',
    turkceAnlam: 'Affı çok olan, günahları silip yok eden.',
    ingilizceAnlam: 'The Pardoner, The Effacer of Sins.',
    ebced: 156,
  ),
  EsmaItem(
    sira: 83,
    arapca: 'الرَّؤُوفُ',
    okunusu: 'Er-Raûf',
    turkceAnlam: 'Çok şefkatli, pek merhametli ve esirgeyen.',
    ingilizceAnlam: 'The Most Kind, The Compassionate.',
    ebced: 286,
  ),
  EsmaItem(
    sira: 84,
    arapca: 'مَالِكُ الْمُلْكِ',
    okunusu: "Mâlikü'l-Mülk",
    turkceAnlam: 'Bütün mülkün ebedî ve mutlak sahibi.',
    ingilizceAnlam: 'The Master of All Dominion, Owner of Sovereignty.',
    ebced: 212,
  ),
  EsmaItem(
    sira: 85,
    arapca: 'ذُو الْجَلَالِ وَالْإِكْرَامِ',
    okunusu: "Zü'l-Celâli ve'l-İkrâm",
    turkceAnlam: 'Hem büyüklük ve azamet, hem de sınırsız ikram sahibi.',
    ingilizceAnlam: 'The Lord of Majesty and Generosity.',
    ebced: 1100,
  ),
  EsmaItem(
    sira: 86,
    arapca: 'الْمُقْسِطُ',
    okunusu: 'El-Muksit',
    turkceAnlam: 'Bütün işlerini denk, adaletle ve yerli yerinde yapan.',
    ingilizceAnlam: 'The Equitable, The Just One.',
    ebced: 209,
  ),
  EsmaItem(
    sira: 87,
    arapca: 'الْجَامِعُ',
    okunusu: "El-Câmi'",
    turkceAnlam: 'Kıyamet günü bütün mahlûkatı bir araya toplayan.',
    ingilizceAnlam: 'The Gatherer, The Unifier.',
    ebced: 114,
  ),
  EsmaItem(
    sira: 88,
    arapca: 'الْغَنِيُّ',
    okunusu: 'El-Ganiyy',
    turkceAnlam: 'Gerçek zenginlik sahibi, hiçbir şeye muhtaç olmayan.',
    ingilizceAnlam: 'The Self-Sufficient, The All-Rich.',
    ebced: 1060,
  ),
  EsmaItem(
    sira: 89,
    arapca: 'الْمُغْنِي',
    okunusu: 'El-Mugnî',
    turkceAnlam: 'Dilediğini zengin kılıp ihtiyaçtan kurtaran.',
    ingilizceAnlam: 'The Enricher, The Fulfiller of Needs.',
    ebced: 1100,
  ),
  EsmaItem(
    sira: 90,
    arapca: 'الْمَانِعُ',
    okunusu: "El-Mâni'",
    turkceAnlam: 'Dilemediği şeylerin gerçekleşmesine engel olan.',
    ingilizceAnlam: 'The Preventer of Harm, The Withholder.',
    ebced: 161,
  ),
  EsmaItem(
    sira: 91,
    arapca: 'الضَّارُّ',
    okunusu: 'Ed-Dârr',
    turkceAnlam: 'Hikmeti gereği elem ve zarar verici şeyleri yaratan.',
    ingilizceAnlam: 'The Distresser, Who Allows Harm in Wisdom.',
    ebced: 1001,
  ),
  EsmaItem(
    sira: 92,
    arapca: 'النَّافِعُ',
    okunusu: "En-Nâfi'",
    turkceAnlam: 'Fayda ve hayır veren şeyleri yaratan.',
    ingilizceAnlam: 'The Propitious, The Creator of Benefit.',
    ebced: 201,
  ),
  EsmaItem(
    sira: 93,
    arapca: 'النُّورُ',
    okunusu: 'En-Nûr',
    turkceAnlam: 'Âlemleri ve gönülleri nuruyla aydınlatan.',
    ingilizceAnlam: 'The Light of the Heavens and the Earth.',
    ebced: 256,
  ),
  EsmaItem(
    sira: 94,
    arapca: 'الْهَادِي',
    okunusu: 'El-Hâdî',
    turkceAnlam: 'Hidayet veren, kullarını doğru yola ileten.',
    ingilizceAnlam: 'The Guide to the Straight Path.',
    ebced: 20,
  ),
  EsmaItem(
    sira: 95,
    arapca: 'الْبَدِيعُ',
    okunusu: "El-Bedî'",
    turkceAnlam: 'Eşi ve benzeri olmadan hayret verici güzellikte yaratan.',
    ingilizceAnlam: 'The Incomparable Originator.',
    ebced: 86,
  ),
  EsmaItem(
    sira: 96,
    arapca: 'الْبَاقِي',
    okunusu: 'El-Bâkî',
    turkceAnlam: 'Varlığının sonu olmayan, ebediyen kalıcı olan.',
    ingilizceAnlam: 'The Everlasting, The Eternal.',
    ebced: 113,
  ),
  EsmaItem(
    sira: 97,
    arapca: 'الْوَارِثُ',
    okunusu: 'El-Vâris',
    turkceAnlam: 'Bütün mülk ve varlıkların gerçek sahibi ve son vârisi.',
    ingilizceAnlam: 'The Inheritor of All Things.',
    ebced: 707,
  ),
  EsmaItem(
    sira: 98,
    arapca: 'الرَّشِيدُ',
    okunusu: 'Er-Reşîd',
    turkceAnlam: 'Bütün işleri hikmetle sonuçlandıran, doğru yolu gösteren.',
    ingilizceAnlam: 'The Guide to the Right Path, The Unerring.',
    ebced: 514,
  ),
  EsmaItem(
    sira: 99,
    arapca: 'الصَّبُورُ',
    okunusu: 'Es-Sabûr',
    turkceAnlam: 'Çok sabırlı olan, cezalandırmakta acele etmeyen.',
    ingilizceAnlam: 'The Most Patient, The Timeless.',
    ebced: 298,
  ),
];

class EsmaulHusnaPage extends StatefulWidget {
  final ValueChanged<String>? onZikirSecildi;

  const EsmaulHusnaPage({super.key, this.onZikirSecildi});

  @override
  State<EsmaulHusnaPage> createState() => _EsmaulHusnaPageState();
}

class _EsmaulHusnaPageState extends State<EsmaulHusnaPage> {
  static const Duration _aramaGecikmesi = Duration(milliseconds: 120);

  final TextEditingController _aramaController = TextEditingController();
  final ValueNotifier<bool> _aramaDoluNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _sadeceFavorilerNotifier = ValueNotifier<bool>(
    false,
  );
  final ValueNotifier<Set<int>> _favorilerNotifier = ValueNotifier<Set<int>>(
    const <int>{},
  );
  final ValueNotifier<List<EsmaItem>> _listeNotifier =
      ValueNotifier<List<EsmaItem>>(esmaulHusnaListesi);

  late final Future<void> _favoriYuklemeFuture;
  Timer? _aramaDebounce;
  String _arama = '';
  String _dilKodu = LanguageManager.current;

  @override
  void initState() {
    super.initState();
    _dilKodu = LanguageManager.current;
    LanguageManager.activeLanguage.addListener(_dilDegisti);
    _listeyiGuncelle();
    _favoriYuklemeFuture = _favorileriYukle();
  }

  @override
  void dispose() {
    _aramaDebounce?.cancel();
    LanguageManager.activeLanguage.removeListener(_dilDegisti);
    _aramaController.dispose();
    _aramaDoluNotifier.dispose();
    _sadeceFavorilerNotifier.dispose();
    _favorilerNotifier.dispose();
    _listeNotifier.dispose();
    super.dispose();
  }

  void _dilDegisti() {
    final yeniDil = LanguageManager.current;
    if (yeniDil == _dilKodu) return;
    _dilKodu = yeniDil;
    _listeyiGuncelle();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _favorileriYukle() async {
    final yuklenen = <int>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      final kayitli = prefs.getStringList(favoriEsmalarKey) ?? const <String>[];
      for (final oge in kayitli) {
        final sira = int.tryParse(oge);
        if (sira != null && sira >= 1 && sira <= 99) {
          yuklenen.add(sira);
        }
      }
    } catch (e) {
      debugPrint('Esma favorileri yüklenemedi: $e');
    }
    if (!mounted) return;
    _favorilerNotifier.value = yuklenen;
    if (_sadeceFavorilerNotifier.value) {
      _listeyiGuncelle();
    }
  }

  Future<void> _favoriYazmaSirasi = Future<void>.value();

  Future<bool> _favoriDegistir(int sira) async {
    try {
      await _favoriYuklemeFuture;
    } catch (_) {}
    if (!mounted) return false;
    final yeni = Set<int>.from(_favorilerNotifier.value);
    final eklendi = !yeni.contains(sira);
    if (eklendi) {
      yeni.add(sira);
    } else {
      yeni.remove(sira);
    }
    _favorilerNotifier.value = yeni;
    if (_sadeceFavorilerNotifier.value) {
      _listeyiGuncelle();
    }
    final sirali = yeni.toList()..sort();
    _favoriYazmaSirasi = _favoriYazmaSirasi.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(
          favoriEsmalarKey,
          sirali.map((e) => e.toString()).toList(),
        );
      } catch (e) {
        debugPrint('Esma favorileri kaydedilemedi: $e');
      }
    });
    await _favoriYazmaSirasi;
    return eklendi;
  }

  void _aramaDegisti(String deger) {
    _arama = deger;
    final dolu = deger.isNotEmpty;
    if (_aramaDoluNotifier.value != dolu) {
      _aramaDoluNotifier.value = dolu;
    }
    _aramaDebounce?.cancel();
    if (deger.trim().isEmpty) {
      _listeyiGuncelle();
      return;
    }
    _aramaDebounce = Timer(_aramaGecikmesi, () {
      if (!mounted) return;
      _listeyiGuncelle();
    });
  }

  void _aramayiTemizle() {
    _aramaDebounce?.cancel();
    _aramaController.clear();
    _arama = '';
    _aramaDoluNotifier.value = false;
    _listeyiGuncelle();
  }

  void _aramayiHemenUygula(String _) {
    _aramaDebounce?.cancel();
    _listeyiGuncelle();
  }

  void _sekmeDegistir(bool sadeceFavoriler) {
    if (_sadeceFavorilerNotifier.value == sadeceFavoriler) return;
    _sadeceFavorilerNotifier.value = sadeceFavoriler;
    _listeyiGuncelle();
  }

  static String _normalize(String metin) {
    final sb = StringBuffer();
    for (final rune in metin.runes) {
      if ((rune >= 0x064B && rune <= 0x065F) ||
          rune == 0x0670 ||
          rune == 0x0640) {
        continue;
      }
      if (rune == 0x27 ||
          rune == 0x2018 ||
          rune == 0x2019 ||
          rune == 0x02BC) {
        continue;
      }
      final ch = String.fromCharCode(rune);
      switch (ch) {
        case 'أ':
        case 'إ':
        case 'آ':
        case 'ٱ':
          sb.write('ا');
          break;
        case 'ة':
          sb.write('ه');
          break;
        case 'ى':
        case 'ی':
          sb.write('ي');
          break;
        case 'ک':
          sb.write('ك');
          break;
        case 'İ':
        case 'I':
        case 'ı':
        case 'î':
        case 'Î':
          sb.write('i');
          break;
        case 'â':
        case 'Â':
        case 'á':
        case 'à':
          sb.write('a');
          break;
        case 'û':
        case 'Û':
        case 'ü':
        case 'Ü':
          sb.write('u');
          break;
        case 'ö':
        case 'Ö':
          sb.write('o');
          break;
        case 'ğ':
        case 'Ğ':
          sb.write('g');
          break;
        case 'ş':
        case 'Ş':
          sb.write('s');
          break;
        case 'ç':
        case 'Ç':
          sb.write('c');
          break;
        case '\u0307':
          break;
        default:
          sb.write(ch.toLowerCase());
      }
    }
    return sb.toString();
  }

  static final List<String> _temelAramaIndeksi = esmaulHusnaListesi
      .map(
        (esma) =>
            '${esma.sira}\n${_normalize(esma.okunusu)}\n${_normalize(esma.arapca)}\n${_normalize(esma.turkceAnlam)}\n${_normalize(esma.ingilizceAnlam)}',
      )
      .toList(growable: false);

  static final Map<String, List<String>> _dilAramaIndeksi = {};

  static List<String> _aktifDilIndeksi(String dilKodu) {
    return _dilAramaIndeksi.putIfAbsent(
      dilKodu,
      () => esmaulHusnaListesi
          .map((esma) => _normalize(esma.anlam(dilKodu)))
          .toList(growable: false),
    );
  }

  void _listeyiGuncelle() {
    final sadeceFavoriler = _sadeceFavorilerNotifier.value;
    final normArama = _normalize(_arama.trim());
    if (!sadeceFavoriler && normArama.isEmpty) {
      _listeNotifier.value = esmaulHusnaListesi;
      return;
    }

    final favoriler = _favorilerNotifier.value;
    final dilIndeksi = _aktifDilIndeksi(_dilKodu);
    final sonuc = <EsmaItem>[];
    for (var i = 0; i < esmaulHusnaListesi.length; i++) {
      final esma = esmaulHusnaListesi[i];
      if (sadeceFavoriler && !favoriler.contains(esma.sira)) {
        continue;
      }
      if (normArama.isEmpty) {
        sonuc.add(esma);
        continue;
      }
      if (_temelAramaIndeksi[i].contains(normArama) ||
          dilIndeksi[i].contains(normArama)) {
        sonuc.add(esma);
      }
    }
    _listeNotifier.value = sonuc;
  }

  Future<void> _detayAc(EsmaItem esma) async {
    final secimCallback = widget.onZikirSecildi;
    await showAppSheet<void>(
      context: context,
      title: esma.okunusu,
      subtitle: '${esma.sira} / 99 — ${ceviri('esma_baslik')}',
      heightFactor: 0.72,
      builder: (sheetContext) {
        var kapandi = false;
        return _EsmaDetaySheetIcerigi(
          esma: esma,
          favorilerNotifier: _favorilerNotifier,
          onFavoriDegistir: () => _favoriDegistir(esma.sira),
          onZikreBasla: secimCallback == null
              ? null
              : () {
                  if (kapandi) return;
                  kapandi = true;
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                  if (mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                  secimCallback(esma.okunusu);
                },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final stiller = _EsmaKartStilleri.guncel();
    final ebcedEtiketi = ceviri('esma_ebced');
    final favoriEkleEtiketi = ceviri('favori_ekle');
    final favoriCikarEtiketi = ceviri('favori_cikar');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        title: Text(ceviri('esma_baslik'), textDirection: metinYonu),
        actions: [
          IconButton(
            key: const Key('esma_bilgi_buton'),
            tooltip: ceviri('bilgi'),
            onPressed: () => KavramBilgi.goster(context, 'ebced'),
            icon: const Icon(
              Icons.help_outline_rounded,
              color: AppColors.textSecondary,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
            child: Center(
              child: ValueListenableBuilder<List<EsmaItem>>(
                valueListenable: _listeNotifier,
                builder: (context, liste, _) {
                  return Text(
                    '${liste.length} / 99',
                    textDirection: TextDirection.ltr,
                    style: _EsmaKartStilleri.sayacMetinStili,
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: AppBackground(
        showKaaba: false,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                child: TextField(
                  key: const ValueKey('esma_arama_alani'),
                  controller: _aramaController,
                  textDirection: metinYonu,
                  style: const TextStyle(color: AppColors.textPrimary),
                  onChanged: _aramaDegisti,
                  onSubmitted: _aramayiHemenUygula,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.surfaceElevated,
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    hintText: ceviri('esma_ara'),
                    hintTextDirection: metinYonu,
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: ValueListenableBuilder<bool>(
                      valueListenable: _aramaDoluNotifier,
                      builder: (context, dolu, _) {
                        if (!dolu) return const SizedBox.shrink();
                        return IconButton(
                          tooltip: ceviri('temizle'),
                          onPressed: _aramayiTemizle,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: ListenableBuilder(
                  listenable: Listenable.merge([
                    _sadeceFavorilerNotifier,
                    _favorilerNotifier,
                  ]),
                  builder: (context, _) {
                    final sadeceFavoriler = _sadeceFavorilerNotifier.value;
                    final favoriSayisi = _favorilerNotifier.value.length;
                    return DecoratedBox(
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          _EsmaSekme(
                            etiket: ceviri('tum_dualar'),
                            secili: !sadeceFavoriler,
                            onTap: () => _sekmeDegistir(false),
                          ),
                          _EsmaSekme(
                            etiket: ceviri('favoriler'),
                            sayi: favoriSayisi == 0 ? null : favoriSayisi,
                            secili: sadeceFavoriler,
                            onTap: () => _sekmeDegistir(true),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: ValueListenableBuilder<List<EsmaItem>>(
                  valueListenable: _listeNotifier,
                  builder: (context, liste, _) {
                    if (liste.isEmpty) {
                      final favoriBos =
                          _sadeceFavorilerNotifier.value &&
                          _arama.trim().isEmpty;
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                favoriBos
                                    ? Icons.star_outline_rounded
                                    : Icons.search_off_rounded,
                                color: AppColors.textMuted,
                                size: 36,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                favoriBos
                                    ? ceviri('esma_favori_yok')
                                    : ceviri('esma_sonuc_yok'),
                                textDirection: metinYonu,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
                      itemCount: liste.length,
                      cacheExtent: 600,
                      addAutomaticKeepAlives: false,
                      addRepaintBoundaries: true,
                      itemBuilder: (context, index) {
                        final esma = liste[index];
                        return Padding(
                          key: ValueKey<int>(esma.sira),
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _EsmaSatirKarti(
                            esma: esma,
                            dilKodu: _dilKodu,
                            ebcedEtiketi: ebcedEtiketi,
                            favoriEkleEtiketi: favoriEkleEtiketi,
                            favoriCikarEtiketi: favoriCikarEtiketi,
                            stiller: stiller,
                            favorilerNotifier: _favorilerNotifier,
                            onFavoriSec: _favoriDegistir,
                            onKartAc: _detayAc,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EsmaKartStilleri {
  static _EsmaKartStilleri? _onbellek;

  static final List<String> siraMetinleri = List<String>.generate(
    100,
    (i) => '$i',
    growable: false,
  );
  static final List<String> ebcedSayiMetinleri = esmaulHusnaListesi
      .map((e) => '${e.ebced}')
      .toList(growable: false);

  static const TextStyle siraYaziStili = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const TextStyle okunusYaziStili = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle arapcaYaziStili = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.35,
  );
  static const TextStyle anlamYaziStili = TextStyle(
    fontSize: 13.5,
    height: 1.45,
    color: AppColors.textSecondary,
  );
  static const TextStyle ebcedYaziStili = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const TextStyle sayacMetinStili = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  final Color gold;

  const _EsmaKartStilleri._({required this.gold});

  static _EsmaKartStilleri guncel() {
    final g = AppColors.gold;
    final mevcut = _onbellek;
    if (mevcut != null && mevcut.gold == g) {
      return mevcut;
    }
    final yeni = _EsmaKartStilleri._(gold: g);
    _onbellek = yeni;
    return yeni;
  }
}

class _EsmaSekme extends StatelessWidget {
  final String etiket;
  final int? sayi;
  final bool secili;
  final VoidCallback onTap;

  const _EsmaSekme({
    required this.etiket,
    this.sayi,
    required this.secili,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: secili,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.gold.withAlpha(12),
          highlightColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: secili ? AppColors.gold : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    etiket,
                    textDirection: metinYonu,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
                      color: secili ? AppColors.gold : AppColors.textSecondary,
                    ),
                  ),
                ),
                if (sayi != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$sayi',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: secili ? AppColors.gold : AppColors.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EsmaSatirKarti extends StatelessWidget {
  final EsmaItem esma;
  final String dilKodu;
  final String ebcedEtiketi;
  final String favoriEkleEtiketi;
  final String favoriCikarEtiketi;
  final _EsmaKartStilleri stiller;
  final ValueNotifier<Set<int>> favorilerNotifier;
  final Future<bool> Function(int sira) onFavoriSec;
  final Future<void> Function(EsmaItem esma) onKartAc;

  const _EsmaSatirKarti({
    required this.esma,
    required this.dilKodu,
    required this.ebcedEtiketi,
    required this.favoriEkleEtiketi,
    required this.favoriCikarEtiketi,
    required this.stiller,
    required this.favorilerNotifier,
    required this.onFavoriSec,
    required this.onKartAc,
  });

  void _kartTiklandi() => onKartAc(esma);

  @override
  Widget build(BuildContext context) {
    final siraMetni = (esma.sira >= 0 &&
            esma.sira < _EsmaKartStilleri.siraMetinleri.length)
        ? _EsmaKartStilleri.siraMetinleri[esma.sira]
        : '${esma.sira}';
    final ebcedMetni = (esma.sira >= 1 &&
            esma.sira <= _EsmaKartStilleri.ebcedSayiMetinleri.length)
        ? _EsmaKartStilleri.ebcedSayiMetinleri[esma.sira - 1]
        : '${esma.ebced}';

    final darEkran = MediaQuery.sizeOf(context).width < 360;

    return AppCard(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      clipBehavior: Clip.none,
      onTap: _kartTiklandi,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: SizedBox(
              width: 26,
              child: Text(
                siraMetni,
                textDirection: TextDirection.ltr,
                style: _EsmaKartStilleri.siraYaziStili,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (darEkran) ...[
                  Text(
                    esma.okunusu,
                    textDirection: TextDirection.ltr,
                    style: _EsmaKartStilleri.okunusYaziStili,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    esma.arapca,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.start,
                    style: _EsmaKartStilleri.arapcaYaziStili,
                  ),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          esma.okunusu,
                          textDirection: TextDirection.ltr,
                          style: _EsmaKartStilleri.okunusYaziStili,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 132),
                        child: Text(
                          esma.arapca,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.start,
                          style: _EsmaKartStilleri.arapcaYaziStili,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 5),
                Text(
                  esma.anlam(dilKodu),
                  textDirection: metinYonu,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _EsmaKartStilleri.anlamYaziStili,
                ),
                const SizedBox(height: 8),
                Text(
                  '$ebcedEtiketi: $ebcedMetni',
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _EsmaKartStilleri.ebcedYaziStili,
                ),
              ],
            ),
          ),
          _FavoriYildizButonu(
            sira: esma.sira,
            favorilerNotifier: favorilerNotifier,
            gold: stiller.gold,
            favoriEkleEtiketi: favoriEkleEtiketi,
            favoriCikarEtiketi: favoriCikarEtiketi,
            onFavoriSec: onFavoriSec,
          ),
        ],
      ),
    );
  }
}

class _FavoriYildizButonu extends StatelessWidget {
  final int sira;
  final ValueNotifier<Set<int>> favorilerNotifier;
  final Color gold;
  final String favoriEkleEtiketi;
  final String favoriCikarEtiketi;
  final Future<bool> Function(int sira) onFavoriSec;

  const _FavoriYildizButonu({
    required this.sira,
    required this.favorilerNotifier,
    required this.gold,
    required this.favoriEkleEtiketi,
    required this.favoriCikarEtiketi,
    required this.onFavoriSec,
  });

  void _dokunuldu() => onFavoriSec(sira);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ValueListenableBuilder<Set<int>>(
        valueListenable: favorilerNotifier,
        builder: (context, favoriler, _) {
          final favori = favoriler.contains(sira);
          return Semantics(
            button: true,
            selected: favori,
            label: favori ? favoriCikarEtiketi : favoriEkleEtiketi,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _dokunuldu,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  favori ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 21,
                  color: favori ? gold : AppColors.textMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EsmaDetaySheetIcerigi extends StatefulWidget {
  final EsmaItem esma;
  final ValueNotifier<Set<int>> favorilerNotifier;
  final Future<bool> Function() onFavoriDegistir;
  final VoidCallback? onZikreBasla;

  const _EsmaDetaySheetIcerigi({
    required this.esma,
    required this.favorilerNotifier,
    required this.onFavoriDegistir,
    this.onZikreBasla,
  });

  @override
  State<_EsmaDetaySheetIcerigi> createState() => _EsmaDetaySheetIcerigiState();
}

class _EsmaDetaySheetIcerigiState extends State<_EsmaDetaySheetIcerigi> {
  bool _miniSayacAcik = false;
  final ValueNotifier<int> _sayacNotifier = ValueNotifier<int>(0);

  bool get _favori => widget.favorilerNotifier.value.contains(widget.esma.sira);

  @override
  void dispose() {
    _sayacNotifier.dispose();
    super.dispose();
  }

  Future<void> _favoriTiklandi() async {
    try {
      await widget.onFavoriDegistir();
    } catch (e) {
      debugPrint('Esma favorisi değiştirilemedi: $e');
    }
  }

  void _sayaciArtir() {
    if (StorageService.titreximAcik()) {
      HapticFeedback.selectionClick();
    }
    final sonraki = _sayacNotifier.value + 1;
    if (sonraki == widget.esma.ebced && StorageService.titreximAcik()) {
      HapticFeedback.mediumImpact();
    }
    _sayacNotifier.value = sonraki;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        LanguageManager.activeLanguage,
        widget.favorilerNotifier,
      ]),
      builder: (context, _) {
        if (_miniSayacAcik) {
          return _miniSayacGorunumu(context);
        }
        return _detayGorunumu(context, LanguageManager.current);
      },
    );
  }

  Widget _detayGorunumu(BuildContext context, String dilKodu) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Text(
            widget.esma.arapca,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
              height: 1.45,
            ),
          ),
        ),
        const Divider(height: 1),
        const SizedBox(height: AppSpacing.lg),
        Text(
          ceviri('esma_anlam'),
          textDirection: metinYonu,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.esma.anlam(dilKodu),
          textDirection: metinYonu,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textPrimary,
                height: 1.6,
              ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              const Icon(
                Icons.repeat_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  ceviri('esma_zikir_adedi'),
                  textDirection: metinYonu,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                '${widget.esma.ebced}',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _favoriTiklandi,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.borderStrong),
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: Icon(
                  _favori ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 19,
                  color: _favori ? AppColors.gold : AppColors.textSecondary,
                ),
                label: Text(
                  _favori
                      ? ceviri('esma_favorilerde')
                      : ceviri('esma_favorile'),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: FilledButton.icon(
                onPressed: () {
                  if (widget.onZikreBasla != null) {
                    widget.onZikreBasla!();
                  } else {
                    setState(() => _miniSayacAcik = true);
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.background,
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                label: Text(
                  ceviri('esma_zikre_basla'),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              key: const Key('esma_gorsel_kart_buton'),
              tooltip: ceviri('paylas'),
              onPressed: () {
                GorselKartPaylas.goster(
                  context: context,
                  kategori: ceviri('esma_baslik'),
                  baslik: widget.esma.okunusu,
                  baslikYonu: TextDirection.ltr,
                  arapca: widget.esma.arapca,
                  metin: widget.esma.anlam(dilKodu),
                  kaynak:
                      '${widget.esma.sira} / 99 • ${ceviri('esma_ebced')}: ${widget.esma.ebced}',
                );
              },
              style: IconButton.styleFrom(
                side: const BorderSide(color: AppColors.borderStrong),
                minimumSize: const Size(50, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(
                Icons.image_outlined,
                size: 21,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        if (widget.onZikreBasla != null) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            key: const Key('esma_mini_sayac_ac_buton'),
            onPressed: () => setState(() => _miniSayacAcik = true),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.borderStrong),
              minimumSize: const Size(double.infinity, 48),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            icon: const Icon(Icons.touch_app_outlined, size: 18),
            label: Text(
              '${ceviri('esma_ebced')} (${widget.esma.ebced}) • ${ceviri('esma_saymak_icin_dokun')}',
              textDirection: metinYonu,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  Widget _miniSayacGorunumu(BuildContext context) {
    final hedef = widget.esma.ebced > 0 ? widget.esma.ebced : 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
      children: [
        Row(
          children: [
            TextButton.icon(
              onPressed: () => setState(() => _miniSayacAcik = false),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: Text(ceviri('esma_detaylar'), textDirection: metinYonu),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                widget.esma.arapca,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ValueListenableBuilder<int>(
          valueListenable: _sayacNotifier,
          builder: (context, sayac, _) {
            final ilerleme = (sayac / hedef).clamp(0.0, 1.0);
            final tamamlandi = sayac >= hedef;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: ilerleme,
                  minHeight: 5,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.pill),
                  ),
                  color: tamamlandi ? AppColors.success : AppColors.gold,
                  backgroundColor: AppColors.border,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  key: const ValueKey('mini_esma_sayac_buton'),
                  color: AppColors.surfaceElevated,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.lg),
                  ),
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xl,
                  ),
                  onTap: _sayaciArtir,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$sayac',
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.displayMedium
                            ?.copyWith(
                              color: tamamlandi
                                  ? AppColors.success
                                  : AppColors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '/ $hedef',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            tamamlandi
                                ? Icons.check_circle_outline_rounded
                                : Icons.touch_app_outlined,
                            size: 18,
                            color: tamamlandi
                                ? AppColors.success
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              tamamlandi
                                  ? ceviri('esma_hedef_tamam')
                                  : ceviri('esma_saymak_icin_dokun'),
                              textDirection: metinYonu,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: tamamlandi
                                    ? AppColors.success
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _sayacNotifier.value = 0,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.borderStrong),
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  ceviri('sifirla_kisa'),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.background,
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(
                  ceviri('tamam'),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
