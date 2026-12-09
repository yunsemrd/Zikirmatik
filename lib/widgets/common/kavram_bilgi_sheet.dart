import 'package:flutter/material.dart';

import '../../languages.dart';
import '../../theme/app_theme.dart';
import 'app_sheet.dart';

@immutable
class KavramBilgiIcerigi {
  final String baslik;
  final String kategori;
  final String ozet;
  final List<String> maddeler;

  const KavramBilgiIcerigi({
    required this.baslik,
    required this.kategori,
    required this.ozet,
    required this.maddeler,
  });
}

class KavramBilgi {
  KavramBilgi._();

  static const Set<String> konuKimlikleri = {
    'kerahat',
    'ebced',
    'kible',
  };

  static KavramBilgiIcerigi? icerik(String konuId, [String? dilKodu]) {
    final dil = dilKodu ?? LanguageManager.current;
    final konu = _konular[konuId];
    if (konu == null) return null;

    final ceviri = konu.ceviriler[dil] ?? konu.ceviriler['en']!;
    return KavramBilgiIcerigi(
      baslik: ceviri.baslik,
      kategori: _kategoriEtiketi(konu.kategori, dil),
      ozet: ceviri.ozet,
      maddeler: ceviri.maddeler,
    );
  }

  static Future<void> goster(BuildContext context, String konuId) async {
    final veri = icerik(konuId);
    if (veri == null) return;

    await showAppSheet<void>(
      context: context,
      title: veri.baslik,
      subtitle: veri.kategori,
      heightFactor: 0.68,
      builder: (sheetCtx) {
        final altBosluk = MediaQuery.viewPaddingOf(sheetCtx).bottom;
        return Directionality(
          textDirection: metinYonu,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 24 + altBosluk),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  veri.ozet,
                  textDirection: metinYonu,
                  style: Theme.of(sheetCtx).textTheme.bodyLarge?.copyWith(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.6,
                      ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1, color: AppColors.border),
                ),
                for (var i = 0; i < veri.maddeler.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == veri.maddeler.length - 1 ? 0 : 12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 22,
                          child: Text(
                            '${i + 1}.',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                              height: 1.55,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            veri.maddeler[i],
                            textDirection: metinYonu,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.55,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _kategoriEtiketi(String kategori, String dil) {
    return switch (kategori) {
      'namaz_vakit' => switch (dil) {
          'tr' => 'Namaz & Vakitler',
          'ar' => 'الصلاة والأوقات',
          'de' => 'Gebet & Zeiten',
          'fr' => 'Prière & Horaires',
          'ru' => 'Намаз и время',
          'az' => 'Namaz və Vaxtlar',
          'uz' => 'Namoz va Vaqtlar',
          'kk' => 'Намаз және уақыт',
          'fa' => 'نماز و اوقات',
          'ur' => 'نماز اور اوقات',
          'id' => 'Salat & Waktu',
          'ms' => 'Solat & Waktu',
          'es' => 'Oración y Horarios',
          'it' => 'Preghiera e Orari',
          'nl' => 'Gebed & Tijden',
          'bs' => 'Namaz i Vremena',
          'sq' => 'Namazi & Orari',
          _ => 'Prayer & Times',
        },
      'zikir_tesbihat' => switch (dil) {
          'tr' => 'Zikir & Tesbihat',
          'ar' => 'الذكر والتسبيح',
          'de' => 'Dhikr & Tasbihat',
          'fr' => 'Dhikr & Tasbihat',
          'ru' => 'Зикр и тасбихат',
          'az' => 'Zikr və Təsbihat',
          'uz' => 'Zikr va Tasbeh',
          'kk' => 'Зікір және тәсбихат',
          'fa' => 'ذکر و تسبیحات',
          'ur' => 'ذکر اور تسبیحات',
          'id' => 'Zikir & Tasbihat',
          'ms' => 'Zikir & Tasbihat',
          'es' => 'Dhikr y Tasbihat',
          'it' => 'Dhikr e Tasbihat',
          'nl' => 'Dhikr & Tasbihat',
          'bs' => 'Zikr i Tespih',
          'sq' => 'Dhikr & Tesbihat',
          _ => 'Dhikr & Tasbihat',
        },
      'kible' => switch (dil) {
          'tr' => 'Kıble & Pusula',
          'ar' => 'القبلة والبوصلة',
          'de' => 'Qibla & Kompass',
          'fr' => 'Qibla & Boussole',
          'ru' => 'Кибла и компас',
          'az' => 'Qiblə və Kompas',
          'uz' => 'Qibla va Kompas',
          'kk' => 'Қибла және компас',
          'fa' => 'قبله و قطب‌نما',
          'ur' => 'قبلہ اور قطب نما',
          'id' => 'Kiblat & Kompas',
          'ms' => 'Kiblat & Kompas',
          'es' => 'Qibla y Brújula',
          'it' => 'Qibla e Bussola',
          'nl' => 'Qibla & Kompas',
          'bs' => 'Kibla i Kompas',
          'sq' => 'Kibla & Busulla',
          _ => 'Qibla & Compass',
        },
      _ => kategori,
    };
  }
}

class _KavramKonu {
  final String kategori;
  final Map<String, _KavramDilMetni> ceviriler;

  const _KavramKonu({
    required this.kategori,
    required this.ceviriler,
  });
}

class _KavramDilMetni {
  final String baslik;
  final String ozet;
  final List<String> maddeler;

  const _KavramDilMetni({
    required this.baslik,
    required this.ozet,
    required this.maddeler,
  });
}

const Map<String, _KavramKonu> _konular = {
  'kerahat': _KavramKonu(
    kategori: 'namaz_vakit',
    ceviriler: {
      'tr': _KavramDilMetni(
        baslik: 'Kerahat Vakti Nedir? Hangi Namazlar Kılınmaz?',
        ozet:
            'Güneşin doğuşu, tam tepede oluşu (istiva) ve batışı sırasında namaz kılmanın mekruh olduğu üç zaman dilimidir.',
        maddeler: [
          'Sabah Kerahati: Güneş doğmaya başladığı andan itibaren yaklaşık 45 dakika süren vakittir.',
          'Öğle Kerahati: Öğle ezanından önceki yaklaşık 30-45 dakikalık (güneşin tam tepede olduğu istiva) vakittir.',
          'Akşam Kerahati: Akşam ezanından önceki yaklaşık 45 dakikalık vakittir; bu vakitte yalnızca o günün henüz kılınmamış İkindi farzı kılınabilir.',
          'Hüküm: Bu üç vakitte nafile namaz ve sabah/öğle kerahatinde kaza namazı kılınmaz; ancak zikir çekilebilir, dua ve tesbihat yapılabilir.',
        ],
      ),
      'en': _KavramDilMetni(
        baslik: 'What Are Karahah (Disliked) Times for Prayer?',
        ozet:
            'There are three daily intervals (sunrise, solar noon zenith, and sunset) during which performing voluntary or make-up prayers is disliked (makruh).',
        maddeler: [
          'Morning Karahah: Starts at sunrise and lasts approximately 45 minutes.',
          'Noon Karahah: Approximately 30–45 minutes before Dhuhr when the sun is at its zenith.',
          'Evening Karahah: Approximately 45 minutes before Maghrib; only that day’s obligatory Asr prayer may still be performed.',
          'Ruling: Voluntary (nafl) and make-up (qada) prayers are avoided in these windows, while dhikr and supplication are always permissible.',
        ],
      ),
      'ar': _KavramDilMetni(
        baslik: 'ما هي أوقات الكراهة في الصلاة؟',
        ozet:
            'هي ثلاثة أوقات يومية (عند شروق الشمس، وعند استوائها في كبد السماء، وعند غروبها) يُكره فيها أداء النوافل أو قضاء الفوائت.',
        maddeler: [
          'كراهة الصباح: تبدأ من شروق الشمس وتستمر نحو ٤٥ دقيقة.',
          'كراهة الظهر: قبل أذان الظهر بنحو ٣٠-٤٥ دقيقة عند استواء الشمس.',
          'كراهة المساء: قبل أذان المغرب بنحو ٤٥ دقيقة، ولا يُصلى فيها إلا فرض العصر الحاضر.',
          'الحكم: تُجتنب النوافل وقضاء الفوائت في هذه الأوقات، ويجوز الذكر والدعاء والتسبيح.',
        ],
      ),
      'de': _KavramDilMetni(
        baslik: 'Was sind die Karaha-Zeiten (unerwünschte Gebetszeiten)?',
        ozet:
            'Es gibt drei tägliche Zeitspannen (Sonnenaufgang, Sonnenhöchststand und Sonnenuntergang), in denen freiwillige oder nachzuholende Gebete unerwünscht (makruh) sind.',
        maddeler: [
          'Morgen-Karaha: Beginnt bei Sonnenaufgang und dauert etwa 45 Minuten.',
          'Mittags-Karaha: Etwa 30–45 Minuten vor Dhuhr, wenn die Sonne im Zenit steht.',
          'Abend-Karaha: Etwa 45 Minuten vor Maghrib; nur das noch ausstehende Pflichtgebet Asr dieses Tages darf verrichtet werden.',
          'Regel: Freiwillige Gebete und Nachholgebete werden in diesen Zeiten gemieden; Dhikr und Bittgebete sind jederzeit erlaubt.',
        ],
      ),
      'fr': _KavramDilMetni(
        baslik: 'Quels sont les moments déconseillés (Karahah) pour la prière ?',
        ozet:
            'Ce sont trois intervalles quotidiens (lever du soleil, zénith et coucher du soleil) durant lesquels les prières surérogatoires ou de rattrapage sont déconseillées (makrouh).',
        maddeler: [
          'Karahah du matin : commence au lever du soleil et dure environ 45 minutes.',
          'Karahah de midi : environ 30 à 45 minutes avant Dhuhr, lorsque le soleil est au zénith.',
          'Karahah du soir : environ 45 minutes avant Maghrib ; seule la prière obligatoire d’Asr du jour peut encore être accomplie.',
          'Règle : on évite les prières surérogatoires et de rattrapage pendant ces périodes, tandis que le dhikr et l’invocation restent permis.',
        ],
      ),
      'ru': _KavramDilMetni(
        baslik: 'Что такое время карахат (нежелательное время для намаза)?',
        ozet:
            'Это три ежедневных промежутка времени (восход солнца, зенит и закат), в которые совершение дополнительных и пропущенных намазов нежелательно (макрух).',
        maddeler: [
          'Утренний карахат: начинается с восходом солнца и длится около 45 минут.',
          'Полуденный карахат: примерно за 30–45 минут до зухра, когда солнце находится в зените.',
          'Вечерний карахат: примерно за 45 минут до магриба; в это время можно совершить только обязательный намаз аср текущего дня.',
          'Постановление: в эти промежутки не совершают нафиля и каза-намазы, однако поминание Аллаха и дуа разрешены всегда.',
        ],
      ),
      'az': _KavramDilMetni(
        baslik: 'Kərahət vaxtı nədir? Hansı namazlar qılınmaz?',
        ozet:
            'Günəşin doğması, tam zenitdə olması (istiva) və batması zamanı namaz qılmağın məkruh olduğu üç vaxt aralığıdır.',
        maddeler: [
          'Səhər kərahəti: Günəş doğmağa başladığı andan təxminən 45 dəqiqə davam edir.',
          'Günorta kərahəti: Zöhr azanından əvvəlki təxminən 30-45 dəqiqəlik (istiva) vaxtdır.',
          'Axşam kərahəti: Məğrib azanından əvvəlki təxminən 45 dəqiqəlik vaxtdır; bu vaxt yalnız həmin günün qılınmamış Əsr fərzi qılına bilər.',
          'Hökm: Bu üç vaxtda nafilə və qəza namazları qılınmır, lakin zikr, dua və təsbihat etmək olar.',
        ],
      ),
      'uz': _KavramDilMetni(
        baslik: 'Karohat vaqti nima? Qaysi namozlar o‘qilmaydi?',
        ozet:
            'Quyosh chiqishi, qiyom (tik kelishi) va botishi paytida namoz o‘qish makruh bo‘lgan uchta vaqt oralig‘idir.',
        maddeler: [
          'Tonggi karohat: quyosh chiqa boshlaganidan taxminan 45 daqiqa davom etadi.',
          'Peshin karohati: peshin azonidan oldingi taxminan 30–45 daqiqalik (qiyom) vaqt.',
          'Kechki karohat: shom azonidan oldingi taxminan 45 daqiqalik vaqt; bunda faqat o‘sha kunning o‘qilmagan asr farzini o‘qish mumkin.',
          'Hukm: bu uch vaqtda nafl va qazo namozlari o‘qilmaydi, biroq zikr va duo qilish mumkin.',
        ],
      ),
      'kk': _KavramDilMetni(
        baslik: 'Мәкрүһ (кәраһат) уақыты деген не?',
        ozet:
            'Күн шыққан, тас төбеде тұрған (истиуа) және батар кезде намаз оқу мәкрүһ саналатын үш уақыт аралығы.',
        maddeler: [
          'Таңғы мәкрүһ уақыт: күн шыға бастағаннан шамамен 45 минутқа созылады.',
          'Түскі мәкрүһ уақыт: бесін азанынан бұрынғы шамамен 30–45 минуттық (күн тас төбеде тұрған) уақыт.',
          'Кешкі мәкрүһ уақыт: ақшам азанынан бұрынғы шамамен 45 минуттық уақыт; мұнда тек сол күннің оқылмаған екінті парызы оқылады.',
          'Үкім: бұл үш уақытта нәпіл және қаза намаздары оқылмайды, ал зікір мен дұға жасауға болады.',
        ],
      ),
      'fa': _KavramDilMetni(
        baslik: 'اوقات کراهت در نماز چیست؟',
        ozet:
            'سه بازه زمانی روزانه (هنگام طلوع خورشید، استوای ظهر و غروب خورشید) که خواندن نمازهای نافله و قضا در آن مکروه است.',
        maddeler: [
          'کراهت صبح: از آغاز طلوع خورشید به مدت حدود ۴۵ دقیقه ادامه دارد.',
          'کراهت ظهر: حدود ۳۰ تا ۴۵ دقیقه پیش از اذان ظهر هنگام قرار گرفتن خورشید در اوج.',
          'کراهت عصر: حدود ۴۵ دقیقه پیش از اذان مغرب؛ در این زمان تنها می‌توان فرض نماز عصر همان روز را خواند.',
          'حکم: در این سه وقت از نماز نافله و قضا پرهیز می‌شود، اما ذکر و دعا و تسبیحات مجاز است.',
        ],
      ),
      'ur': _KavramDilMetni(
        baslik: 'اوقاتِ مکروہہ کیا ہیں؟ کون سی نمازیں نہیں پڑھی جاتیں؟',
        ozet:
            'دن کے تین اوقات (طلوعِ آفتاب، زوالِ شمس اور غروبِ آفتاب) جن میں نفل اور قضا نماز پڑھنا مکروہ ہے۔',
        maddeler: [
          'صبح کا مکروہ وقت: سورج نکلنے سے تقریباً 45 منٹ تک رہتا ہے۔',
          'دوپہر کا مکروہ وقت: ظہر کی اذان سے تقریباً 30 سے 45 منٹ پہلے استوائے شمس کا وقت۔',
          'شام کا مکروہ وقت: مغرب کی اذان سے تقریباً 45 منٹ پہلے؛ اس میں صرف اسی دن کی فرض عصر پڑھی جا سکتی ہے۔',
          'حکم: ان تین اوقات میں نفل اور قضا نمازیں نہیں پڑھی جاتیں، البتہ ذکر، دعا اور تسبیحات جائز ہیں۔',
        ],
      ),
      'id': _KavramDilMetni(
        baslik: 'Apa Itu Waktu Karahah (Terlarang) untuk Shalat?',
        ozet:
            'Tiga rentang waktu harian (matahari terbit, tepat di atas kepala, dan menjelang terbenam) saat shalat sunnah maupun qadha dimakruhkan.',
        maddeler: [
          'Karahah Pagi: Dimulai sejak matahari terbit selama sekitar 45 menit.',
          'Karahah Siang: Sekitar 30–45 menit sebelum Dzuhur saat matahari berada di titik puncak.',
          'Karahah Sore: Sekitar 45 menit sebelum Maghrib; hanya shalat wajib Ashar hari itu yang masih boleh dikerjakan.',
          'Hukum: Shalat sunnah dan qadha dihindari pada waktu ini, sementara dzikir dan doa tetap diperbolehkan.',
        ],
      ),
      'ms': _KavramDilMetni(
        baslik: 'Apakah Waktu Karahah (Makruh) untuk Solat?',
        ozet:
            'Tiga tempoh harian (matahari terbit, rembang tengah hari, dan matahari terbenam) apabila solat sunat dan qada dimakruhkan.',
        maddeler: [
          'Karahah Pagi: Bermula ketika matahari terbit selama kira-kira 45 minit.',
          'Karahah Tengah Hari: Kira-kira 30–45 minit sebelum Zohor ketika matahari tegak di atas kepala.',
          'Karahah Petang: Kira-kira 45 minit sebelum Maghrib; hanya solat fardu Asar hari tersebut yang belum ditunaikan dibolehkan.',
          'Hukum: Solat sunat dan qada dielakkan pada waktu ini, manakala zikir dan doa sentiasa dibenarkan.',
        ],
      ),
      'es': _KavramDilMetni(
        baslik: '¿Qué son los tiempos de Karahah (desaconsejados) para orar?',
        ozet:
            'Son tres intervalos diarios (amanecer, cenit solar y atardecer) durante los cuales es desaconsejado (makruh) realizar oraciones voluntarias o de recuperación.',
        maddeler: [
          'Karahah de la mañana: comienza al salir el sol y dura unos 45 minutos.',
          'Karahah del mediodía: unos 30–45 minutos antes de Dhuhr cuando el sol está en el cenit.',
          'Karahah de la tarde: unos 45 minutos antes de Maghrib; solo puede realizarse la oración obligatoria de Asr de ese día.',
          'Norma: se evitan las oraciones voluntarias y qada en estas franjas, mientras que el dhikr y la súplica siempre están permitidos.',
        ],
      ),
      'it': _KavramDilMetni(
        baslik: 'Cosa sono i tempi di Karahah (sconsigliati) per la preghiera?',
        ozet:
            'Sono tre intervalli giornalieri (alba, zenit solare e tramonto) in cui è sconsigliato (makruh) eseguire preghiere volontarie o di recupero.',
        maddeler: [
          'Karahah del mattino: inizia all’alba e dura circa 45 minuti.',
          'Karahah di mezzogiorno: circa 30–45 minuti prima di Dhuhr quando il sole è allo zenit.',
          'Karahah della sera: circa 45 minuti prima di Maghrib; è consentita solo la preghiera obbligatoria di Asr del giorno stesso.',
          'Regola: si evitano le preghiere volontarie e qada in queste fasce, mentre dhikr e supplica sono sempre permessi.',
        ],
      ),
      'nl': _KavramDilMetni(
        baslik: 'Wat zijn de Karahah-tijden (afgeraden gebedstijden)?',
        ozet:
            'Drie dagelijkse periodes (zonsopgang, hoogste zonnestand en zonsondergang) waarin vrijwillige of inhaalgebeden afgeraden (makruh) zijn.',
        maddeler: [
          'Ochtend-karahah: begint bij zonsopgang en duurt ongeveer 45 minuten.',
          'Middag-karahah: ongeveer 30–45 minuten vóór Dhuhr wanneer de zon in het zenit staat.',
          'Avond-karahah: ongeveer 45 minuten vóór Maghrib; alleen het verplichte Asr-gebed van die dag mag nog worden verricht.',
          'Regel: vrijwillige en inhaalgebeden worden in deze tijden vermeden; dhikr en smeekbeden zijn altijd toegestaan.',
        ],
      ),
      'bs': _KavramDilMetni(
        baslik: 'Šta su kerahat vremena (nepoželjna vremena za namaz)?',
        ozet:
            'Tri dnevna perioda (izlazak sunca, sunce u zenitu i zalazak sunca) tokom kojih je pokuđeno (mekruh) klanjati nafile i naklanjavati namaze.',
        maddeler: [
          'Jutarnji kerahat: počinje izlaskom sunca i traje oko 45 minuta.',
          'Podnevni kerahat: oko 30–45 minuta prije podne-namaza kada je sunce u zenitu.',
          'Večernji kerahat: oko 45 minuta prije akšama; tada se može klanjati samo ikindija-farz tog dana.',
          'Propis: u ovim vremenima se izbjegavaju nafile i kaza-namazi, dok su zikr i dova uvijek dozvoljeni.',
        ],
      ),
      'sq': _KavramDilMetni(
        baslik: 'Çfarë janë kohët e kerahatit (të papëlqyeshme për namaz)?',
        ozet:
            'Janë tre intervale ditore (lindja e diellit, zeniti dhe perëndimi) gjatë të cilave është e papëlqyeshme (mekruh) falja e namazeve vullnetare ose kaza.',
        maddeler: [
          'Kerahati i mëngjesit: fillon në lindjen e diellit dhe zgjat rreth 45 minuta.',
          'Kerahati i mesditës: rreth 30–45 minuta para Drekës kur dielli është në zenit.',
          'Kerahati i mbrëmjes: rreth 45 minuta para Akshamit; mund të falet vetëm farzi i Ikindisë së asaj dite.',
          'Rregulli: në këto kohë shmangen namazet nafile dhe kaza, ndërsa dhikri dhe lutjet janë gjithmonë të lejuara.',
        ],
      ),
    },
  ),
  'ebced': _KavramKonu(
    kategori: 'zikir_tesbihat',
    ceviriler: {
      'tr': _KavramDilMetni(
        baslik: 'Esmaül Hüsna ve Ebced (Zikir Adedi) Değeri Nedir?',
        ozet:
            'Esmaül Hüsna, Kur’an ve sahih hadislerde geçen Allah’ın 99 güzel ismidir. Ebced değeri ise her ismin Arapça harflerinin geleneksel sayısal karşılıklarının toplamıdır ve o ismin günlük zikir hedef adedi olarak kullanılır.',
        maddeler: [
          'Örnekler: Allâh (66), Er-Rahmân (298), Er-Rahîm (258), El-Fettâh (489), Er-Rezzâk (308), El-Vedûd (20).',
          'Esmaül Hüsna ekranında herhangi bir isme dokunarak Esma mini sayacında ebced değerine doğru sayabilir veya o ismi ana sayaca gönderebilirsin.',
          'Önemli İlke: Zikirde asıl olan kalp huzuru, ihlas ve anlamını tefekkür ederek okumaktır; sayı disiplini alışkanlık kazanmayı kolaylaştırır.',
        ],
      ),
      'en': _KavramDilMetni(
        baslik: 'What Are Asma ul-Husna and Abjad Dhikr Counts?',
        ozet:
            'Asma ul-Husna are the 99 Beautiful Names of Allah. The Abjad value is the traditional numerical sum of the Arabic letters of each Name, commonly used as a daily dhikr target count.',
        maddeler: [
          'Examples: Allah (66), Ar-Rahman (298), Ar-Rahim (258), Al-Fattah (489), Ar-Razzaq (308), Al-Wadud (20).',
          'In Asma ul-Husna, tap any Name to count toward its Abjad value in the Esma mini-counter or send the Name to the main counter.',
        ],
      ),
      'ar': _KavramDilMetni(
        baslik: 'ما هي أسماء الله الحسنى وعدد الذكر؟',
        ozet:
            'أسماء الله الحسنى هي التسعة والتسعون اسماً لله تعالى، ويُستخدم العدد التقليدي لكل اسم كهدف يومي للذكر والتسبيح.',
        maddeler: [
          'أمثلة: الله (٦٦)، الرحمن (٢٩٨)، الرحيم (٢٥٨)، الفتاح (٤٨٩)، الرزاق (٣٠٨).',
          'في صفحة أسماء الله الحسنى يمكنك النقر على أي اسم للعدّ نحو قيمته الأبجدية في العدّاد المصغّر للأسماء أو إرسال الاسم إلى العدّاد الرئيسي.',
        ],
      ),
      'de': _KavramDilMetni(
        baslik: 'Was sind Asma ul-Husna und der Abdschad-Zählwert?',
        ozet:
            'Asma ul-Husna sind die 99 Schönen Namen Allahs. Der Abdschad-Wert ist die traditionelle Zahlensumme der arabischen Buchstaben jedes Namens und dient häufig als tägliches Dhikr-Ziel.',
        maddeler: [
          'Beispiele: Allah (66), Ar-Rahman (298), Ar-Rahim (258), Al-Fattah (489), Ar-Razzaq (308), Al-Wadud (20).',
          'Tippen Sie in Asma ul-Husna auf einen beliebigen Namen, um im Esma-Minizähler bis zu seinem Abdschad-Wert zu zählen oder den Namen an den Hauptzähler zu senden.',
        ],
      ),
      'fr': _KavramDilMetni(
        baslik: 'Que sont les Asma ul-Husna et la valeur Abjad du dhikr ?',
        ozet:
            'Les Asma ul-Husna sont les 99 Beaux Noms d’Allah. La valeur Abjad correspond à la somme numérique traditionnelle des lettres arabes de chaque Nom, utilisée comme objectif quotidien de dhikr.',
        maddeler: [
          'Exemples : Allah (66), Ar-Rahman (298), Ar-Rahim (258), Al-Fattah (489), Ar-Razzaq (308), Al-Wadud (20).',
          'Dans Asma ul-Husna, appuyez sur n’importe quel Nom pour compter vers sa valeur Abjad dans le mini-compteur Esma ou envoyer le Nom vers le compteur principal.',
        ],
      ),
      'ru': _KavramDilMetni(
        baslik: 'Что такое Асма уль-Хусна и числовое значение Абджад?',
        ozet:
            'Асма уль-Хусна — это 99 прекрасных имён Аллаха. Значение Абджад — традиционная числовая сумма арабских букв каждого имени, используемая как дневная цель для зикра.',
        maddeler: [
          'Примеры: Аллах (66), Ар-Рахман (298), Ар-Рахим (258), Аль-Фаттах (489), Ар-Раззак (308), Аль-Вадуд (20).',
          'На экране Асма уль-Хусна нажмите на любое Имя, чтобы вести счёт до его значения Абджад в мини-счётчике Эсма или отправить это Имя на главный счётчик.',
        ],
      ),
      'az': _KavramDilMetni(
        baslik: 'Əsmaül-Hüsna və Əbcəd (zikr sayı) dəyəri nədir?',
        ozet:
            'Əsmaül-Hüsna Allahın 99 gözəl adıdır. Əbcəd dəyəri isə hər adın ərəb hərflərinin ənənəvi rəqəm qarşılıqlarının cəmidir və gündəlik zikr hədəfi kimi istifadə olunur.',
        maddeler: [
          'Nümunələr: Allah (66), Ər-Rəhman (298), Ər-Rəhim (258), Əl-Fəttah (489), Ər-Rəzzaq (308), Əl-Vədud (20).',
          'Əsmaül-Hüsna ekranında istənilən ada toxunaraq Əsma mini sayğacında əbcəd dəyərinə doğru saya və ya həmin adı əsas sayğaca göndərə bilərsiniz.',
        ],
      ),
      'uz': _KavramDilMetni(
        baslik: 'Asmo ul-Husno va Abjad (zikr soni) qiymati nima?',
        ozet:
            'Asmo ul-Husno — Allohning 99 go‘zal ismidir. Abjad qiymati esa har bir ismning arab harflari an’anaviy son yig‘indisi bo‘lib, kunlik zikr maqsadi sifatida qo‘llaniladi.',
        maddeler: [
          'Misollar: Alloh (66), Ar-Rahmon (298), Ar-Rahim (258), Al-Fattoh (489), Ar-Razzoq (308), Al-Vadud (20).',
          'Asmo ul-Husno ekranida istalgan ismga bosib, Asmo mini hisoblagichida uning Abjad qiymatigacha sanashingiz yoki ismni asosiy hisoblagichga yuborishingiz mumkin.',
        ],
      ),
      'kk': _KavramDilMetni(
        baslik: 'Асма ул-Хусна және Абжад (зікір саны) мәні деген не?',
        ozet:
            'Асма ул-Хусна — Алланың 99 көркем есімі. Абжад мәні — әр есімнің араб әріптерінің дәстүрлі сандық қосындысы, күнделікті зікір мақсаты ретінде қолданылады.',
        maddeler: [
          'Мысалдар: Алла (66), Ар-Рахман (298), Ар-Рахим (258), Ал-Фаттах (489), Ар-Раззақ (308), Ал-Уадуд (20).',
          'Асма ул-Хусна экранында кез келген есімді түртіп, Есма мини-есептегішінде оның Абжад мәніне дейін санай аласыз немесе есімді негізгі есептегішке жібере аласыз.',
        ],
      ),
      'fa': _KavramDilMetni(
        baslik: 'اسماء الحسنی و ارزش ابجد (تعداد ذکر) چیست؟',
        ozet:
            'اسماء الحسنی ۹۹ نام نیکوی خداوند است. ارزش ابجد مجموع عددی سنتی حروف عربی هر نام است که معمولاً به‌عنوان هدف روزانه ذکر استفاده می‌شود.',
        maddeler: [
          'نمونه‌ها: الله (۶۶)، الرحمن (۲۹۸)، الرحیم (۲۵۸)، الفتاح (۴۸۹)، الرزاق (۳۰۸)، الودود (۲۰).',
          'در صفحه اسماء الحسنی با لمس هر نام می‌توانید در شمارنده کوچک اسما تا ارزش ابجد آن بشمارید یا آن نام را به شمارنده اصلی بفرستید.',
        ],
      ),
      'ur': _KavramDilMetni(
        baslik: 'اسماء الحسنیٰ اور ابجد (تعدادِ ذکر) کی قدر کیا ہے؟',
        ozet:
            'اسماء الحسنیٰ اللہ تعالیٰ کے 99 خوبصورت نام ہیں۔ ابجد کی قدر ہر نام کے عربی حروف کے روایتی عددی مجموعے کو کہتے ہیں جو روزانہ ذکر کے ہدف کے طور پر استعمال ہوتی ہے۔',
        maddeler: [
          'مثالیں: اللہ (66)، الرحمٰن (298)، الرحیم (258)، الفتاح (489)، الرزاق (308)، الودود (20)۔',
          'اسماء الحسنیٰ میں کسی بھی نام پر ٹیپ کر کے اسماء منی کاؤنٹر میں اس کی ابجد قدر تک گنتی کر سکتے ہیں یا اس نام کو مرکزی کاؤنٹر پر بھیج سکتے ہیں۔',
        ],
      ),
      'id': _KavramDilMetni(
        baslik: 'Apa Itu Asmaul Husna dan Hitungan Dzikir Abjad?',
        ozet:
            'Asmaul Husna adalah 99 Nama Indah Allah. Nilai Abjad merupakan jumlah nilai numerik tradisional dari huruf Arab setiap Nama yang biasa dipakai sebagai target dzikir harian.',
        maddeler: [
          'Contoh: Allah (66), Ar-Rahman (298), Ar-Rahim (258), Al-Fattah (489), Ar-Razzaq (308), Al-Wadud (20).',
          'Di layar Asmaul Husna, ketuk Nama mana pun untuk menghitung menuju nilai Abjad-nya di penghitung mini Esma atau mengirim Nama tersebut ke penghitung utama.',
        ],
      ),
      'ms': _KavramDilMetni(
        baslik: 'Apakah Asmaul Husna dan Bilangan Zikir Abjad?',
        ozet:
            'Asmaul Husna ialah 99 Nama Indah Allah. Nilai Abjad ialah jumlah nilai angka tradisional huruf Arab setiap Nama yang sering digunakan sebagai sasaran zikir harian.',
        maddeler: [
          'Contoh: Allah (66), Ar-Rahman (298), Ar-Rahim (258), Al-Fattah (489), Ar-Razzaq (308), Al-Wadud (20).',
          'Pada skrin Asmaul Husna, ketik mana-mana Nama untuk mengira ke arah nilai Abjadnya dalam pembilang mini Esma atau menghantar Nama itu ke pembilang utama.',
        ],
      ),
      'es': _KavramDilMetni(
        baslik: '¿Qué son los Asma ul-Husna y el valor Abjad del dhikr?',
        ozet:
            'Los Asma ul-Husna son los 99 Hermosos Nombres de Allah. El valor Abjad es la suma numérica tradicional de las letras árabes de cada Nombre, usada como meta diaria de dhikr.',
        maddeler: [
          'Ejemplos: Allah (66), Ar-Rahman (298), Ar-Rahim (258), Al-Fattah (489), Ar-Razzaq (308), Al-Wadud (20).',
          'En Asma ul-Husna, toca cualquier Nombre para contar hacia su valor Abjad en el minicontador Esma o enviar el Nombre al contador principal.',
        ],
      ),
      'it': _KavramDilMetni(
        baslik: 'Cosa sono gli Asma ul-Husna e il conteggio Abjad del dhikr?',
        ozet:
            'Gli Asma ul-Husna sono i 99 Bei Nomi di Allah. Il valore Abjad è la somma numerica tradizionale delle lettere arabe di ciascun Nome, usata come obiettivo giornaliero di dhikr.',
        maddeler: [
          'Esempi: Allah (66), Ar-Rahman (298), Ar-Rahim (258), Al-Fattah (489), Ar-Razzaq (308), Al-Wadud (20).',
          'Nella schermata Asma ul-Husna, tocca qualsiasi Nome per contare verso il suo valore Abjad nel mini-contatore Esma o inviare il Nome al contatore principale.',
        ],
      ),
      'nl': _KavramDilMetni(
        baslik: 'Wat zijn Asma ul-Husna en Abjad-dhikraantallen?',
        ozet:
            'Asma ul-Husna zijn de 99 Schone Namen van Allah. De Abjad-waarde is de traditionele getalswaarde van de Arabische letters van elke Naam, gebruikt als dagelijks dhikr-doel.',
        maddeler: [
          'Voorbeelden: Allah (66), Ar-Rahman (298), Ar-Rahim (258), Al-Fattah (489), Ar-Razzaq (308), Al-Wadud (20).',
          'Tik in Asma ul-Husna op een willekeurige Naam om in de Esma-miniteller naar de Abjad-waarde toe te tellen of om de Naam naar de hoofdteller te sturen.',
        ],
      ),
      'bs': _KavramDilMetni(
        baslik: 'Šta su Esmaul-Husna i ebdžed vrijednost zikra?',
        ozet:
            'Esmaul-Husna su 99 lijepih Allahovih imena. Ebdžed vrijednost je tradicionalni brojčani zbir arapskih harfova svakog imena koji se koristi kao dnevni cilj zikra.',
        maddeler: [
          'Primjeri: Allah (66), Er-Rahman (298), Er-Rahim (258), El-Fettah (489), Er-Rezzak (308), El-Vedud (20).',
          'Na ekranu Esmaul-Husna dodirnite bilo koje ime da brojite do njegove ebdžed vrijednosti u Esma mini-brojaču ili pošaljete ime na glavni brojač.',
        ],
      ),
      'sq': _KavramDilMetni(
        baslik: 'Çfarë janë Esmaul Husna dhe vlera Ebxhed e dhikrit?',
        ozet:
            'Esmaul Husna janë 99 Emrat e Bukur të Allahut. Vlera Ebxhed është shuma tradicionale numerike e shkronjave arabe të secilit Emër, e përdorur si objektiv ditor dhikri.',
        maddeler: [
          'Shembuj: Allah (66), Er-Rahman (298), Er-Rahim (258), El-Fettah (489), Er-Rrezzak (308), El-Vedud (20).',
          'Në ekranin Esmaul Husna, prekni çdo Emër për të numëruar drejt vlerës së tij Ebxhed në mini-numëruesin Esma ose për ta dërguar Emrin te numëruesi kryesor.',
        ],
      ),
    },
  ),
  'kible': _KavramKonu(
    kategori: 'kible',
    ceviriler: {
      'tr': _KavramDilMetni(
        baslik: 'Kıble Pusulası, Kalibrasyon ve Şehir Yedeği Nasıl Çalışır?',
        ozet:
            'Kıble açısı, bulunduğun konumdan Mekke’deki Kâbe-i Muazzama’ya (21.4225° K, 39.8262° D) olan büyük daire (great-circle) gerçek kuzey açısıdır.',
        maddeler: [
          'Manyetik Sapma (Declination): Telefonun manyetometre sensörü manyetik kuzeyi ölçer; uygulama Dünya Manyetik Modeli (WMM) ile gerçek kuzey farkını otomatik düzeltir.',
          'Pusula Kalibrasyonu: Mıknatıslı kılıf, metal masa veya elektronik cihazlar pusulayı saptırabilir. Telefonu havada 8 (sekiz) çizecek şekilde birkaç kez çevirerek kalibre edebilirsin.',
          'Çevrimdışı Şehir Yedeği: GPS kapalıysa veya konum izni verilmediyse pusula ekranındaki "Şehir Yedeği" modu 81 Türkiye ili ve 45 dünya şehrinin yerleşik koordinatlarıyla Kıble açısını ve Kâbe mesafesini çevrimdışı hesaplar.',
        ],
      ),
      'en': _KavramDilMetni(
        baslik: 'How Do the Qibla Compass, Calibration, and City Fallback Work?',
        ozet:
            'The Qibla bearing is the great-circle azimuth from your location to the Kaaba in Makkah (21.4225° N, 39.8262° E) relative to True North.',
        maddeler: [
          'Magnetic Declination: The app automatically corrects magnetic north to true north using the World Magnetic Model (WMM).',
          'Calibration: Keep the phone away from magnetic cases or metal tables, and wave it in a figure-8 motion to calibrate.',
          'Offline City Fallback: When GPS is off, the built-in coordinates of 81 Turkish provinces and 45 world cities compute Qibla angle and distance to the Kaaba offline.',
        ],
      ),
      'ar': _KavramDilMetni(
        baslik: 'كيف تعمل بوصلة القبلة والمعايرة والمدينة الاحتياطية؟',
        ozet:
            'زاوية القبلة هي اتجاه الدائرة العظمى من موقعك إلى الكعبة المشرفة في مكة المكرمة (٢١.٤٢٢٥° شمالاً، ٣٩.٨٢٦٢° شرقاً).',
        maddeler: [
          'الانحراف المغناطيسي: يصحح التطبيق الفرق بين الشمال المغناطيسي والحقيقي تلقائياً.',
          'المعايرة: حرّك الهاتف في الهواء على شكل رقم ٨ بعيداً عن المعادن والأغلفة المغناطيسية.',
          'المدينة الاحتياطية بدون إنترنت: عند إيقاف GPS يتم حساب زاوية القبلة والمسافة إلى الكعبة من إحداثيات المدينة المختارة.',
        ],
      ),
      'de': _KavramDilMetni(
        baslik: 'Wie funktionieren Qibla-Kompass, Kalibrierung und Stadt-Fallback?',
        ozet:
            'Der Qibla-Winkel ist der Großkreis-Azimut von Ihrem Standort zur Kaaba in Mekka (21,4225° N, 39,8262° O) bezogen auf den wahren Norden.',
        maddeler: [
          'Magnetische Deklination: Die App korrigiert magnetisch Nord mithilfe des World Magnetic Model (WMM) automatisch auf geographisch Nord.',
          'Kalibrierung: Halten Sie das Gerät fern von Magnethüllen oder Metalltischen und bewegen Sie es in einer Acht (8), um den Kompass zu kalibrieren.',
          'Offline-Stadt-Fallback: Wenn GPS deaktiviert ist, berechnen die hinterlegten Koordinaten von 81 türkischen Provinzen und 45 Weltstädten den Qibla-Winkel und die Entfernung offline.',
        ],
      ),
      'fr': _KavramDilMetni(
        baslik: 'Comment fonctionnent la boussole Qibla, l’étalonnage et le repli ville ?',
        ozet:
            'L’angle de la Qibla correspond à l’azimut du grand cercle reliant votre position à la Kaaba à La Mecque (21,4225° N, 39,8262° E) par rapport au nord géographique.',
        maddeler: [
          'Déclinaison magnétique : l’application corrige automatiquement le nord magnétique vers le nord géographique grâce au modèle WMM.',
          'Étalonnage : éloignez le téléphone des coques aimantées ou tables métalliques et tracez un 8 dans l’air pour l’étalonner.',
          'Mode ville hors ligne : sans GPS, les coordonnées intégrées de 81 provinces turques et 45 villes mondiales calculent la direction et la distance hors ligne.',
        ],
      ),
      'ru': _KavramDilMetni(
        baslik: 'Как работают компас Киблы, калибровка и выбор города?',
        ozet:
            'Азимут Киблы — это направление по дуге большого круга от вашего местоположения до Каабы в Мекке (21,4225° с. ш., 39,8262° в. д.) относительно истинного севера.',
        maddeler: [
          'Магнитное склонение: приложение автоматически пересчитывает магнитный север в истинный по модели WMM.',
          'Калибровка: держите телефон подальше от магнитных чехлов и металлических столов и опишите им в воздухе восьмёрку.',
          'Офлайн-город: при отключённом GPS встроенные координаты 81 провинции Турции и 45 городов мира вычисляют угол и расстояние до Каабы без интернета.',
        ],
      ),
      'az': _KavramDilMetni(
        baslik: 'Qiblə kompası, kalibrləmə və şəhər ehtiyatı necə işləyir?',
        ozet:
            'Qiblə bucağı olduğunuz mövqedən Məkkədəki Kəbəyə (21.4225° Ş, 39.8262° Ş) olan böyük dairə üzrə həqiqi şimal bucağıdır.',
        maddeler: [
          'Maqnit meyli: tətbiq Dünya Maqnit Modeli (WMM) ilə maqnit şimalı ilə həqiqi şimal fərqini avtomatik düzəldir.',
          'Kalibrləmə: telefonu maqnitli qablardan və metaldan uzaq tutub havada 8 (səkkiz) formasında hərəkət etdirin.',
          'Oflayn şəhər ehtiyatı: GPS bağlı olduqda 81 Türkiyə vilayəti və 45 dünya şəhərinin koordinatları ilə Qiblə bucağı və məsafə oflayn hesablanır.',
        ],
      ),
      'uz': _KavramDilMetni(
        baslik: 'Qibla kompasi, kalibrlash va shahar zaxirasi qanday ishlaydi?',
        ozet:
            'Qibla burchagi turgan joyingizdan Makkadagi Ka’baga (21.4225° N, 39.8262° E) bo‘lgan katta doira bo‘yicha haqiqiy shimol azimutidir.',
        maddeler: [
          'Magnit og‘ishi: ilova WMM modeli yordamida magnit shimolni haqiqiy shimolga avtomatik tuzatadi.',
          'Kalibrlash: telefonni magnitli g‘ilof va metall buyumlardan uzoq tutib, havoda 8 shaklida aylantiring.',
          'Oflayn shahar rejimi: GPS o‘chiq bo‘lganda 81 Turkiya viloyati va 45 jahon shahri koordinatalari orqali Qibla va masofa oflayn hisoblanadi.',
        ],
      ),
      'kk': _KavramDilMetni(
        baslik: 'Қибла компасы, калибрлеу және қала резерві қалай жұмыс істейді?',
        ozet:
            'Қибла бұрышы — орналасқан жеріңізден Меккедегі Қағбаға (21.4225° С, 39.8262° Ш) дейінгі үлкен шеңбер бойынша нақты солтүстік азимуты.',
        maddeler: [
          'Магниттік ауытқу: қолданба WMM моделі арқылы магниттік солтүстікті нақты солтүстікке автоматты түзетеді.',
          'Калибрлеу: телефонды магнитті қаптар мен металдан алшақ ұстап, ауада 8 саны тәрізді қозғалтыңыз.',
          'Офлайн қала резерві: GPS өшірулі болса, Түркияның 81 облысы мен әлемнің 45 қаласының координаттары арқылы бұрыш пен қашықтық офлайн есептеледі.',
        ],
      ),
      'fa': _KavramDilMetni(
        baslik: 'قطب‌نمای قبله، کالیبراسیون و شهر جایگزین چگونه کار می‌کنند؟',
        ozet:
            'زاویه قبله عبارت است از آزیموت دایره عظیمه از موقعیت شما تا کعبه در مکه (۲۱٫۴۲۲۵° شمالی، ۳۹٫۸۲۶۲° شرقی) نسبت به شمال حقیقی.',
        maddeler: [
          'انحراف مغناطیسی: برنامه با مدل مغناطیسی جهانی (WMM) اختلاف شمال مغناطیسی و حقیقی را خودکار اصلاح می‌کند.',
          'کالیبراسیون: گوشی را از قاب‌های آهنربایی و میز فلزی دور نگه دارید و به‌شکل عدد ۸ در هوا حرکت دهید.',
          'شهر جایگزین آفلاین: در صورت خاموش بودن GPS، مختصات داخلی ۸۱ استان ترکیه و ۴۵ شهر جهان زاویه قبله و فاصله را آفلاین محاسبه می‌کنند.',
        ],
      ),
      'ur': _KavramDilMetni(
        baslik: 'قبلہ کمپاس، کیلیبریشن اور متبادل شہر کیسے کام کرتے ہیں؟',
        ozet:
            'قبلہ کا زاویہ آپ کے مقام سے مکہ مکرمہ میں خانہ کعبہ (21.4225° N، 39.8262° E) تک حقیقی شمال کے لحاظ سے گریٹ سرکل رخ ہے۔',
        maddeler: [
          'مقناطیسی انحراف: ایپ ورلڈ میگنیٹک ماڈل (WMM) کے ذریعے مقناطیسی شمال کو حقیقی شمال کے مطابق خودکار درست کرتی ہے۔',
          'کیلیبریشن: فون کو مقناطیسی کور اور دھاتی اشیاء سے دور رکھیں اور ہوا میں 8 کی شکل میں گھمائیں۔',
          'آف لائن متبادل شہر: GPS بند ہونے پر ترکی کے 81 صوبوں اور دنیا کے 45 شہروں کے نقاط سے قبلہ کا زاویہ اور فاصلہ آف لائن نکالا جاتا ہے۔',
        ],
      ),
      'id': _KavramDilMetni(
        baslik: 'Bagaimana Cara Kerja Kompas Kiblat, Kalibrasi, dan Kota Cadangan?',
        ozet:
            'Arah kiblat adalah azimut lingkaran besar dari posisi Anda menuju Ka’bah di Makkah (21,4225° LU, 39,8262° BT) terhadap utara sejati.',
        maddeler: [
          'Deklinasi Magnetik: Aplikasi otomatis mengoreksi utara magnetik menjadi utara sejati menggunakan World Magnetic Model (WMM).',
          'Kalibrasi: Jauhkan ponsel dari casing bermagnet atau meja logam, lalu gerakkan membentuk angka 8 di udara.',
          'Kota Cadangan Offline: Saat GPS mati, koordinat bawaan 81 provinsi Turki dan 45 kota dunia menghitung sudut kiblat dan jarak ke Ka’bah secara offline.',
        ],
      ),
      'ms': _KavramDilMetni(
        baslik: 'Bagaimanakah Kompas Kiblat, Penentukuran dan Bandar Sandaran Berfungsi?',
        ozet:
            'Arah kiblat ialah azimut bulatan agung dari lokasi anda ke Kaabah di Makkah (21.4225° U, 39.8262° T) berbanding utara sebenar.',
        maddeler: [
          'Deklinasi Magnetik: Aplikasi membetulkan utara magnetik kepada utara sebenar secara automatik menggunakan World Magnetic Model (WMM).',
          'Penentukuran: Jauhkan telefon daripada sarung bermagnet atau meja logam, kemudian hayun dalam bentuk angka 8 di udara.',
          'Bandar Sandaran Luar Talian: Apabila GPS dimatikan, koordinat terbina 81 wilayah Turkiye dan 45 bandar dunia mengira sudut kiblat dan jarak secara luar talian.',
        ],
      ),
      'es': _KavramDilMetni(
        baslik: '¿Cómo funcionan la brújula Qibla, la calibración y la ciudad alternativa?',
        ozet:
            'El rumbo de la Qibla es el acimut de círculo máximo desde tu ubicación hasta la Kaaba en La Meca (21,4225° N, 39,8262° E) respecto al norte verdadero.',
        maddeler: [
          'Declinación magnética: la app corrige automáticamente el norte magnético al norte verdadero mediante el modelo WMM.',
          'Calibración: aleja el teléfono de fundas magnéticas o mesas metálicas y muévelo dibujando un 8 en el aire.',
          'Ciudad sin conexión: cuando el GPS está apagado, las coordenadas integradas de 81 provincias turcas y 45 ciudades del mundo calculan el ángulo y la distancia sin internet.',
        ],
      ),
      'it': _KavramDilMetni(
        baslik: 'Come funzionano bussola Qibla, calibrazione e città alternativa?',
        ozet:
            'L’angolo della Qibla è l’azimut di cerchio massimo dalla tua posizione alla Kaaba alla Mecca (21,4225° N, 39,8262° E) rispetto al nord geografico.',
        maddeler: [
          'Declinazione magnetica: l’app corregge automaticamente il nord magnetico verso il nord vero tramite il modello WMM.',
          'Calibrazione: tieni il telefono lontano da cover magnetiche o tavoli metallici e disegna un 8 in aria.',
          'Città offline: a GPS spento, le coordinate integrate di 81 province turche e 45 città mondiali calcolano angolo e distanza offline.',
        ],
      ),
      'nl': _KavramDilMetni(
        baslik: 'Hoe werken het Qibla-kompas, kalibratie en stadsfallback?',
        ozet:
            'De Qibla-richting is het grootcirkel-azimut van uw locatie naar de Kaäba in Mekka (21,4225° NB, 39,8262° OL) ten opzichte van het ware noorden.',
        maddeler: [
          'Magnetische declinatie: de app corrigeert het magnetische noorden automatisch naar het ware noorden via het World Magnetic Model (WMM).',
          'Kalibratie: houd de telefoon uit de buurt van magnetische hoesjes of metalen tafels en maak een 8-beweging in de lucht.',
          'Offline stadsfallback: als GPS uitstaat, berekenen de ingebouwde coördinaten van 81 Turkse provincies en 45 wereldsteden de hoek en afstand offline.',
        ],
      ),
      'bs': _KavramDilMetni(
        baslik: 'Kako rade kompas Kible, kalibracija i rezervni grad?',
        ozet:
            'Ugao Kible je azimut velike kružnice od vaše lokacije do Kabe u Mekki (21,4225° S, 39,8262° I) u odnosu na pravi sjever.',
        maddeler: [
          'Magnetna deklinacija: aplikacija automatski ispravlja magnetni sjever na pravi sjever pomoću WMM modela.',
          'Kalibracija: držite telefon dalje od magnetnih maski ili metalnih stolova i napravite pokret u obliku broja 8 u zraku.',
          'Offline grad: kada je GPS isključen, ugrađene koordinate 81 turske pokrajine i 45 svjetskih gradova izračunavaju ugao i udaljenost bez interneta.',
        ],
      ),
      'sq': _KavramDilMetni(
        baslik: 'Si funksionojnë busulla e Kibles, kalibrimi dhe qyteti rezervë?',
        ozet:
            'Këndi i Kibles është azimuti i rrethit të madh nga vendndodhja juaj drejt Qabesë në Mekë (21.4225° V, 39.8262° L) në lidhje me veriun e vërtetë.',
        maddeler: [
          'Deklinimi magnetik: aplikacioni korrigjon automatikisht veriun magnetik drejt veriut të vërtetë me modelin WMM.',
          'Kalibrimi: mbajeni telefonin larg mbështjellëseve magnetike ose tavolinave metalike dhe lëvizeni në formë numri 8 në ajër.',
          'Qyteti offline: kur GPS është fikur, koordinatat e integruara të 81 provincave turke dhe 45 qyteteve botërore llogarisin këndin dhe distancën offline.',
        ],
      ),
    },
  ),
};
