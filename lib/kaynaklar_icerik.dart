class KaynaklarMetin {
  final String giris;
  final String bolumKuran;
  final String bolumVakitler;
  final String bolumYaziTipleri;
  final String bolumLisanslar;
  final String kuranArapcaBaslik;
  final String kuranArapcaAciklama;
  final String kuranApiBaslik;
  final String kuranApiAciklama;
  final String kuranTrBaslik;
  final String kuranTrAciklama;
  final String kuranEnBaslik;
  final String kuranEnAciklama;
  final String vakitDiyanetBaslik;
  final String vakitDiyanetAciklama;
  final String vakitAladhanBaslik;
  final String vakitAladhanAciklama;
  final String acikKaynakAltBaslik;
  final String telifNotu;

  const KaynaklarMetin({
    required this.giris,
    required this.bolumKuran,
    required this.bolumVakitler,
    required this.bolumYaziTipleri,
    required this.bolumLisanslar,
    required this.kuranArapcaBaslik,
    required this.kuranArapcaAciklama,
    required this.kuranApiBaslik,
    required this.kuranApiAciklama,
    required this.kuranTrBaslik,
    required this.kuranTrAciklama,
    required this.kuranEnBaslik,
    required this.kuranEnAciklama,
    required this.vakitDiyanetBaslik,
    required this.vakitDiyanetAciklama,
    required this.vakitAladhanBaslik,
    required this.vakitAladhanAciklama,
    required this.acikKaynakAltBaslik,
    required this.telifNotu,
  });
}

const String tanzilTelifBildirimi =
    'Tanzil Quran Text Copyright © Tanzil Project';

const Map<String, KaynaklarMetin> kaynaklarMetinHaritasi = {
  'tr': KaynaklarMetin(
    giris:
        'Zikirmatik tamamen ücretsiz, reklamsız ve ticari olmayan bir uygulamadır. '
        'Uygulamada kullanılan Kur\'an metinleri, namaz vakti servisleri ve yazı '
        'tipleri aşağıdaki kaynaklardan alınmıştır.',
    bolumKuran: 'Kur\'an-ı Kerim',
    bolumVakitler: 'Namaz Vakitleri',
    bolumYaziTipleri: 'Yazı Tipleri',
    bolumLisanslar: 'Lisanslar & İletişim',
    kuranArapcaBaslik: 'Arapça Kur\'an-ı Kerim — Tanzil Project',
    kuranArapcaAciklama:
        'Creative Commons Attribution 3.0 (CC BY 3.0) lisansı kapsamında, '
        'Kur\'an metni üzerinde hiçbir değişiklik yapılmadan kullanılmıştır.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Kur\'an verileri api.alquran.cloud/v1/quran/ üzerinden alınmıştır; '
        'temel Arapça metin Tanzil Project tarafından sağlanmaktadır.',
    kuranTrBaslik: 'Türkçe Meâl — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Hak Dini Kur\'an Dili (1935 orijinal meâl, kamu malı — 5846 sayılı '
        'FSEK m. 27) ve Vikikaynak düzenlemesi (CC BY-SA 4.0) esas alınmıştır.',
    kuranEnBaslik: 'İngilizce Çeviri — Marmaduke Pickthall',
    kuranEnAciklama: 'The Meaning of the Glorious Qur\'an (1930, kamu malı).',
    vakitDiyanetBaslik: 'Türkiye Vakitleri (Diyanet uyumlu)',
    vakitDiyanetAciklama:
        'Türkiye şehirleri için namaz vakitleri Diyanet ilçe verileriyle '
        'namazvakti.mtopal.dev üzerinden alınır.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Dünya şehirleri, GPS koordinatları ve yedek hesaplamalar '
        'api.aladhan.com üzerinden alınır.',
    acikKaynakAltBaslik: 'Flutter ve üçüncü taraf paket lisansları',
    telifNotu:
        'Telif veya içerik bildirimi için GitHub üzerinden ulaşabilirsiniz; '
        'hak sahibi talebi hâlinde ilgili içerik derhal güncellenir veya kaldırılır.',
  ),
  'en': KaynaklarMetin(
    giris:
        'Zikirmatik is completely free, ad-free, and non-commercial. The Quran '
        'texts, prayer time services, and fonts used in the app are provided '
        'by the sources below.',
    bolumKuran: 'Holy Quran',
    bolumVakitler: 'Prayer Times',
    bolumYaziTipleri: 'Fonts',
    bolumLisanslar: 'Licenses & Contact',
    kuranArapcaBaslik: 'Arabic Quran Text — Tanzil Project',
    kuranArapcaAciklama:
        'Distributed under the Creative Commons Attribution 3.0 (CC BY 3.0) '
        'license and used verbatim without any modification to the Quranic text.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Quran data retrieved via api.alquran.cloud/v1/quran/; the baseline '
        'Arabic text is provided by the Tanzil Project.',
    kuranTrBaslik: 'Turkish Translation — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Based on Hak Dini Kur\'an Dili (1935 original translation, public '
        'domain) and the Turkish Wikisource edition (CC BY-SA 4.0).',
    kuranEnBaslik: 'English Translation — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, public domain).',
    vakitDiyanetBaslik: 'Turkey Prayer Times (Diyanet compatible)',
    vakitDiyanetAciklama:
        'Prayer times for cities in Turkey are fetched from '
        'namazvakti.mtopal.dev using Diyanet district data.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Worldwide cities, GPS coordinates, and fallback calculations are '
        'fetched from api.aladhan.com.',
    acikKaynakAltBaslik: 'Flutter and third-party package licenses',
    telifNotu:
        'For copyright or content inquiries, please contact us via GitHub; '
        'any content will be promptly updated or removed upon a rights holder\'s request.',
  ),
  'ar': KaynaklarMetin(
    giris:
        'تطبيق ذكرماتيك مجاني تمامًا وخالٍ من الإعلانات وغير تجاري. نصوص '
        'القرآن الكريم وخدمات مواقيت الصلاة والخطوط المستخدمة مأخوذة من '
        'المصادر التالية.',
    bolumKuran: 'القرآن الكريم',
    bolumVakitler: 'مواقيت الصلاة',
    bolumYaziTipleri: 'الخطوط',
    bolumLisanslar: 'التراخيص والتواصل',
    kuranArapcaBaslik: 'نص القرآن الكريم العربي — مشروع تنزيل (Tanzil Project)',
    kuranArapcaAciklama:
        'مرخّص بموجب المشاع الإبداعي النسبة 3.0 (CC BY 3.0)، ومستخدم كما هو '
        'حرفيًا دون أي تعديل على النص القرآني.',
    kuranApiBaslik: 'واجهة Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'تم جلب بيانات القرآن عبر api.alquran.cloud/v1/quran/؛ النص العربي '
        'الأساسي مقدّم من مشروع تنزيل.',
    kuranTrBaslik: 'الترجمة التركية — إلماليلي محمد حمدي يازر (1935)',
    kuranTrAciklama:
        'مبنية على الترجمة الأصلية لعام 1935 (ملكية عامة) ونسخة ويكي مصدر '
        'التركية (CC BY-SA 4.0).',
    kuranEnBaslik: 'الترجمة الإنجليزية — مارمادوك بيكثال',
    kuranEnAciklama: 'The Meaning of the Glorious Qur\'an (1930، ملكية عامة).',
    vakitDiyanetBaslik: 'مواقيت تركيا (متوافقة مع رئاسة الشؤون الدينية)',
    vakitDiyanetAciklama:
        'يتم جلب مواقيت الصلاة لمدن تركيا من namazvakti.mtopal.dev وفق '
        'بيانات المناطق المعتمدة.',
    vakitAladhanBaslik: 'واجهة Aladhan لمواقيت الصلاة (Islamic Network)',
    vakitAladhanAciklama:
        'يتم جلب مواقيت المدن العالمية وإحداثيات GPS والحسابات الاحتياطية '
        'عبر api.aladhan.com.',
    acikKaynakAltBaslik: 'تراخيص Flutter والحزم البرمجية الخارجية',
    telifNotu:
        'للاستفسارات المتعلقة بحقوق النشر أو المحتوى، يُرجى التواصل عبر GitHub؛ '
        'وسيتم تحديث المحتوى أو إزالته فورًا عند طلب صاحب الحق.',
  ),
  'de': KaynaklarMetin(
    giris:
        'Zikirmatik ist vollständig kostenlos, werbefrei und nicht-kommerziell. '
        'Die verwendeten Korantexte, Gebetszeitdienste und Schriftarten stammen '
        'aus den unten aufgeführten Quellen.',
    bolumKuran: 'Der Heilige Koran',
    bolumVakitler: 'Gebetszeiten',
    bolumYaziTipleri: 'Schriftarten',
    bolumLisanslar: 'Lizenzen & Kontakt',
    kuranArapcaBaslik: 'Arabischer Korantext — Tanzil Project',
    kuranArapcaAciklama:
        'Unter der Lizenz Creative Commons Attribution 3.0 (CC BY 3.0) '
        'veröffentlicht und unverändert im Wortlaut verwendet.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Korandaten abgerufen über api.alquran.cloud/v1/quran/; der arabische '
        'Basistext stammt vom Tanzil Project.',
    kuranTrBaslik: 'Türkische Übersetzung — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Basierend auf Hak Dini Kur\'an Dili (Originalausgabe 1935, gemeinfrei) '
        'und der türkischen Wikisource-Ausgabe (CC BY-SA 4.0).',
    kuranEnBaslik: 'Englische Übersetzung — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, gemeinfrei).',
    vakitDiyanetBaslik: 'Gebetszeiten Türkei (Diyanet-kompatibel)',
    vakitDiyanetAciklama:
        'Gebetszeiten für Städte in der Türkei werden über '
        'namazvakti.mtopal.dev mit Diyanet-Bezirksdaten abgerufen.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Weltweite Städte, GPS-Koordinaten und Ausweichberechnungen werden über '
        'api.aladhan.com abgerufen.',
    acikKaynakAltBaslik: 'Flutter- und Drittanbieter-Paketlizenzen',
    telifNotu:
        'Bei Urheberrechts- oder Inhaltsanfragen kontaktieren Sie uns bitte über '
        'GitHub; entsprechende Inhalte werden auf Anfrage umgehend aktualisiert '
        'oder entfernt.',
  ),
  'fr': KaynaklarMetin(
    giris:
        'Zikirmatik est entièrement gratuit, sans publicité et à but non '
        'lucratif. Les textes du Coran, les services d\'horaires de prière et '
        'les polices proviennent des sources ci-dessous.',
    bolumKuran: 'Saint Coran',
    bolumVakitler: 'Horaires de prière',
    bolumYaziTipleri: 'Polices',
    bolumLisanslar: 'Licences et contact',
    kuranArapcaBaslik: 'Texte arabe du Coran — Tanzil Project',
    kuranArapcaAciklama:
        'Distribué sous licence Creative Commons Attribution 3.0 (CC BY 3.0) '
        'et utilisé mot pour mot sans aucune modification du texte coranique.',
    kuranApiBaslik: 'API Al Quran Cloud (Islamic Network)',
    kuranApiAciklama:
        'Données coraniques récupérées via api.alquran.cloud/v1/quran/ ; le '
        'texte arabe de base est fourni par Tanzil Project.',
    kuranTrBaslik: 'Traduction turque — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Basée sur Hak Dini Kur\'an Dili (traduction originale de 1935, domaine '
        'public) et l\'édition Wikisource en turc (CC BY-SA 4.0).',
    kuranEnBaslik: 'Traduction anglaise — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, domaine public).',
    vakitDiyanetBaslik: 'Horaires en Turquie (compatibles Diyanet)',
    vakitDiyanetAciklama:
        'Les horaires des villes de Turquie sont récupérés depuis '
        'namazvakti.mtopal.dev à partir des données de district de la Diyanet.',
    vakitAladhanBaslik: 'API Aladhan Prayer Times (Islamic Network)',
    vakitAladhanAciklama:
        'Les villes mondiales, les coordonnées GPS et les calculs de secours '
        'sont récupérés via api.aladhan.com.',
    acikKaynakAltBaslik: 'Licences de Flutter et des paquets tiers',
    telifNotu:
        'Pour toute demande relative aux droits d\'auteur ou au contenu, '
        'veuillez nous contacter via GitHub ; le contenu concerné sera '
        'rapidement mis à jour ou retiré à la demande de l\'ayant droit.',
  ),
  'ru': KaynaklarMetin(
    giris:
        'Zikirmatik — полностью бесплатное некоммерческое приложение без '
        'рекламы. Тексты Корана, сервисы времени намаза и шрифты взяты из '
        'приведённых ниже источников.',
    bolumKuran: 'Священный Коран',
    bolumVakitler: 'Время намаза',
    bolumYaziTipleri: 'Шрифты',
    bolumLisanslar: 'Лицензии и контакты',
    kuranArapcaBaslik: 'Арабский текст Корана — Tanzil Project',
    kuranArapcaAciklama:
        'Распространяется по лицензии Creative Commons Attribution 3.0 '
        '(CC BY 3.0) и используется дословно без каких-либо изменений текста.',
    kuranApiBaslik: 'API Al Quran Cloud (Islamic Network)',
    kuranApiAciklama:
        'Данные Корана получены через api.alquran.cloud/v1/quran/; базовый '
        'арабский текст предоставлен проектом Tanzil Project.',
    kuranTrBaslik: 'Турецкий перевод — Элмалылы М. Хамди Языр (1935)',
    kuranTrAciklama:
        'На основе оригинального перевода 1935 года (общественное достояние) '
        'и турецкой редакции Викитеки (CC BY-SA 4.0).',
    kuranEnBaslik: 'Английский перевод — Мармадьюк Пиктхолл',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, общественное достояние).',
    vakitDiyanetBaslik: 'Время намаза в Турции (данные Diyanet)',
    vakitDiyanetAciklama:
        'Время намаза для городов Турции загружается с namazvakti.mtopal.dev '
        'по районным данным Diyanet.',
    vakitAladhanBaslik: 'API времени намаза Aladhan (Islamic Network)',
    vakitAladhanAciklama:
        'Расписание для городов мира, GPS-координаты и резервные расчёты '
        'загружаются с api.aladhan.com.',
    acikKaynakAltBaslik: 'Лицензии Flutter и сторонних пакетов',
    telifNotu:
        'По вопросам авторских прав или содержания свяжитесь с нами через '
        'GitHub; по запросу правообладателя материалы будут незамедлительно '
        'обновлены или удалены.',
  ),
  'az': KaynaklarMetin(
    giris:
        'Zikirmatik tamamilə ödənişsiz, reklamsız və qeyri-kommersiya '
        'məqsədli tətbiqdir. Tətbiqdəki Quran mətnləri, namaz vaxtı xidmətləri '
        'və şriftlər aşağıdakı mənbələrdən götürülüb.',
    bolumKuran: 'Qurani-Kərim',
    bolumVakitler: 'Namaz Vaxtları',
    bolumYaziTipleri: 'Şriftlər',
    bolumLisanslar: 'Lisenziyalar və Əlaqə',
    kuranArapcaBaslik: 'Ərəbcə Qurani-Kərim mətni — Tanzil Project',
    kuranArapcaAciklama:
        'Creative Commons Attribution 3.0 (CC BY 3.0) lisenziyası ilə Quran '
        'mətninə heç bir dəyişiklik edilmədən olduğu kimi istifadə olunub.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Quran məlumatları api.alquran.cloud/v1/quran/ üzərindən əldə edilib; '
        'əsas ərəb mətni Tanzil Project tərəfindən təmin olunur.',
    kuranTrBaslik: 'Türkcə Tərcümə — Elmalılı M. Həmdi Yazır (1935)',
    kuranTrAciklama:
        'Hak Dini Kur\'an Dili (1935-ci il orijinal tərcümə, ictimai mülkiyyət) '
        'və Türkcə Vikimənbə nəşri (CC BY-SA 4.0) əsasında hazırlanıb.',
    kuranEnBaslik: 'İngiliscə Tərcümə — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, ictimai mülkiyyət).',
    vakitDiyanetBaslik: 'Türkiyə Vaxtları (Diyanet uyğun)',
    vakitDiyanetAciklama:
        'Türkiyə şəhərləri üçün namaz vaxtları Diyanet rayon məlumatları ilə '
        'namazvakti.mtopal.dev üzərindən alınır.',
    vakitAladhanBaslik: 'Aladhan Namaz Vaxtları API (Islamic Network)',
    vakitAladhanAciklama:
        'Dünya şəhərləri, GPS koordinatları və ehtiyat hesablamalar '
        'api.aladhan.com üzərindən alınır.',
    acikKaynakAltBaslik: 'Flutter və üçüncü tərəf paket lisenziyaları',
    telifNotu:
        'Müəllif hüquqları və ya məzmun bildirişi üçün GitHub vasitəsilə əlaqə '
        'saxlaya bilərsiniz; hüquq sahibinin tələbi ilə müvafiq məzmun dərhal '
        'yenilənir və ya silinir.',
  ),
  'uz': KaynaklarMetin(
    giris:
        'Zikirmatik mutlaqo bepul, reklamasiz va notijorat ilovadir. Ilovadagi '
        'Qur\'on matnlari, namoz vaqti xizmatlari va shriftlar quyidagi '
        'manbalardan olingan.',
    bolumKuran: 'Qur\'oni Karim',
    bolumVakitler: 'Namoz vaqtlari',
    bolumYaziTipleri: 'Shriftlar',
    bolumLisanslar: 'Litsenziyalar va aloqa',
    kuranArapcaBaslik: 'Arabcha Qur\'on matni — Tanzil Project',
    kuranArapcaAciklama:
        'Creative Commons Attribution 3.0 (CC BY 3.0) litsenziyasi asosida '
        'Qur\'on matniga hech qanday o\'zgartirish kiritmasdan foydalanilgan.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Qur\'on ma\'lumotlari api.alquran.cloud/v1/quran/ orqali olingan; '
        'asosiy arabcha matn Tanzil Project tomonidan taqdim etiladi.',
    kuranTrBaslik: 'Turkcha tarjima — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Hak Dini Kur\'an Dili (1935-yilgi asl tarjima, jamoat mulki) va '
        'Turkcha Vikimanba nashri (CC BY-SA 4.0) asosida tayyorlangan.',
    kuranEnBaslik: 'Inglizcha tarjima — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, jamoat mulki).',
    vakitDiyanetBaslik: 'Turkiya vaqtlari (Diyanet mos)',
    vakitDiyanetAciklama:
        'Turkiya shaharlari uchun namoz vaqtlari Diyanet tuman ma\'lumotlari '
        'bilan namazvakti.mtopal.dev orqali olinadi.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Dunyo shaharlari, GPS koordinatalari va zaxira hisob-kitoblar '
        'api.aladhan.com orqali olinadi.',
    acikKaynakAltBaslik: 'Flutter va uchinchi tomon paket litsenziyalari',
    telifNotu:
        'Mualliflik huquqi yoki kontent bo\'yicha murojaat uchun GitHub orqali '
        'bog\'laning; huquq egasining talabi bilan tegishli kontent darhol '
        'yangilanadi yoki olib tashlanadi.',
  ),
  'kk': KaynaklarMetin(
    giris:
        'Zikirmatik — толықтай тегін, жарнамасыз және коммерциялық емес '
        'қолданба. Қолданбадағы Құран мәтіндері, намаз уақыты қызметтері мен '
        'қаріптер төмендегі дереккөздерден алынған.',
    bolumKuran: 'Қасиетті Құран',
    bolumVakitler: 'Намаз уақыттары',
    bolumYaziTipleri: 'Қаріптер',
    bolumLisanslar: 'Лицензиялар және байланыс',
    kuranArapcaBaslik: 'Арабша Құран мәтіні — Tanzil Project',
    kuranArapcaAciklama:
        'Creative Commons Attribution 3.0 (CC BY 3.0) лицензиясы бойынша '
        'Құран мәтініне ешбір өзгеріс енгізбей, түпнұсқа күйінде қолданылды.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Құран деректері api.alquran.cloud/v1/quran/ арқылы алынды; негізгі '
        'арабша мәтінді Tanzil Project ұсынады.',
    kuranTrBaslik: 'Түрікше аударма — Элмалылы М. Хамди Языр (1935)',
    kuranTrAciklama:
        '1935 жылғы түпнұсқа аударма (қоғамдық игілік) және түрікше '
        'Уикиқайнар басылымы (CC BY-SA 4.0) негізінде.',
    kuranEnBaslik: 'Ағылшынша аударма — Мармадьюк Пиктхолл',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, қоғамдық игілік).',
    vakitDiyanetBaslik: 'Түркия уақыттары (Diyanet деректері)',
    vakitDiyanetAciklama:
        'Түркия қалаларының намаз уақыттары Diyanet аудан деректерімен '
        'namazvakti.mtopal.dev арқылы алынады.',
    vakitAladhanBaslik: 'Aladhan намаз уақыттары API (Islamic Network)',
    vakitAladhanAciklama:
        'Әлем қалалары, GPS координаттары және қосалқы есептеулер '
        'api.aladhan.com арқылы алынады.',
    acikKaynakAltBaslik: 'Flutter және үшінші тарап пакеттерінің лицензиялары',
    telifNotu:
        'Авторлық құқық немесе мазмұн бойынша GitHub арқылы хабарласуға '
        'болады; құқық иесінің талабы бойынша тиісті мазмұн дереу '
        'жаңартылады немесе жойылады.',
  ),
  'fa': KaynaklarMetin(
    giris:
        'ذکرماتیک کاملاً رایگان، بدون تبلیغات و غیرتجاری است. متون قرآن کریم، '
        'سرویس‌های اوقات شرعی و قلم‌های به‌کاررفته در برنامه از منابع زیر '
        'تهیه شده‌اند.',
    bolumKuran: 'قرآن کریم',
    bolumVakitler: 'اوقات شرعی',
    bolumYaziTipleri: 'قلم‌ها',
    bolumLisanslar: 'مجوزها و تماس',
    kuranArapcaBaslik: 'متن عربی قرآن کریم — پروژه تنزیل (Tanzil Project)',
    kuranArapcaAciklama:
        'تحت مجوز Creative Commons Attribution 3.0 (CC BY 3.0) و بدون هیچ‌گونه '
        'تغییر در متن قرآنی، عیناً استفاده شده است.',
    kuranApiBaslik: 'رابط Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'داده‌های قرآن از طریق api.alquran.cloud/v1/quran/ دریافت شده است؛ '
        'متن پایه عربی توسط Tanzil Project ارائه می‌شود.',
    kuranTrBaslik: 'ترجمه ترکی — المالیلی محمد حمدی یازیر (۱۹۳۵)',
    kuranTrAciklama:
        'بر پایه ترجمه اصلی سال ۱۹۳۵ (مالکیت عمومی) و نسخه ویکی‌نبشته ترکی '
        '(CC BY-SA 4.0).',
    kuranEnBaslik: 'ترجمه انگلیسی — مارمادوک پیکتال',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (۱۹۳۰، مالکیت عمومی).',
    vakitDiyanetBaslik: 'اوقات شرعی ترکیه (سازگار با دیانت)',
    vakitDiyanetAciklama:
        'اوقات شرعی شهرهای ترکیه با داده‌های منطقه‌ای دیانت از طریق '
        'namazvakti.mtopal.dev دریافت می‌شود.',
    vakitAladhanBaslik: 'رابط اوقات شرعی Aladhan (Islamic Network)',
    vakitAladhanAciklama:
        'شهرهای جهان، مختصات GPS و محاسبات پشتیبان از طریق api.aladhan.com '
        'دریافت می‌شود.',
    acikKaynakAltBaslik: 'مجوزهای Flutter و بسته‌های شخص ثالث',
    telifNotu:
        'برای پیگیری مسائل کپی‌رایت یا محتوا از طریق GitHub با ما تماس بگیرید؛ '
        'در صورت درخواست صاحب حق، محتوای مربوطه فوراً به‌روزرسانی یا حذف می‌شود.',
  ),
  'ur': KaynaklarMetin(
    giris:
        'ذکر ماتک مکمل طور پر مفت، اشتہارات سے پاک اور غیر تجارتی ایپ ہے۔ ایپ '
        'میں شامل قرآنی متن، اوقاتِ نماز کی سروسز اور فونٹس درج ذیل ذرائع سے '
        'حاصل کیے گئے ہیں۔',
    bolumKuran: 'قرآنِ کریم',
    bolumVakitler: 'اوقاتِ نماز',
    bolumYaziTipleri: 'فونٹس',
    bolumLisanslar: 'لائسنس اور رابطہ',
    kuranArapcaBaslik: 'عربی قرآنی متن — تنزیل پراجیکٹ (Tanzil Project)',
    kuranArapcaAciklama:
        'Creative Commons Attribution 3.0 (CC BY 3.0) لائسنس کے تحت، قرآنی '
        'متن میں کسی بھی تبدیلی کے بغیر ہو بہو استعمال کیا گیا ہے۔',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'قرآنی ڈیٹا api.alquran.cloud/v1/quran/ سے حاصل کیا گیا ہے؛ بنیادی '
        'عربی متن Tanzil Project کی جانب سے فراہم کیا جاتا ہے۔',
    kuranTrBaslik: 'ترکی ترجمہ — المالیلی ایم حمدی یازر (1935)',
    kuranTrAciklama:
        '1935 کے اصل ترجمے (عوامی ملکیت) اور ترکی ویکی سورس ایڈیشن '
        '(CC BY-SA 4.0) پر مبنی۔',
    kuranEnBaslik: 'انگریزی ترجمہ — مارماڈیوک پکتھال',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930، عوامی ملکیت)۔',
    vakitDiyanetBaslik: 'ترکی کے اوقاتِ نماز (دیانت سے ہم آہنگ)',
    vakitDiyanetAciklama:
        'ترکی کے شہروں کے اوقاتِ نماز دیانت کے ضلعی ڈیٹا کے ساتھ '
        'namazvakti.mtopal.dev سے حاصل کیے جاتے ہیں۔',
    vakitAladhanBaslik: 'Aladhan اوقاتِ نماز API (Islamic Network)',
    vakitAladhanAciklama:
        'عالمی شہروں، GPS کوآرڈینیٹس اور متبادل حسابات کا ڈیٹا '
        'api.aladhan.com سے حاصل کیا جاتا ہے۔',
    acikKaynakAltBaslik: 'Flutter اور تھرڈ پارٹی پیکج لائسنسز',
    telifNotu:
        'کاپی رائٹ یا مواد سے متعلق اطلاع کے لیے GitHub پر رابطہ کریں؛ حق دار '
        'کی درخواست پر متعلقہ مواد فوری طور پر اپ ڈیٹ یا ہٹا دیا جائے گا۔',
  ),
  'id': KaynaklarMetin(
    giris:
        'Zikirmatik sepenuhnya gratis, bebas iklan, dan non-komersial. Teks '
        'Al-Qur\'an, layanan waktu salat, dan fon yang digunakan berasal dari '
        'sumber-sumber di bawah ini.',
    bolumKuran: 'Al-Qur\'an',
    bolumVakitler: 'Waktu Salat',
    bolumYaziTipleri: 'Fon',
    bolumLisanslar: 'Lisensi & Kontak',
    kuranArapcaBaslik: 'Teks Arab Al-Qur\'an — Tanzil Project',
    kuranArapcaAciklama:
        'Didistribusikan di bawah lisensi Creative Commons Attribution 3.0 '
        '(CC BY 3.0) dan digunakan apa adanya tanpa mengubah teks Al-Qur\'an.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Data Al-Qur\'an diambil melalui api.alquran.cloud/v1/quran/; teks '
        'Arab dasar disediakan oleh Tanzil Project.',
    kuranTrBaslik: 'Terjemahan Turki — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Berdasarkan Hak Dini Kur\'an Dili (terjemahan asli 1935, domain '
        'publik) dan edisi Wikisource bahasa Turki (CC BY-SA 4.0).',
    kuranEnBaslik: 'Terjemahan Inggris — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, domain publik).',
    vakitDiyanetBaslik: 'Waktu Salat Turki (kompatibel Diyanet)',
    vakitDiyanetAciklama:
        'Waktu salat untuk kota-kota di Turki diambil dari '
        'namazvakti.mtopal.dev menggunakan data distrik Diyanet.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Kota di seluruh dunia, koordinat GPS, dan perhitungan cadangan '
        'diambil dari api.aladhan.com.',
    acikKaynakAltBaslik: 'Lisensi Flutter dan paket pihak ketiga',
    telifNotu:
        'Untuk pertanyaan hak cipta atau konten, silakan hubungi kami melalui '
        'GitHub; konten terkait akan segera diperbarui atau dihapus atas '
        'permintaan pemegang hak.',
  ),
  'ms': KaynaklarMetin(
    giris:
        'Zikirmatik adalah percuma sepenuhnya, bebas iklan dan bukan komersial. '
        'Teks al-Quran, perkhidmatan waktu solat dan fon yang digunakan '
        'diperoleh daripada sumber di bawah.',
    bolumKuran: 'Al-Quran',
    bolumVakitler: 'Waktu Solat',
    bolumYaziTipleri: 'Fon',
    bolumLisanslar: 'Lesen & Hubungi',
    kuranArapcaBaslik: 'Teks Arab Al-Quran — Tanzil Project',
    kuranArapcaAciklama:
        'Diedarkan di bawah lesen Creative Commons Attribution 3.0 (CC BY 3.0) '
        'dan digunakan secara tepat tanpa sebarang pengubahsuaian pada teks al-Quran.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Data al-Quran diambil melalui api.alquran.cloud/v1/quran/; teks Arab '
        'asas disediakan oleh Tanzil Project.',
    kuranTrBaslik: 'Terjemahan Turki — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Berdasarkan Hak Dini Kur\'an Dili (terjemahan asal 1935, domain awam) '
        'dan edisi Wikisource bahasa Turki (CC BY-SA 4.0).',
    kuranEnBaslik: 'Terjemahan Inggeris — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, domain awam).',
    vakitDiyanetBaslik: 'Waktu Solat Turki (serasi Diyanet)',
    vakitDiyanetAciklama:
        'Waktu solat bagi bandar di Turki diperoleh daripada '
        'namazvakti.mtopal.dev menggunakan data daerah Diyanet.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Bandar seluruh dunia, koordinat GPS dan pengiraan sandaran diperoleh '
        'daripada api.aladhan.com.',
    acikKaynakAltBaslik: 'Lesen Flutter dan pakej pihak ketiga',
    telifNotu:
        'Untuk pertanyaan hak cipta atau kandungan, sila hubungi kami melalui '
        'GitHub; kandungan berkaitan akan dikemas kini atau dialih keluar '
        'dengan segera atas permintaan pemegang hak.',
  ),
  'es': KaynaklarMetin(
    giris:
        'Zikirmatik es completamente gratuito, sin anuncios y sin fines de '
        'lucro. Los textos del Corán, los servicios de horarios de oración y '
        'las fuentes proceden de los recursos indicados abajo.',
    bolumKuran: 'Sagrado Corán',
    bolumVakitler: 'Horarios de oración',
    bolumYaziTipleri: 'Fuentes',
    bolumLisanslar: 'Licencias y contacto',
    kuranArapcaBaslik: 'Texto árabe del Corán — Tanzil Project',
    kuranArapcaAciklama:
        'Distribuido bajo licencia Creative Commons Attribution 3.0 (CC BY 3.0) '
        'y utilizado literalmente sin modificar el texto coránico.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Datos del Corán obtenidos mediante api.alquran.cloud/v1/quran/; el '
        'texto árabe base es proporcionado por Tanzil Project.',
    kuranTrBaslik: 'Traducción al turco — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Basada en Hak Dini Kur\'an Dili (traducción original de 1935, dominio '
        'público) y la edición turca de Wikisource (CC BY-SA 4.0).',
    kuranEnBaslik: 'Traducción al inglés — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, dominio público).',
    vakitDiyanetBaslik: 'Horarios de Turquía (compatibles con Diyanet)',
    vakitDiyanetAciklama:
        'Los horarios para ciudades de Turquía se obtienen de '
        'namazvakti.mtopal.dev con datos distritales de Diyanet.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Las ciudades del mundo, coordenadas GPS y cálculos de respaldo se '
        'obtienen de api.aladhan.com.',
    acikKaynakAltBaslik: 'Licencias de Flutter y paquetes de terceros',
    telifNotu:
        'Para consultas sobre derechos de autor o contenido, contáctanos a '
        'través de GitHub; el contenido se actualizará o retirará de inmediato '
        'a solicitud del titular de los derechos.',
  ),
  'it': KaynaklarMetin(
    giris:
        'Zikirmatik è completamente gratuito, senza pubblicità e non '
        'commerciale. I testi del Corano, i servizi per gli orari di preghiera '
        'e i caratteri provengono dalle fonti elencate di seguito.',
    bolumKuran: 'Sacro Corano',
    bolumVakitler: 'Orari di preghiera',
    bolumYaziTipleri: 'Caratteri',
    bolumLisanslar: 'Licenze e contatti',
    kuranArapcaBaslik: 'Testo arabo del Corano — Tanzil Project',
    kuranArapcaAciklama:
        'Distribuito con licenza Creative Commons Attribution 3.0 (CC BY 3.0) e '
        'utilizzato integralmente senza alcuna modifica al testo coranico.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Dati del Corano ottenuti tramite api.alquran.cloud/v1/quran/; il '
        'testo arabo di base è fornito da Tanzil Project.',
    kuranTrBaslik: 'Traduzione turca — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Basata su Hak Dini Kur\'an Dili (traduzione originale del 1935, '
        'pubblico dominio) e sull\'edizione turca di Wikisource (CC BY-SA 4.0).',
    kuranEnBaslik: 'Traduzione inglese — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, pubblico dominio).',
    vakitDiyanetBaslik: 'Orari Turchia (compatibili Diyanet)',
    vakitDiyanetAciklama:
        'Gli orari per le città della Turchia sono recuperati da '
        'namazvakti.mtopal.dev tramite i dati distrettuali Diyanet.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Le città internazionali, le coordinate GPS e i calcoli di riserva '
        'sono recuperati da api.aladhan.com.',
    acikKaynakAltBaslik: 'Licenze di Flutter e pacchetti di terze parti',
    telifNotu:
        'Per segnalazioni su copyright o contenuti, contattaci tramite GitHub; '
        'su richiesta del titolare dei diritti il contenuto verrà aggiornato o '
        'rimosso tempestivamente.',
  ),
  'nl': KaynaklarMetin(
    giris:
        'Zikirmatik is volledig gratis, advertentievrij en niet-commercieel. '
        'De gebruikte Koranteksten, gebedstijddiensten en lettertypen zijn '
        'afkomstig van onderstaande bronnen.',
    bolumKuran: 'De Edele Koran',
    bolumVakitler: 'Gebedstijden',
    bolumYaziTipleri: 'Lettertypen',
    bolumLisanslar: 'Licenties & Contact',
    kuranArapcaBaslik: 'Arabische Korantekst — Tanzil Project',
    kuranArapcaAciklama:
        'Verspreid onder de Creative Commons Attribution 3.0 (CC BY 3.0)-licentie '
        'en letterlijk gebruikt zonder enige wijziging aan de Korantekst.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Korangegevens opgehaald via api.alquran.cloud/v1/quran/; de Arabische '
        'basistekst wordt geleverd door het Tanzil Project.',
    kuranTrBaslik: 'Turkse vertaling — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Gebaseerd op Hak Dini Kur\'an Dili (oorspronkelijke vertaling uit '
        '1935, publiek domein) en de Turkse Wikisource-editie (CC BY-SA 4.0).',
    kuranEnBaslik: 'Engelse vertaling — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, publiek domein).',
    vakitDiyanetBaslik: 'Gebedstijden Turkije (Diyanet-compatibel)',
    vakitDiyanetAciklama:
        'Gebedstijden voor Turkse steden worden opgehaald via '
        'namazvakti.mtopal.dev met districtgegevens van Diyanet.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Wereldwijde steden, GPS-coördinaten en terugvalberekeningen worden '
        'opgehaald via api.aladhan.com.',
    acikKaynakAltBaslik: 'Flutter- en pakketlicenties van derden',
    telifNotu:
        'Neem voor vragen over auteursrecht of inhoud contact op via GitHub; '
        'op verzoek van een rechthebbende wordt de betreffende inhoud direct '
        'bijgewerkt of verwijderd.',
  ),
  'bs': KaynaklarMetin(
    giris:
        'Zikirmatik je potpuno besplatna, nekomercijalna aplikacija bez '
        'reklama. Tekstovi Kur\'ana, servisi namaskih vremena i fontovi '
        'preuzeti su iz dolje navedenih izvora.',
    bolumKuran: 'Časni Kur\'an',
    bolumVakitler: 'Namaska vremena',
    bolumYaziTipleri: 'Fontovi',
    bolumLisanslar: 'Licence i kontakt',
    kuranArapcaBaslik: 'Arapski tekst Kur\'ana — Tanzil Project',
    kuranArapcaAciklama:
        'Distribuira se pod licencom Creative Commons Attribution 3.0 '
        '(CC BY 3.0) i koristi doslovno bez ikakvih izmjena kur\'anskog teksta.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Podaci Kur\'ana preuzeti su putem api.alquran.cloud/v1/quran/; osnovni '
        'arapski tekst obezbjeđuje Tanzil Project.',
    kuranTrBaslik: 'Turski prevod — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Zasnovano na djelu Hak Dini Kur\'an Dili (originalni prevod iz 1935, '
        'javno dobro) i turskom izdanju Wikisource (CC BY-SA 4.0).',
    kuranEnBaslik: 'Engleski prevod — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, javno dobro).',
    vakitDiyanetBaslik: 'Vremena za Tursku (usklađeno s Diyanetom)',
    vakitDiyanetAciklama:
        'Namaska vremena za gradove u Turskoj preuzimaju se s '
        'namazvakti.mtopal.dev koristeći okružne podatke Diyaneta.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Svjetski gradovi, GPS koordinate i rezervni proračuni preuzimaju se '
        'putem api.aladhan.com.',
    acikKaynakAltBaslik: 'Licence za Flutter i pakete trećih strana',
    telifNotu:
        'Za upite o autorskim pravima ili sadržaju kontaktirajte nas putem '
        'GitHuba; na zahtjev nosioca prava sadržaj će odmah biti ažuriran ili '
        'uklonjen.',
  ),
  'sq': KaynaklarMetin(
    giris:
        'Zikirmatik është plotësisht falas, pa reklama dhe jofitimprurës. '
        'Tekstet e Kuranit, shërbimet e kohëve të namazit dhe fontet e '
        'përdorura vijnë nga burimet e mëposhtme.',
    bolumKuran: 'Kurani Famëlartë',
    bolumVakitler: 'Kohët e namazit',
    bolumYaziTipleri: 'Fontet',
    bolumLisanslar: 'Licencat dhe kontakti',
    kuranArapcaBaslik: 'Teksti arab i Kuranit — Tanzil Project',
    kuranArapcaAciklama:
        'Shpërndahet sipas licencës Creative Commons Attribution 3.0 '
        '(CC BY 3.0) dhe përdoret fjalë për fjalë pa asnjë ndryshim në tekstin '
        'kuranor.',
    kuranApiBaslik: 'Al Quran Cloud API (Islamic Network)',
    kuranApiAciklama:
        'Të dhënat e Kuranit janë marrë përmes api.alquran.cloud/v1/quran/; '
        'teksti bazë arab ofrohet nga Tanzil Project.',
    kuranTrBaslik: 'Përkthimi turqisht — Elmalılı M. Hamdi Yazır (1935)',
    kuranTrAciklama:
        'Bazuar në Hak Dini Kur\'an Dili (përkthimi origjinal i vitit 1935, '
        'domen publik) dhe botimin turk në Wikisource (CC BY-SA 4.0).',
    kuranEnBaslik: 'Përkthimi anglisht — Marmaduke Pickthall',
    kuranEnAciklama:
        'The Meaning of the Glorious Qur\'an (1930, domen publik).',
    vakitDiyanetBaslik: 'Kohët për Turqinë (në përputhje me Diyanet)',
    vakitDiyanetAciklama:
        'Kohët e namazit për qytetet e Turqisë merren nga '
        'namazvakti.mtopal.dev duke përdorur të dhënat e rretheve të Diyanet.',
    vakitAladhanBaslik: 'Aladhan Prayer Times API (Islamic Network)',
    vakitAladhanAciklama:
        'Qytetet botërore, koordinatat GPS dhe llogaritjet rezervë merren '
        'përmes api.aladhan.com.',
    acikKaynakAltBaslik: 'Licencat e Flutter dhe paketave të palëve të treta',
    telifNotu:
        'Për njoftime mbi të drejtat e autorit ose përmbajtjen, na kontaktoni '
        'përmes GitHub; me kërkesën e mbajtësit të së drejtës përmbajtja '
        'përditësohet ose hiqet menjëherë.',
  ),
};

KaynaklarMetin kaynaklarMetniForDil(String dil) =>
    kaynaklarMetinHaritasi[dil] ?? kaynaklarMetinHaritasi['en']!;
