import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'build_config.dart';
import 'languages.dart';
import 'theme/app_theme.dart';
import 'widgets/common/app_background.dart';
import 'widgets/common/app_card.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static const Map<String, String> _sonGuncellemeMap = {
    'tr': 'Son güncelleme: 9 Aralık 2026',
    'en': 'Last updated: 9 December 2026',
    'ar': 'آخر تحديث: 9 ديسمبر 2026',
    'de': 'Zuletzt aktualisiert: 9. Dezember 2026',
    'fr': 'Dernière mise à jour : 9 décembre 2026',
    'ru': 'Последнее обновление: 9 декабря 2026 г.',
    'az': 'Son yenilənmə: 9 dekabr 2026',
    'uz': 'Oxirgi yangilanish: 2026-yil 9-dekabr',
    'kk': 'Соңғы жаңарту: 2026 жылғы 9 желтоқсан',
    'fa': 'آخرین به‌روزرسانی: ۹ دسامبر ۲۰۲۶',
    'ur': 'آخری اپ ڈیٹ: 9 دسمبر 2026',
    'id': 'Pembaruan terakhir: 9 Desember 2026',
    'ms': 'Kemas kini terakhir: 9 Disember 2026',
    'es': 'Última actualización: 9 de diciembre de 2026',
    'it': 'Ultimo aggiornamento: 9 dicembre 2026',
    'nl': 'Laatst bijgewerkt: 9 december 2026',
    'bs': 'Posljednje ažuriranje: 9. decembar 2026.',
    'sq': 'Përditësimi i fundit: 9 dhjetor 2026',
  };

  static const Map<String, List<({String baslik, String aciklama})>>
  _maddelerMap = {
    'tr': [
      (
        baslik: 'Yerel Veri Depolama',
        aciklama:
            'Zikir sayısı, seçtiğiniz zikir, şehir ve dil tercihi, Kur\'an son '
            'okunan sayfalar ve yer imleri, Esmaül Hüsna favorileri, Ramazan '
            'oruç kaydı ile Kamu Spotu alışkanlık bırakma takip verileri '
            'yalnızca cihazınızda (SharedPreferences) saklanır; Türkiye 81 il '
            'yıllık namaz vakti paketi (tr_{yıl}.json.gz) ise uygulama destek '
            'dizininde çevrimdışı tutulur ve hiçbir sunucuya gönderilmez. '
            'Android Auto Backup açıksa işletim sistemi cihaz ayarlarınıza '
            'bağlı olarak uygulama verilerini yedekleyebilir.',
      ),
      (
        baslik: 'İnternet Bağlantısı',
        aciklama:
            'Türkiye şehirleri için yıllık Diyanet / İmsakiyem uyumlu namaz '
            'vakti paketi (tr_{yıl}.json.gz) öncelikle github.com/yunsemrd/'
            'Zikirmatik (vakit-data) üzerinden anonim olarak indirilir; bu '
            'istekte şehir/ilçe kimliği, GPS veya kişisel veri gönderilmez. '
            'Pakete erişilemezse yedek olarak ezanvakti.imsakiyem.com, '
            'ezanvakti.emushaf.net ve namazvakti.mtopal.dev servislerine '
            'yalnızca Diyanet ilçe kimliği iletilir (GPS gönderilmez). Dünya '
            'şehirleri, özel şehirler, GPS koordinatları ve genel yedek için '
            'api.aladhan.com kullanılır.',
      ),
      (
        baslik: 'Konum Kullanımı',
        aciklama:
            'Kıble yönü yalnızca cihazınızın konum ve pusula sensörleriyle '
            'cihaz üzerinde hesaplanır; konumunuz hiçbir sunucuya gönderilmez. '
            'Yalnızca şehir seçicide GPS ile konum bulmayı açıkça '
            'istediğinizde koordinatlarınız namaz vakitlerini almak için '
            'api.aladhan.com adresine gönderilir.',
      ),
      (
        baslik: 'İzinler',
        aciklama:
            'Bildirimler cihazınızda planlanır. Bildirim izni vermezseniz '
            'hatırlatıcı gönderilmez. Tam alarm izni verilmezse hatırlatıcılar '
            'birkaç dakika gecikebilir.',
      ),
      (
        baslik: 'Reklam / Analitik Yoktur',
        aciklama:
            'Uygulama reklam ağı, analitik veya izleme (tracking) SDK\'sı '
            'içermez. Üçüncü taraflarla veri paylaşılmaz.',
      ),
      (
        baslik: 'Çocukların Gizliliği',
        aciklama:
            'Uygulama çocuklara yönelik değildir ve bilerek çocuklardan veri '
            'toplamaz.',
      ),
    ],
    'en': [
      (
        baslik: 'Local Data Storage',
        aciklama:
            'Your dhikr count, selected dhikr, city and language preference, '
            'Quran last-read pages and bookmarks, Esmaül Hüsna favorites, '
            'Ramadan fasting log, and Kamu Spotu habit-cessation tracking data '
            'are stored only on your device (SharedPreferences), and the '
            'Turkey 81-province yearly prayer times package (tr_{year}.json.gz) '
            'is stored offline in the app support directory; nothing is sent '
            'to our servers. If Android Auto Backup is enabled, the operating '
            'system may include app data depending on your device settings.',
      ),
      (
        baslik: 'Internet Connection',
        aciklama:
            'For cities in Turkey, the yearly Diyanet / İmsakiyem prayer times '
            'package (tr_{year}.json.gz) is downloaded anonymously from '
            'github.com/yunsemrd/Zikirmatik (vakit-data) without sending any '
            'city/district ID, GPS, or personal data. If unavailable, '
            'ezanvakti.imsakiyem.com, ezanvakti.emushaf.net, and '
            'namazvakti.mtopal.dev receive Diyanet district IDs only (no GPS). '
            'api.aladhan.com is used for worldwide cities, custom cities, GPS '
            'coordinates, and fallback.',
      ),
      (
        baslik: 'Location Usage',
        aciklama:
            'The qibla direction is calculated on your device using its '
            'location and compass sensors without sending your coordinates to '
            'any server. Only when you explicitly request GPS city lookup in '
            'the city picker are your coordinates sent to api.aladhan.com to '
            'fetch prayer times.',
      ),
      (
        baslik: 'Permissions',
        aciklama:
            'Notifications are scheduled locally on your device. If you do not '
            'grant notification permission, no reminders are sent. Without '
            'exact alarm permission, reminders may be delayed by a few '
            'minutes.',
      ),
      (
        baslik: 'No Ads or Analytics',
        aciklama:
            'The app contains no advertising network, analytics or tracking '
            'SDKs. No data is shared with third parties.',
      ),
      (
        baslik: 'Children\'s Privacy',
        aciklama:
            'The app is not directed to children and does not knowingly '
            'collect data from children.',
      ),
    ],
    'ar': [
      (
        baslik: 'تخزين البيانات محليًا',
        aciklama:
            'يتم حفظ عدد الأذكار والذكر المختار والمدينة وتفضيل اللغة وآخر '
            'صفحات القرآن المقروءة والعلامات المرجعية ومفضلة أسماء الله الحسنى '
            'وسجل صيام رمضان وبيانات تتبع الإقلاع عن العادات (Kamu Spotu) على '
            'جهازك فقط (SharedPreferences)، كما تُحفظ حزمة المواقيت السنوية '
            'لـ 81 ولاية تركية (tr_{year}.json.gz) محليًا دون اتصال. إذا كان '
            'النسخ الاحتياطي التلقائي لنظام Android مفعّلًا، فقد يضمّن النظام '
            'بيانات التطبيق وفق إعدادات جهازك.',
      ),
      (
        baslik: 'الاتصال بالإنترنت',
        aciklama:
            'لمدن تركيا، تُحمَّل حزمة المواقيت السنوية المتوافقة مع ديانت / '
            'İmsakiyem (tr_{year}.json.gz) بشكل مجهول عبر github.com/yunsemrd/'
            'Zikirmatik (vakit-data) دون إرسال معرّف المدينة أو GPS أو بيانات '
            'شخصية. وعند التعذر، تُرسل معرّفات المناطق فقط إلى '
            'ezanvakti.imsakiyem.com وezanvakti.emushaf.net '
            'وnamazvakti.mtopal.dev (دون GPS). وتُستخدم api.aladhan.com لمدن '
            'العالم وإحداثيات GPS وكخدمة احتياطية.',
      ),
      (
        baslik: 'استخدام الموقع',
        aciklama:
            'يُحسب اتجاه القبلة على جهازك باستخدام مستشعرات الموقع والبوصلة '
            'دون إرسال إحداثياتك إلى أي خادم. تُرسل إحداثياتك إلى '
            'api.aladhan.com لجلب مواقيت الصلاة فقط عندما تطلب صراحةً البحث '
            'عن المدينة عبر GPS في منتقي المدن.',
      ),
      (
        baslik: 'الأذونات',
        aciklama:
            'تُجدول الإشعارات محليًا على جهازك. إذا لم تمنح إذن الإشعارات، '
            'فلن تُرسل أي تذكيرات. وبدون إذن المنبه الدقيق قد تتأخر التذكيرات '
            'بضع دقائق.',
      ),
      (
        baslik: 'لا إعلانات ولا تحليلات',
        aciklama:
            'لا يحتوي التطبيق على شبكات إعلانية أو أدوات تحليل أو تتبع، ولا '
            'تُشارك أي بيانات مع أطراف ثالثة.',
      ),
      (
        baslik: 'خصوصية الأطفال',
        aciklama: 'التطبيق غير موجه للأطفال ولا يجمع بيانات من الأطفال عن قصد.',
      ),
    ],
    'de': [
      (
        baslik: 'Lokale Datenspeicherung',
        aciklama:
            'Ihr Dhikr-Zähler, der ausgewählte Dhikr, die Stadt- und '
            'Spracheinstellung, zuletzt gelesene Koran-Seiten und Lesezeichen, '
            'Esmaül-Hüsna-Favoriten, das Ramadan-Fastenprotokoll sowie Daten '
            'zur Gewohnheitsaufgabe (Kamu Spotu) werden lokal '
            '(SharedPreferences) gespeichert; das Türkei-Jahrespaket für 81 '
            'Provinzen (tr_{year}.json.gz) wird offline im App-Verzeichnis '
            'abgelegt. Ist Android Auto Backup aktiviert, kann das System '
            'App-Daten je nach Geräteeinstellung sichern.',
      ),
      (
        baslik: 'Internetverbindung',
        aciklama:
            'Für Städte in der Türkei wird das jährliche Diyanet-/İmsakiyem-'
            'Gebetszeitenpaket (tr_{year}.json.gz) anonym über '
            'github.com/yunsemrd/Zikirmatik (vakit-data) geladen, ohne Stadt-/'
            'Bezirks-ID, GPS oder persönliche Daten zu senden. Als Ersatz '
            'erhalten ezanvakti.imsakiyem.com, ezanvakti.emushaf.net und '
            'namazvakti.mtopal.dev nur Diyanet-Bezirks-IDs (kein GPS). '
            'api.aladhan.com dient für weltweite Städte, GPS und als Fallback.',
      ),
      (
        baslik: 'Standortnutzung',
        aciklama:
            'Die Qibla-Richtung wird mithilfe der Standort- und '
            'Kompasssensoren direkt auf Ihrem Gerät berechnet, ohne Ihre '
            'Koordinaten an einen Server zu senden. Nur wenn Sie in der '
            'Stadtauswahl ausdrücklich die GPS-Standortsuche anfordern, '
            'werden Ihre Koordinaten zum Abrufen der Gebetszeiten an '
            'api.aladhan.com gesendet.',
      ),
      (
        baslik: 'Berechtigungen',
        aciklama:
            'Benachrichtigungen werden lokal auf Ihrem Gerät geplant. Wenn Sie '
            'keine Benachrichtigungsberechtigung erteilen, werden keine '
            'Erinnerungen gesendet. Ohne Berechtigung für exakte Alarme können '
            'sich Erinnerungen um einige Minuten verzögern.',
      ),
      (
        baslik: 'Keine Werbung oder Analysen',
        aciklama:
            'Die App enthält keine Werbenetzwerke, Analyse- oder '
            'Tracking-SDKs. Es werden keine Daten an Dritte weitergegeben.',
      ),
      (
        baslik: 'Datenschutz für Kinder',
        aciklama:
            'Die App richtet sich nicht an Kinder und erhebt wissentlich '
            'keine Daten von Kindern.',
      ),
    ],
    'fr': [
      (
        baslik: 'Stockage local des données',
        aciklama:
            'Votre compteur de dhikr, le dhikr sélectionné, la ville et la '
            'langue préférée, les dernières pages lues et signets du Coran, '
            'les favoris d\'Esmaül Hüsna, le journal de jeûne du Ramadan et '
            'les données de suivi d\'arrêt d\'habitudes (Kamu Spotu) sont '
            'enregistrés localement (SharedPreferences), et le pack annuel des '
            '81 provinces de Turquie (tr_{year}.json.gz) est conservé hors '
            'ligne sur votre appareil. Si Android Auto Backup est activé, le '
            'système peut sauvegarder les données selon vos réglages.',
      ),
      (
        baslik: 'Connexion Internet',
        aciklama:
            'Pour les villes de Turquie, le pack annuel d\'horaires Diyanet / '
            'İmsakiyem (tr_{year}.json.gz) est téléchargé anonymement depuis '
            'github.com/yunsemrd/Zikirmatik (vakit-data) sans envoyer d\'ID de '
            'ville, de GPS ni de données personnelles. En secours, '
            'ezanvakti.imsakiyem.com, ezanvakti.emushaf.net et '
            'namazvakti.mtopal.dev reçoivent uniquement l\'ID Diyanet (sans '
            'GPS). api.aladhan.com sert pour le monde, le GPS et le secours.',
      ),
      (
        baslik: 'Utilisation de la localisation',
        aciklama:
            'La direction de la Qibla est calculée sur votre appareil à l\'aide '
            'des capteurs de localisation et de boussole, sans envoyer vos '
            'coordonnées à aucun serveur. Vos coordonnées ne sont envoyées à '
            'api.aladhan.com pour obtenir les horaires de prière que lorsque '
            'vous demandez explicitement la recherche GPS dans le sélecteur '
            'de ville.',
      ),
      (
        baslik: 'Autorisations',
        aciklama:
            'Les notifications sont planifiées localement sur votre appareil. '
            'Si vous n\'accordez pas l\'autorisation de notification, aucun '
            'rappel n\'est envoyé. Sans autorisation d\'alarme exacte, les '
            'rappels peuvent avoir quelques minutes de retard.',
      ),
      (
        baslik: 'Sans publicité ni analytique',
        aciklama:
            'L\'application ne contient aucun réseau publicitaire ni SDK '
            'd\'analyse ou de suivi. Aucune donnée n\'est partagée avec des '
            'tiers.',
      ),
      (
        baslik: 'Confidentialité des enfants',
        aciklama:
            'L\'application ne s\'adresse pas aux enfants et ne collecte '
            'sciemment aucune donnée auprès d\'enfants.',
      ),
    ],
    'ru': [
      (
        baslik: 'Локальное хранение данных',
        aciklama:
            'Счётчик зикра, выбранный зикр, город и язык, последние '
            'прочитанные страницы и закладки Корана, избранные имена Асма '
            'уль-Хусна, журнал поста в Рамадан и данные трекера отказа от '
            'привычек (Kamu Spotu) хранятся локально (SharedPreferences), а '
            'годовой пакет для 81 провинции Турции (tr_{year}.json.gz) '
            'сохраняется офлайн на устройстве. При включённом Android Auto '
            'Backup система может включать данные в резервную копию.',
      ),
      (
        baslik: 'Подключение к интернету',
        aciklama:
            'Для городов Турции годовой пакет намаза Diyanet / İmsakiyem '
            '(tr_{year}.json.gz) анонимно загружается с github.com/yunsemrd/'
            'Zikirmatik (vakit-data) без передачи ID города, GPS или личных '
            'данных. В качестве резерва на ezanvakti.imsakiyem.com, '
            'ezanvakti.emushaf.net и namazvakti.mtopal.dev передаются только '
            'ID районов Диянета (без GPS). api.aladhan.com используется для '
            'городов мира, GPS и резервных расчётов.',
      ),
      (
        baslik: 'Использование геолокации',
        aciklama:
            'Направление Киблы вычисляется непосредственно на вашем '
            'устройстве с помощью датчиков геолокации и компаса без передачи '
            'координат на серверы. Координаты отправляются на api.aladhan.com '
            'для получения времени намаза только в том случае, если вы явно '
            'запрашиваете поиск города по GPS в списке выбора города.',
      ),
      (
        baslik: 'Разрешения',
        aciklama:
            'Уведомления планируются локально на вашем устройстве. Если вы не '
            'предоставите разрешение на уведомления, напоминания отправляться '
            'не будут. Без разрешения на точные будильники напоминания могут '
            'задерживаться на несколько минут.',
      ),
      (
        baslik: 'Без рекламы и аналитики',
        aciklama:
            'Приложение не содержит рекламных сетей, аналитики или SDK для '
            'отслеживания. Данные не передаются третьим лицам.',
      ),
      (
        baslik: 'Конфиденциальность детей',
        aciklama:
            'Приложение не предназначено для детей и сознательно не собирает '
            'данные о детях.',
      ),
    ],
    'az': [
      (
        baslik: 'Yerli Məlumat Saxlanması',
        aciklama:
            'Zikr sayı, seçdiyiniz zikr, şəhər və dil seçimi, Quranın son '
            'oxunan səhifələri və əlfəcinlər, Əsmaül-Hüsna sevimliləri, '
            'Ramazan oruc qeydi və Kamu Spotu vərdiş tərgitmə izləmə '
            'məlumatları cihazınızda (SharedPreferences) saxlanılır; Türkiyə '
            '81 vilayət illik vaxt paketi (tr_{year}.json.gz) isə oflayn '
            'qovluqda saxlanılır və heç bir serverə göndərilmir. Android Auto '
            'Backup açıqdırsa, sistem ayarlarınıza görə nüsxələyə bilər.',
      ),
      (
        baslik: 'İnternet Bağlantısı',
        aciklama:
            'Türkiyə şəhərləri üçün illik Diyanet / İmsakiyem vaxt paketi '
            '(tr_{year}.json.gz) github.com/yunsemrd/Zikirmatik (vakit-data) '
            'üzərindən anonim yüklənir; şəhər ID-si, GPS və ya şəxsi məlumat '
            'göndərilmir. Ehtiyat olaraq ezanvakti.imsakiyem.com, '
            'ezanvakti.emushaf.net və namazvakti.mtopal.dev xidmətlərinə '
            'yalnız Diyanət rayon ID-si göndərilir (GPS yoxdur). Dünya və GPS '
            'üçün api.aladhan.com istifadə olunur.',
      ),
      (
        baslik: 'Məkan İstifadəsi',
        aciklama:
            'Qiblə istiqaməti yalnız cihazınızın məkan və kompas sensorları '
            'ilə cihazda hesablanır və koordinatlarınız heç bir serverə '
            'göndərilmir. Yalnız şəhər seçicisində GPS ilə şəhər axtarışını '
            'açıq şəkildə istədikdə namaz vaxtlarını almaq üçün '
            'koordinatlarınız api.aladhan.com ünvanına göndərilir.',
      ),
      (
        baslik: 'İcazələr',
        aciklama:
            'Bildirişlər cihazınızda yerli olaraq planlaşdırılır. Bildiriş '
            'icazəsi verməsəniz, xatırlatmalar göndərilmir. Dəqiq siqnal '
            'icazəsi verilməzsə, xatırlatmalar bir neçə dəqiqə gecikə bilər.',
      ),
      (
        baslik: 'Reklam və Analitika Yoxdur',
        aciklama:
            'Tətbiq reklam şəbəkəsi, analitika və ya izləmə (tracking) SDK-sı '
            'ehtiva etmir. Üçüncü tərəflərlə məlumat paylaşılmır.',
      ),
      (
        baslik: 'Uşaqların Məxfiliyi',
        aciklama:
            'Tətbiq uşaqlar üçün nəzərdə tutulmayıb və bilərəkdən uşaqlardan '
            'məlumat toplamır.',
      ),
    ],
    'uz': [
      (
        baslik: 'Mahalliy maʼlumotlarni saqlash',
        aciklama:
            'Zikrlar soni, tanlangan zikr, shahar va til sozlamalari, '
            'Qurʼonning oxirgi oʻqilgan sahifalari va xatchoʻplar, Asmoul '
            'Husno sevimlilari, Ramazon roʻzasi qaydnomasi hamda Kamu Spotu '
            'kuzatuv maʼlumotlari qurilmangizda (SharedPreferences) saqlanadi; '
            'Turkiya 81 viloyat yillik vaqt paketi (tr_{year}.json.gz) esa '
            'oflayn tarzda saqlanadi va serverga yuborilmaydi. Android Auto '
            'Backup yoqilgan boʻlsa, tizim zaxiralashi mumkin.',
      ),
      (
        baslik: 'Internetga ulanish',
        aciklama:
            'Turkiya shaharlari uchun yillik Diyanet / İmsakiyem paketi '
            '(tr_{year}.json.gz) github.com/yunsemrd/Zikirmatik (vakit-data) '
            'orqali anonim yuklanadi; shahar IDsi, GPS yoki shaxsiy maʼlumot '
            'yuborilmaydi. Zaxira sifatida ezanvakti.imsakiyem.com, '
            'ezanvakti.emushaf.net va namazvakti.mtopal.dev xizmatlariga faqat '
            'Diyanet tuman IDsi yuboriladi (GPS yuborilmaydi). Dunyo shaharlari '
            'va GPS uchun api.aladhan.com ishlatiladi.',
      ),
      (
        baslik: 'Joylashuvdan foydalanish',
        aciklama:
            'Qibla yoʻnalishi faqat qurilmangizning joylashuv va kompas '
            'datchiklari yordamida qurilmaning oʻzida hisoblanadi va '
            'koordinatalaringiz hech bir serverga yuborilmaydi. Faqat shahar '
            'tanlagichda GPS orqali shahar qidirishni aniq soʻraganingizda '
            'namoz vaqtlarini olish uchun koordinatalaringiz api.aladhan.com '
            'manziliga yuboriladi.',
      ),
      (
        baslik: 'Ruxsatlar',
        aciklama:
            'Bildirishnomalar qurilmangizda mahalliy rejalashtiriladi. '
            'Bildirishnoma ruxsatini bermasangiz, eslatmalar yuborilmaydi. '
            'Aniq uygʻotkich ruxsatisiz eslatmalar bir necha daqiqa kechikishi '
            'mumkin.',
      ),
      (
        baslik: 'Reklama va tahlil yoʻq',
        aciklama:
            'Ilovada reklama tarmoqlari, tahlil yoki kuzatuv (tracking) '
            'SDKlari mavjud emas. Maʼlumotlar uchinchi tomonlar bilan '
            'ulashilmaydi.',
      ),
      (
        baslik: 'Bolalar maxfiyligi',
        aciklama:
            'Ilova bolalar uchun moʻljallanmagan va bolalardan ataylab '
            'maʼlumot yigʻmaydi.',
      ),
    ],
    'kk': [
      (
        baslik: 'Деректерді жергілікті сақтау',
        aciklama:
            'Зікір саны, таңдалған зікір, қала және тіл, Құран бетбелгілері, '
            'Асмаул Хусна таңдаулылары, Рамазан оразасы жазбасы және Kamu '
            'Spotu бақылау деректері тек құрылғыңызда (SharedPreferences) '
            'сақталады; Түркияның 81 өңірінің жылдық уақыт пакеті '
            '(tr_{year}.json.gz) офлайн сақталады және ешбір серверге '
            'жіберілмейді. Android Auto Backup қосулы болса, жүйе сақтық '
            'көшірмеге қосуы мүмкін.',
      ),
      (
        baslik: 'Интернет байланысы',
        aciklama:
            'Түркия қалалары үшін жылдық Diyanet / İmsakiyem намаз уақыты '
            'пакеті (tr_{year}.json.gz) github.com/yunsemrd/Zikirmatik '
            '(vakit-data) арқылы анонимді жүктеледі; қала ID-сі, GPS немесе '
            'жеке деректер жіберілмейді. Қосалқы ретінде '
            'ezanvakti.imsakiyem.com, ezanvakti.emushaf.net және '
            'namazvakti.mtopal.dev қызметтеріне тек Диянет аудан ID-сі '
            'жіберіледі (GPS жоқ). Әлем қалалары мен GPS үшін api.aladhan.com '
            'пайдаланылады.',
      ),
      (
        baslik: 'Орынды пайдалану',
        aciklama:
            'Құбыла бағыты тек құрылғыңыздың орналасу және компас '
            'сенсорлары арқылы құрылғыда есептеледі, координаттарыңыз ешбір '
            'серверге жіберілмейді. Тек қала таңдау терезесінде GPS арқылы '
            'қала іздеуді нақты сұраған кезде ғана намаз уақыттарын алу '
            'үшін координаттарыңыз api.aladhan.com мекенжайына жіберіледі.',
      ),
      (
        baslik: 'Рұқсаттар',
        aciklama:
            'Хабарландырулар құрылғыңызда жергілікті жоспарланады. '
            'Хабарландыру рұқсатын бермесеңіз, еске салғыштар жіберілмейді. '
            'Дәл оятқыш рұқсатынсыз еске салғыштар бірнеше минутқа кешігуі '
            'мүмкін.',
      ),
      (
        baslik: 'Жарнама мен аналитика жоқ',
        aciklama:
            'Қолданбада жарнама желілері, аналитика немесе бақылау (tracking) '
            'SDK-лары жоқ. Үшінші тараптармен деректер бөлісілмейді.',
      ),
      (
        baslik: 'Балалар құпиялылығы',
        aciklama:
            'Қолданба балаларға арналмаған және балалардан біле тұра деректер '
            'жинамайды.',
      ),
    ],
    'fa': [
      (
        baslik: 'ذخیره‌سازی محلی داده‌ها',
        aciklama:
            'تعداد ذکر، ذکر انتخابی، شهر و زبان، آخرین صفحات خوانده‌شده و '
            'نشانک‌های قرآن، برگزیده‌های اسماء الحسنی، گزارش روزه رمضان و '
            'داده‌های ترک عادت (Kamu Spotu) تنها در دستگاه شما '
            '(SharedPreferences) و بسته سالانه ۸۱ استان ترکیه '
            '(tr_{year}.json.gz) به‌صورت آفلاین ذخیره می‌شوند و به هیچ '
            'سروری ارسال نمی‌گردند. در صورت فعال بودن Android Auto Backup، '
            'ممکن است سیستم‌عامل پشتیبان تهیه کند.',
      ),
      (
        baslik: 'اتصال به اینترنت',
        aciklama:
            'برای شهرهای ترکیه، بسته سالانه اوقات شرعی دیانت / İmsakiyem '
            '(tr_{year}.json.gz) به‌صورت ناشناس از github.com/yunsemrd/'
            'Zikirmatik (vakit-data) دریافت می‌شود؛ هیچ شناسه شهر، GPS یا '
            'داده شخصی ارسال نمی‌شود. در صورت نیاز به پشتیبان، تنها شناسه '
            'منطقه دیانت به ezanvakti.imsakiyem.com، ezanvakti.emushaf.net و '
            'namazvakti.mtopal.dev فرستاده می‌شود (بدون GPS). برای شهرهای '
            'جهان و GPS از api.aladhan.com استفاده می‌شود.',
      ),
      (
        baslik: 'استفاده از موقعیت مکانی',
        aciklama:
            'جهت قبله تنها با استفاده از حسگرهای موقعیت و قطب‌نمای دستگاه شما '
            'روی خود دستگاه محاسبه می‌شود و مختصات به هیچ سروری ارسال '
            'نمی‌گردد. تنها زمانی که در بخش انتخاب شهر به‌طور مشخص جستجوی '
            'شهر با GPS را درخواست کنید، مختصات شما برای دریافت اوقات شرعی '
            'به api.aladhan.com ارسال می‌شود.',
      ),
      (
        baslik: 'مجوزها',
        aciklama:
            'اعلان‌ها به صورت محلی روی دستگاه شما زمان‌بندی می‌شوند. اگر مجوز '
            'اعلان را ندهید، یادآوری ارسال نخواهد شد. بدون مجوز هشدار دقیق، '
            'ممکن است یادآوری‌ها چند دقیقه تأخیر داشته باشند.',
      ),
      (
        baslik: 'بدون تبلیغات و تحلیل',
        aciklama:
            'این برنامه فاقد هرگونه شبکه تبلیغاتی، ابزار تحلیل یا ردیابی است '
            'و هیچ داده‌ای با اشخاص ثالث به اشتراک گذاشته نمی‌شود.',
      ),
      (
        baslik: 'حریم خصوصی کودکان',
        aciklama:
            'این برنامه برای کودکان طراحی نشده است و آگاهانه اطلاعاتی از '
            'کودکان جمع‌آوری نمی‌کند.',
      ),
    ],
    'ur': [
      (
        baslik: 'مقامی ڈیٹا اسٹوریج',
        aciklama:
            'تسبیح کی تعداد، منتخب ذکر، شہر اور زبان، قرآن کے صفحات و بک '
            'مارکس، اسماء الحسنیٰ کے پسندیدہ نام، رمضان روزہ ریکارڈ اور عادات '
            'ترک کرنے کا ڈیٹا (Kamu Spotu) صرف آپ کے آلے (SharedPreferences) '
            'میں اور ترکی کے 81 صوبوں کا سالانہ پیکج (tr_{year}.json.gz) آف '
            'لائن محفوظ رہتا ہے۔ اگر Android Auto Backup فعال ہو تو سسٹم '
            'ترتیبات کے مطابق بیک اپ لے سکتا ہے۔',
      ),
      (
        baslik: 'انٹرنیٹ کنکشن',
        aciklama:
            'ترکی کے شہروں کے لیے سالانہ دیانت / İmsakiyem اوقاتِ نماز پیکج '
            '(tr_{year}.json.gz) github.com/yunsemrd/Zikirmatik (vakit-data) '
            'سے گمنام طور پر ڈاؤن لوڈ ہوتا ہے؛ اس میں شہر کا ID، GPS یا ذاتی '
            'ڈیٹا نہیں بھیجا جاتا۔ متبادل کی صورت میں ezanvakti.imsakiyem.com، '
            'ezanvakti.emushaf.net اور namazvakti.mtopal.dev کو صرف دیانت ضلع '
            'ID بھیجی جاتی ہے (GPS نہیں)۔ عالمی شہروں اور GPS کے لیے '
            'api.aladhan.com استعمال ہوتا ہے۔',
      ),
      (
        baslik: 'مقام کا استعمال',
        aciklama:
            'قبلہ کی سمت صرف آپ کے آلے کے لوکیشن اور کمپاس سینسرز کے ذریعے '
            'آلے پر ہی حساب کی جاتی ہے اور آپ کے کوآرڈینیٹس کسی سرور کو نہیں '
            'بھیجے جاتے۔ صرف اس صورت میں جب آپ شہر منتخب کرنے والے مینو میں '
            'واضح طور پر GPS سے شہر تلاش کرنے کی درخواست کریں، نماز کے '
            'اوقات حاصل کرنے کے لیے کوآرڈینیٹس api.aladhan.com کو بھیجے جاتے '
            'ہیں۔',
      ),
      (
        baslik: 'اجازتیں',
        aciklama:
            'اطلاعات آپ کے آلے پر مقامی طور پر شیڈول کی جاتی ہیں۔ اگر آپ '
            'اطلاعات کی اجازت نہیں دیتے تو کوئی یاددہانی نہیں بھیجی جائے گی۔ '
            'درست الارم کی اجازت کے بغیر یاددہانیاں چند منٹ تاخیر سے آ سکتی '
            'ہیں۔',
      ),
      (
        baslik: 'کوئی اشتہارات یا اینالیٹکس نہیں',
        aciklama:
            'ایپ میں کوئی اشتہاری نیٹ ورک، اینالیٹکس یا ٹریکنگ SDK شامل نہیں '
            'ہے۔ تیسرے فریق کے ساتھ کوئی ڈیٹا شیئر نہیں کیا جاتا۔',
      ),
      (
        baslik: 'بچوں کی رازداری',
        aciklama:
            'یہ ایپ بچوں کے لیے نہیں ہے اور جان بوجھ کر بچوں سے کوئی ڈیٹا '
            'اکٹھا نہیں کرتی۔',
      ),
    ],
    'id': [
      (
        baslik: 'Penyimpanan Data Lokal',
        aciklama:
            'Jumlah zikir, zikir pilihan, kota dan bahasa, halaman terakhir '
            'dan penanda Al-Qur\'an, favorit Asmaul Husna, catatan puasa '
            'Ramadan, serta data pelacakan Kamu Spotu disimpan secara lokal '
            '(SharedPreferences); paket tahunan 81 provinsi Turki '
            '(tr_{year}.json.gz) juga disimpan luring di perangkat Anda dan '
            'tidak dikirim ke server mana pun. Jika Android Auto Backup aktif, '
            'sistem dapat mencadangkan data sesuai pengaturan perangkat.',
      ),
      (
        baslik: 'Koneksi Internet',
        aciklama:
            'Untuk kota di Turki, paket waktu salat tahunan Diyanet / '
            'İmsakiyem (tr_{year}.json.gz) diunduh secara anonim dari '
            'github.com/yunsemrd/Zikirmatik (vakit-data) tanpa mengirim ID '
            'kota, GPS, atau data pribadi. Sebagai cadangan, hanya ID distrik '
            'Diyanet yang dikirim ke ezanvakti.imsakiyem.com, '
            'ezanvakti.emushaf.net, dan namazvakti.mtopal.dev (tanpa GPS). '
            'api.aladhan.com dipakai untuk kota dunia, GPS, dan cadangan.',
      ),
      (
        baslik: 'Penggunaan Lokasi',
        aciklama:
            'Arah kiblat dihitung di perangkat Anda menggunakan sensor lokasi '
            'dan kompas tanpa mengirim koordinat ke server mana pun. Hanya '
            'saat Anda secara eksplisit meminta pencarian kota via GPS di '
            'pemilih kota, koordinat Anda dikirim ke api.aladhan.com untuk '
            'mengambil waktu salat.',
      ),
      (
        baslik: 'Izin',
        aciklama:
            'Notifikasi dijadwalkan secara lokal di perangkat Anda. Jika Anda '
            'tidak memberikan izin notifikasi, pengingat tidak akan dikirim. '
            'Tanpa izin alarm tepat waktu, pengingat dapat tertunda beberapa '
            'menit.',
      ),
      (
        baslik: 'Tanpa Iklan atau Analitik',
        aciklama:
            'Aplikasi ini tidak mengandung jaringan iklan, analitik, atau SDK '
            'pelacakan. Tidak ada data yang dibagikan kepada pihak ketiga.',
      ),
      (
        baslik: 'Privasi Anak',
        aciklama:
            'Aplikasi ini tidak ditujukan untuk anak-anak dan tidak secara '
            'sadar mengumpulkan data dari anak-anak.',
      ),
    ],
    'ms': [
      (
        baslik: 'Storan Data Setempat',
        aciklama:
            'Bilangan zikir, zikir pilihan, bandar dan bahasa, halaman '
            'terakhir dan penanda Al-Quran, kegemaran Asmaul Husna, log puasa '
            'Ramadan serta data penjejakan Kamu Spotu disimpan secara setempat '
            '(SharedPreferences); pakej tahunan 81 wilayah Turki '
            '(tr_{year}.json.gz) turut disimpan luar talian pada peranti anda. '
            'Jika Android Auto Backup diaktifkan, sistem mungkin menyertakan '
            'data dalam sandaran mengikut tetapan peranti.',
      ),
      (
        baslik: 'Sambungan Internet',
        aciklama:
            'Bagi bandar di Turki, pakej waktu solat tahunan Diyanet / '
            'İmsakiyem (tr_{year}.json.gz) dimuat turun secara tanpa nama '
            'daripada github.com/yunsemrd/Zikirmatik (vakit-data) tanpa '
            'menghantar ID bandar, GPS atau data peribadi. Sebagai sandaran, '
            'hanya ID daerah Diyanet dihantar ke ezanvakti.imsakiyem.com, '
            'ezanvakti.emushaf.net dan namazvakti.mtopal.dev (tiada GPS). '
            'api.aladhan.com digunakan untuk bandar dunia, GPS dan sandaran.',
      ),
      (
        baslik: 'Penggunaan Lokasi',
        aciklama:
            'Arah kiblat dikira pada peranti anda menggunakan penderia lokasi '
            'dan kompas tanpa menghantar koordinat ke mana-mana pelayan. Hanya '
            'apabila anda meminta carian bandar melalui GPS secara jelas dalam '
            'pemilih bandar, koordinat anda dihantar ke api.aladhan.com untuk '
            'mendapatkan waktu solat.',
      ),
      (
        baslik: 'Kebenaran',
        aciklama:
            'Pemberitahuan dijadualkan secara setempat pada peranti anda. Jika '
            'anda tidak memberikan kebenaran pemberitahuan, tiada peringatan '
            'akan dihantar. Tanpa kebenaran penggera tepat, peringatan mungkin '
            'terlewat beberapa minit.',
      ),
      (
        baslik: 'Tiada Iklan atau Analitik',
        aciklama:
            'Aplikasi ini tidak mengandungi rangkaian iklan, analitik atau SDK '
            'penjejakan. Tiada data dikongsi dengan pihak ketiga.',
      ),
      (
        baslik: 'Privasi Kanak-kanak',
        aciklama:
            'Aplikasi ini tidak ditujukan kepada kanak-kanak dan tidak '
            'mengumpul data daripada kanak-kanak secara sengaja.',
      ),
    ],
    'es': [
      (
        baslik: 'Almacenamiento local de datos',
        aciklama:
            'Tu contador de dhikr, el dhikr seleccionado, la ciudad y el '
            'idioma, las últimas páginas y marcadores del Corán, favoritos de '
            'Esmaül Hüsna, registro de ayuno y datos de Kamu Spotu se guardan '
            'localmente (SharedPreferences); el paquete anual de 81 provincias '
            'de Turquía (tr_{year}.json.gz) se almacena sin conexión en tu '
            'dispositivo. Si Android Auto Backup está activo, el sistema puede '
            'incluir estos datos según tu configuración.',
      ),
      (
        baslik: 'Conexión a Internet',
        aciklama:
            'Para ciudades de Turquía, el paquete anual Diyanet / İmsakiyem '
            '(tr_{year}.json.gz) se descarga de forma anónima desde '
            'github.com/yunsemrd/Zikirmatik (vakit-data) sin enviar ID de '
            'ciudad, GPS ni datos personales. Como respaldo, solo se envían '
            'ID de distrito Diyanet a ezanvakti.imsakiyem.com, '
            'ezanvakti.emushaf.net y namazvakti.mtopal.dev (sin GPS). '
            'api.aladhan.com se usa para ciudades del mundo, GPS y respaldo.',
      ),
      (
        baslik: 'Uso de la ubicación',
        aciklama:
            'La dirección de la Qibla se calcula en tu dispositivo mediante '
            'los sensores de ubicación y brújula sin enviar tus coordenadas a '
            'ningún servidor. Tus coordenadas solo se envían a api.aladhan.com '
            'para obtener los horarios de oración cuando solicitas '
            'explícitamente la búsqueda de ciudad por GPS en el selector de '
            'ciudades.',
      ),
      (
        baslik: 'Permisos',
        aciklama:
            'Las notificaciones se programan localmente en tu dispositivo. Si '
            'no concedes el permiso de notificaciones, no se enviarán '
            'recordatorios. Sin permiso de alarmas exactas, los recordatorios '
            'pueden retrasarse unos minutos.',
      ),
      (
        baslik: 'Sin anuncios ni analítica',
        aciklama:
            'La aplicación no incluye redes publicitarias ni SDK de analítica '
            'o seguimiento. No se comparten datos con terceros.',
      ),
      (
        baslik: 'Privacidad infantil',
        aciklama:
            'La aplicación no está dirigida a menores y no recopila '
            'conscientemente datos de niños.',
      ),
    ],
    'it': [
      (
        baslik: 'Archiviazione locale dei dati',
        aciklama:
            'Il conteggio del dhikr, il dhikr selezionato, città e lingua, le '
            'ultime pagine e i segnalibri del Corano, i preferiti di Esmaül '
            'Hüsna, il registro del Ramadan e i dati di Kamu Spotu sono '
            'salvati localmente (SharedPreferences); il pacchetto annuale '
            'delle 81 province turche (tr_{year}.json.gz) è salvato offline '
            'sul dispositivo. Se Android Auto Backup è attivo, il sistema può '
            'includere questi dati nel backup.',
      ),
      (
        baslik: 'Connessione Internet',
        aciklama:
            'Per le città in Turchia, il pacchetto annuale Diyanet / İmsakiyem '
            '(tr_{year}.json.gz) viene scaricato in modo anonimo da '
            'github.com/yunsemrd/Zikirmatik (vakit-data) senza inviare ID '
            'città, GPS o dati personali. Come riserva, solo gli ID Diyanet '
            'sono inviati a ezanvakti.imsakiyem.com, ezanvakti.emushaf.net e '
            'namazvakti.mtopal.dev (niente GPS). api.aladhan.com è usato per '
            'il resto del mondo, il GPS e come riserva.',
      ),
      (
        baslik: 'Utilizzo della posizione',
        aciklama:
            'La direzione della Qibla viene calcolata sul dispositivo tramite '
            'i sensori di posizione e bussola senza inviare le coordinate ad '
            'alcun server. Solo quando richiedi esplicitamente la ricerca '
            'della città tramite GPS nel selettore città, le tue coordinate '
            'vengono inviate a api.aladhan.com per ottenere gli orari di '
            'preghiera.',
      ),
      (
        baslik: 'Autorizzazioni',
        aciklama:
            'Le notifiche vengono programmate localmente sul dispositivo. Se '
            'non concedi l\'autorizzazione alle notifiche, non verrà inviato '
            'alcun promemoria. Senza l\'autorizzazione agli allarmi esatti, i '
            'promemoria potrebbero subire un ritardo di alcuni minuti.',
      ),
      (
        baslik: 'Nessuna pubblicità o analitica',
        aciklama:
            'L\'app non contiene reti pubblicitarie, strumenti di analisi o '
            'SDK di tracciamento. Nessun dato viene condiviso con terze parti.',
      ),
      (
        baslik: 'Privacy dei minori',
        aciklama:
            'L\'app non è destinata ai bambini e non raccoglie consapevolmente '
            'dati da minori.',
      ),
    ],
    'nl': [
      (
        baslik: 'Lokale gegevensopslag',
        aciklama:
            'Uw dhikr-teller, geselecteerde dhikr, stad en taal, laatst '
            'gelezen Koran-pagina\'s en bladwijzers, Esmaül Hüsna-favorieten, '
            'Ramadan-logboek en Kamu Spotu-gegevens worden lokaal opgeslagen '
            '(SharedPreferences); het jaarlijkse pakket voor 81 Turkse '
            'provincies (tr_{year}.json.gz) wordt offline op uw apparaat '
            'bewaard. Als Android Auto Backup is ingeschakeld, kan het systeem '
            'app-gegevens meenemen in de back-up.',
      ),
      (
        baslik: 'Internetverbinding',
        aciklama:
            'Voor Turkse steden wordt het jaarlijkse Diyanet-/İmsakiyem-'
            'pakket (tr_{year}.json.gz) anoniem gedownload via '
            'github.com/yunsemrd/Zikirmatik (vakit-data) zonder stads-ID, GPS '
            'of persoonsgegevens te verzenden. Als back-up ontvangen '
            'ezanvakti.imsakiyem.com, ezanvakti.emushaf.net en '
            'namazvakti.mtopal.dev alleen Diyanet-district-ID\'s (geen GPS). '
            'api.aladhan.com wordt gebruikt voor wereldsteden, GPS en back-up.',
      ),
      (
        baslik: 'Locatiegebruik',
        aciklama:
            'De Qibla-richting wordt op uw apparaat berekend met behulp van '
            'de locatie- en kompassensoren zonder uw coördinaten naar een '
            'server te verzenden. Alleen wanneer u in de stadskiezer '
            'uitdrukkelijk om GPS-stadsopzoeking vraagt, worden uw '
            'coördinaten naar api.aladhan.com verzonden om gebedstijden op te '
            'halen.',
      ),
      (
        baslik: 'Machtigingen',
        aciklama:
            'Meldingen worden lokaal op uw apparaat gepland. Als u geen '
            'toestemming geeft voor meldingen, worden er geen herinneringen '
            'verzonden. Zonder toestemming voor exacte alarmen kunnen '
            'herinneringen enkele minuten vertraging oplopen.',
      ),
      (
        baslik: 'Geen advertenties of analyses',
        aciklama:
            'De app bevat geen advertentienetwerken, analytics- of '
            'tracking-SDK\'s. Er worden geen gegevens gedeeld met derden.',
      ),
      (
        baslik: 'Privacy van kinderen',
        aciklama:
            'De app is niet gericht op kinderen en verzamelt niet bewust '
            'gegevens van kinderen.',
      ),
    ],
    'bs': [
      (
        baslik: 'Lokalno čuvanje podataka',
        aciklama:
            'Broj zikra, odabrani zikr, grad i jezik, posljednje stranice i '
            'oznake Kur\'ana, favoriti Esmaul Husna, evidencija posta i podaci '
            'Kamu Spotu čuvaju se lokalno (SharedPreferences), dok se godišnji '
            'paket za 81 pokrajinu Turske (tr_{year}.json.gz) čuva offline na '
            'uređaju i ne šalje se na servere. Ako je uključen Android Auto '
            'Backup, sistem može uključiti podatke u sigurnosnu kopiju.',
      ),
      (
        baslik: 'Internet veza',
        aciklama:
            'Za gradove Turske godišnji Diyanet / İmsakiyem paket vremena '
            '(tr_{year}.json.gz) preuzima se anonimno s github.com/yunsemrd/'
            'Zikirmatik (vakit-data) bez slanja ID-a grada, GPS-a ili ličnih '
            'podataka. Kao rezerva, samo Diyanet ID-ovi šalju se na '
            'ezanvakti.imsakiyem.com, ezanvakti.emushaf.net i '
            'namazvakti.mtopal.dev (bez GPS-a). api.aladhan.com koristi se za '
            'svjetske gradove, GPS i rezervu.',
      ),
      (
        baslik: 'Korištenje lokacije',
        aciklama:
            'Pravac Kible se izračunava na vašem uređaju pomoću senzora '
            'lokacije i kompasa bez slanja koordinata na bilo koji server. '
            'Vaše koordinate se šalju na api.aladhan.com za preuzimanje '
            'namaskih vremena samo kada u izborniku grada izričito zatražite '
            'pretragu grada putem GPS-a.',
      ),
      (
        baslik: 'Dozvole',
        aciklama:
            'Obavještenja se zakazuju lokalno na vašem uređaju. Ako ne '
            'odobrite dozvolu za obavještenja, podsjetnici se neće slati. Bez '
            'dozvole za tačne alarme podsjetnici mogu kasniti nekoliko minuta.',
      ),
      (
        baslik: 'Bez reklama i analitike',
        aciklama:
            'Aplikacija ne sadrži oglasne mreže, analitiku niti SDK-ove za '
            'praćenje. Podaci se ne dijele s trećim stranama.',
      ),
      (
        baslik: 'Privatnost djece',
        aciklama:
            'Aplikacija nije namijenjena djeci i svjesno ne prikuplja podatke '
            'od djece.',
      ),
    ],
    'sq': [
      (
        baslik: 'Ruajtja lokale e të dhënave',
        aciklama:
            'Numri i dhikrit, dhikri i zgjedhur, qyteti dhe gjuha, faqet dhe '
            'shënuesit e Kuranit, të preferuarat e Esmaul Husna, regjistri i '
            'agjërimit dhe të dhënat e Kamu Spotu ruhen lokalisht '
            '(SharedPreferences); paketa vjetore e 81 provincave të Turqisë '
            '(tr_{year}.json.gz) ruhet jashtë linje në pajisjen tuaj. Nëse '
            'Android Auto Backup është aktiv, sistemi mund t\'i përfshijë të '
            'dhënat në kopjen rezervë.',
      ),
      (
        baslik: 'Lidhja me internetin',
        aciklama:
            'Për qytetet e Turqisë, paketa vjetore Diyanet / İmsakiyem '
            '(tr_{year}.json.gz) shkarkohet në mënyrë anonime nga '
            'github.com/yunsemrd/Zikirmatik (vakit-data) pa dërguar ID '
            'qyteti, GPS ose të dhëna personale. Si rezervë, vetëm ID-të e '
            'Diyanetit dërgohen te ezanvakti.imsakiyem.com, '
            'ezanvakti.emushaf.net dhe namazvakti.mtopal.dev (pa GPS). '
            'api.aladhan.com përdoret për qytetet e botës, GPS dhe rezervë.',
      ),
      (
        baslik: 'Përdorimi i vendndodhjes',
        aciklama:
            'Drejtimi i Kiblës llogaritet në pajisjen tuaj duke përdorur '
            'sensorët e vendndodhjes dhe busullës pa dërguar koordinatat në '
            'asnjë server. Vetëm kur kërkoni shprehimisht gjetjen e qytetit '
            'me GPS në zgjedhësin e qyteteve, koordinatat tuaja dërgohen te '
            'api.aladhan.com për të marrë kohët e namazit.',
      ),
      (
        baslik: 'Lejet',
        aciklama:
            'Njoftimet planifikohen lokalisht në pajisjen tuaj. Nëse nuk jepni '
            'leje për njoftime, nuk do të dërgohen rikujtues. Pa leje për '
            'alarme të sakta, rikujtuesit mund të vonohen disa minuta.',
      ),
      (
        baslik: 'Pa reklama dhe pa analitikë',
        aciklama:
            'Aplikacioni nuk përmban rrjete reklamash, analitikë apo SDK '
            'gjurmimi. Asnjë e dhënë nuk ndahet me palë të treta.',
      ),
      (
        baslik: 'Privatësia e fëmijëve',
        aciklama:
            'Aplikacioni nuk u drejtohet fëmijëve dhe nuk mbledh me vetëdije '
            'të dhëna nga fëmijët.',
      ),
    ],
  };

  static const Map<String, ({String baslik, String aciklama})>
  _surumKontroluMap = {
    'tr': (
      baslik: 'Sürüm Kontrolü',
      aciklama:
          'Uygulama, yeni bir sürüm olup olmadığını görmek için günde en fazla '
          'bir kez GitHub Releases API adresine (api.github.com) anonim bir '
          'istek gönderir. Bu istekte kişisel veri, konum veya cihaz kimliği '
          'gönderilmez. Güncelleme dosyası yalnızca siz "Güncelle" satırına '
          'dokunduğunuzda indirilir; iptal ederseniz yarım kalan dosya silinir.',
    ),
    'en': (
      baslik: 'Version Check',
      aciklama:
          'To check whether a new version is available, the app sends an '
          'anonymous request to the GitHub Releases API (api.github.com) at '
          'most once a day. No personal data, location, or device identifiers '
          'are sent with this request. The update file is downloaded only when '
          'you tap the "Update" row; if you cancel, the partial file is deleted.',
    ),
    'ar': (
      baslik: 'فحص الإصدار',
      aciklama:
          'للتحقق من توفر إصدار جديد، يرسل التطبيق طلبًا مجهولاً إلى واجهة '
          'GitHub Releases (api.github.com) مرة واحدة على الأكثر يوميًا. لا '
          'تُرسل أي بيانات شخصية أو موقع أو معرّفات جهاز مع هذا الطلب. ولا '
          'يُتنزَّل ملف التحديث إلا عند النقر على سطر "تحديث"، وإذا ألغيت '
          'العملية يُحذف الملف غير المكتمل.',
    ),
    'de': (
      baslik: 'Versionsprüfung',
      aciklama:
          'Um zu prüfen, ob eine neue Version verfügbar ist, sendet die App '
          'höchstens einmal täglich eine anonyme Anfrage an die '
          'GitHub-Releases-API (api.github.com). Dabei werden keine '
          'persönlichen Daten, Standortdaten oder Gerätekennungen übertragen. '
          'Die Updatedatei wird nur heruntergeladen, wenn Sie auf die Zeile '
          '„Aktualisieren“ tippen; bei Abbruch wird die unvollständige Datei '
          'gelöscht.',
    ),
    'fr': (
      baslik: 'Vérification de version',
      aciklama:
          'Pour vérifier si une nouvelle version est disponible, l’application '
          'envoie au plus une fois par jour une requête anonyme à l’API GitHub '
          'Releases (api.github.com). Aucune donnée personnelle, localisation '
          'ou identifiant d’appareil n’est transmis. Le fichier de mise à jour '
          'n’est téléchargé que lorsque vous touchez la ligne « Mettre à jour » ; '
          'en cas d’annulation, le fichier partiel est supprimé.',
    ),
    'ru': (
      baslik: 'Проверка версии',
      aciklama:
          'Чтобы проверить наличие новой версии, приложение не чаще одного '
          'раза в день отправляет анонимный запрос к API GitHub Releases '
          '(api.github.com). При этом не передаются персональные данные, '
          'местоположение или идентификаторы устройства. Файл обновления '
          'загружается только после нажатия на строку «Обновить»; при отмене '
          'незавершённый файл удаляется.',
    ),
    'az': (
      baslik: 'Versiya yoxlaması',
      aciklama:
          'Yeni versiyanın olub-olmadığını yoxlamaq üçün tətbiq gündə ən çoxu '
          'bir dəfə GitHub Releases API (api.github.com) ünvanına anonim sorğu '
          'göndərir. Bu sorğu ilə şəxsi məlumat, məkan və ya cihaz '
          'identifikatoru göndərilmir. Yeniləmə faylı yalnız siz "Yenilə" '
          'sətrinə toxunduqda endirilir; ləğv etsəniz yarımçıq fayl silinir.',
    ),
    'uz': (
      baslik: 'Versiyani tekshirish',
      aciklama:
          'Yangi versiya mavjudligini tekshirish uchun ilova kuniga ko‘pi '
          'bilan bir marta GitHub Releases API (api.github.com) manziliga '
          'anonim so‘rov yuboradi. Bu so‘rovda shaxsiy ma’lumotlar, joylashuv '
          'yoki qurilma identifikatorlari yuborilmaydi. Yangilanish fayli faqat '
          'siz "Yangilash" qatoriga bosganingizda yuklanadi; bekor qilsangiz '
          'chala fayl o‘chiriladi.',
    ),
    'kk': (
      baslik: 'Нұсқаны тексеру',
      aciklama:
          'Жаңа нұсқа бар-жоғын тексеру үшін қолданба күніне кемінде бір рет '
          'GitHub Releases API (api.github.com) мекенжайына анонимді сұрау '
          'жібереді. Бұл сұраумен жеке деректер, орналасқан жер немесе '
          'құрылғы идентификаторлары жіберілмейді. Жаңарту файлы тек сіз '
          '«Жаңарту» жолына басқанда жүктеледі; болдырмасаңыз, аяқталмаған '
          'файл жойылады.',
    ),
    'fa': (
      baslik: 'بررسی نسخه',
      aciklama:
          'برای بررسی وجود نسخه جدید، برنامه حداکثر یک بار در روز یک درخواست '
          'ناشناس به API انتشارهای GitHub (api.github.com) ارسال می‌کند. هیچ '
          'داده شخصی، موقعیت مکانی یا شناسه دستگاهی با این درخواست ارسال '
          'نمی‌شود. فایل به‌روزرسانی تنها زمانی دانلود می‌شود که روی سطر '
          '«به‌روزرسانی» ضربه بزنید؛ در صورت لغو، فایل ناقص حذف می‌شود.',
    ),
    'ur': (
      baslik: 'ورژن کی جانچ',
      aciklama:
          'یہ جانچنے کے لیے کہ آیا کوئی نیا ورژن دستیاب ہے، ایپ دن میں زیادہ '
          'سے زیادہ ایک بار GitHub Releases API (api.github.com) پر ایک گمنام '
          'درخواست بھیجتی ہے۔ اس درخواست کے ساتھ کوئی ذاتی ڈیٹا، مقام یا آلے '
          'کی شناخت نہیں بھیجی جاتی۔ اپ ڈیٹ فائل صرف اس وقت ڈاؤن لوڈ ہوتی ہے '
          'جب آپ "اپ ڈیٹ" والی سطر پر ٹیپ کریں؛ منسوخ کرنے پر نامکمل فائل '
          'حذف کر دی جاتی ہے۔',
    ),
    'id': (
      baslik: 'Pemeriksaan Versi',
      aciklama:
          'Untuk memeriksa apakah ada versi baru, aplikasi mengirim permintaan '
          'anonim ke API GitHub Releases (api.github.com) paling banyak sekali '
          'sehari. Tidak ada data pribadi, lokasi, atau pengenal perangkat yang '
          'dikirim. Berkas pembaruan hanya diunduh saat Anda mengetuk baris '
          '"Perbarui"; jika dibatalkan, berkas yang belum lengkap dihapus.',
    ),
    'ms': (
      baslik: 'Pemeriksaan Versi',
      aciklama:
          'Untuk menyemak sama ada versi baharu tersedia, aplikasi menghantar '
          'permintaan tanpa nama ke API GitHub Releases (api.github.com) paling '
          'banyak sekali sehari. Tiada data peribadi, lokasi atau pengecam '
          'peranti dihantar. Fail kemas kini hanya dimuat turun apabila anda '
          'mengetik baris "Kemas kini"; jika dibatalkan, fail separa dipadam.',
    ),
    'es': (
      baslik: 'Comprobación de versión',
      aciklama:
          'Para comprobar si hay una nueva versión, la aplicación envía como '
          'máximo una vez al día una solicitud anónima a la API de GitHub '
          'Releases (api.github.com). No se envían datos personales, ubicación '
          'ni identificadores del dispositivo. El archivo de actualización solo '
          'se descarga al tocar la fila "Actualizar"; si cancelas, el archivo '
          'incompleto se elimina.',
    ),
    'it': (
      baslik: 'Controllo versione',
      aciklama:
          'Per verificare se è disponibile una nuova versione, l’app invia al '
          'massimo una volta al giorno una richiesta anonima all’API GitHub '
          'Releases (api.github.com). Nessun dato personale, posizione o '
          'identificatore del dispositivo viene inviato. Il file di '
          'aggiornamento viene scaricato solo quando tocchi la riga "Aggiorna"; '
          'se annulli, il file incompleto viene eliminato.',
    ),
    'nl': (
      baslik: 'Versiecontrole',
      aciklama:
          'Om te controleren of er een nieuwe versie is, stuurt de app maximaal '
          'één keer per dag een anoniem verzoek naar de GitHub Releases-API '
          '(api.github.com). Er worden geen persoonsgegevens, locatie of '
          'apparaat-ID\'s verzonden. Het updatebestand wordt pas gedownload als '
          'je op de regel "Bijwerken" tikt; bij annuleren wordt het '
          'onvolledige bestand verwijderd.',
    ),
    'bs': (
      baslik: 'Provjera verzije',
      aciklama:
          'Da provjeri postoji li nova verzija, aplikacija najviše jednom '
          'dnevno šalje anoniman zahtjev GitHub Releases API-ju '
          '(api.github.com). Pritom se ne šalju lični podaci, lokacija ni '
          'identifikatori uređaja. Datoteka ažuriranja preuzima se samo kada '
          'dodirnete red "Ažuriraj"; ako otkažete, nedovršena datoteka se '
          'briše.',
    ),
    'sq': (
      baslik: 'Kontrolli i versionit',
      aciklama:
          'Për të kontrolluar nëse ka një version të ri, aplikacioni dërgon më '
          'së shumti një herë në ditë një kërkesë anonime te API-ja GitHub '
          'Releases (api.github.com). Me këtë kërkesë nuk dërgohen të dhëna '
          'personale, vendndodhje ose identifikues të pajisjes. Skedari i '
          'përditësimit shkarkohet vetëm kur prekni rreshtin "Përditëso"; nëse '
          'anuloni, skedari i papërfunduar fshihet.',
    ),
  };

  @visibleForTesting
  static List<({String baslik, String aciklama})> maddelerForDil(
    String dil, {
    bool fdroid = fdroidDerlemesi,
  }) {
    final temel = _maddelerMap[dil] ?? _maddelerMap['en']!;
    if (fdroid) return List.unmodifiable(temel);
    final surumKontrolu = _surumKontroluMap[dil] ?? _surumKontroluMap['en']!;
    return [...temel, surumKontrolu];
  }

  @visibleForTesting
  static String sonGuncellemeForDil(String dil) =>
      _sonGuncellemeMap[dil] ?? _sonGuncellemeMap['en']!;

  Future<void> _githubAc() async {
    final uri = Uri.parse('https://github.com/yunsemrd');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, dil, _) {
        final maddeler = maddelerForDil(dil);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(ceviri('gizlilik'), textDirection: metinYonu),
          ),
          body: AppBackground(
            showKaaba: false,
            child: SafeArea(
              top: false,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                itemCount: maddeler.length + 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            ceviri('gizlilik_kisa'),
                            textDirection: metinYonu,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.5,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sonGuncellemeForDil(dil),
                            textDirection: metinYonu,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    );
                  }

                  if (index <= maddeler.length) {
                    final maddeIndex = index - 1;
                    final madde = maddeler[maddeIndex];
                    return _GizlilikMaddeKarti(
                      sira: maddeIndex + 1,
                      baslik: madde.baslik,
                      aciklama: madde.aciklama,
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: AppCard(
                      onTap: _githubAc,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.code_rounded,
                            color: AppColors.gold,
                            size: 19,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'GitHub',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'github.com/yunsemrd',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.open_in_new_rounded,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GizlilikMaddeKarti extends StatelessWidget {
  final int sira;
  final String baslik;
  final String aciklama;

  const _GizlilikMaddeKarti({
    required this.sira,
    required this.baslik,
    required this.aciklama,
  });

  @override
  Widget build(BuildContext context) {
    final metinTemasi = Theme.of(context).textTheme;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            textDirection: metinYonu,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$sira.',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  baslik,
                  textDirection: metinYonu,
                  style: metinTemasi.titleMedium?.copyWith(
                    color: AppColors.gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            aciklama,
            textDirection: metinYonu,
            style: metinTemasi.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
