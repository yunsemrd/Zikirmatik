import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
            'yalnızca cihazınızda (SharedPreferences) saklanır ve hiçbir '
            'sunucuya gönderilmez. Android Auto Backup açıksa işletim sistemi '
            'cihaz ayarlarınıza bağlı olarak bu verileri yedekleyebilir.',
      ),
      (
        baslik: 'İnternet Bağlantısı',
        aciklama:
            'Namaz vakitleri için Türkiye şehirlerinde yalnızca Diyanet ilçe '
            'kimliği ezanvakti.imsakiyem.com servisine (ve yedek servisler '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev\'e) iletilir; GPS '
            'koordinatı gönderilmez. Dünya şehirleri, özel şehirler ve GPS '
            'koordinatları için birincil servis, Türkiye için yedek servis '
            'olarak api.aladhan.com kullanılır. Konumunuz hesap oluşturmak '
            'için kullanılmaz ve tarafımızca saklanmaz.',
      ),
      (
        baslik: 'Konum Kullanımı',
        aciklama:
            'Kıble yönü yalnızca cihazınızın konum ve pusula sensörleriyle '
            'cihaz üzerinde hesaplanır; konumunuz hiçbir sunucuya gönderilmez.',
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
            'are stored only on your device (SharedPreferences) and never sent '
            'to a server. If Android Auto Backup is enabled, the operating '
            'system may include this data in its backup depending on your '
            'device settings.',
      ),
      (
        baslik: 'Internet Connection',
        aciklama:
            'For prayer times, cities in Turkey send only Diyanet district IDs '
            'to ezanvakti.imsakiyem.com (and backup services '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev); no GPS coordinates '
            'are sent there. api.aladhan.com is used for worldwide cities, '
            'custom cities, GPS coordinates, and fallback. Your location is '
            'not used to create an account and is not stored by us.',
      ),
      (
        baslik: 'Location Usage',
        aciklama:
            'The qibla direction is calculated on your device using its '
            'location and compass sensors; your location is not sent to any '
            'server.',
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
            'جهازك فقط (SharedPreferences)، ولا تُرسل إلى أي خادم. إذا كان '
            'النسخ الاحتياطي التلقائي لنظام Android مفعّلًا، فقد يضمّن النظام '
            'هذه البيانات وفق إعدادات جهازك.',
      ),
      (
        baslik: 'الاتصال بالإنترنت',
        aciklama:
            'لعرض مواقيت الصلاة، تُرسل لمدن تركيا معرّفات المناطق التابعة '
            'للديانة فقط إلى ezanvakti.imsakiyem.com (والخدمتين الاحتياطيتين '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev)، ولا تُرسل إليها '
            'إحداثيات GPS. وتُستخدم خدمة api.aladhan.com لمدن العالم والمدن '
            'المخصصة وإحداثيات GPS وكخدمة احتياطية. لا يُستخدم موقعك لإنشاء '
            'حساب ولا نحتفظ به.',
      ),
      (
        baslik: 'استخدام الموقع',
        aciklama:
            'يُحسب اتجاه القبلة على جهازك باستخدام مستشعرات الموقع والبوصلة، '
            'ولا يُرسل موقعك إلى أي خادم.',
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
            'zur Gewohnheitsaufgabe (Kamu Spotu) werden ausschließlich lokal '
            'auf Ihrem Gerät (SharedPreferences) gespeichert und niemals an '
            'einen Server gesendet. Ist Android Auto Backup aktiviert, kann '
            'das Betriebssystem diese Daten je nach Geräteeinstellung sichern.',
      ),
      (
        baslik: 'Internetverbindung',
        aciklama:
            'Für Gebetszeiten in Städten der Türkei werden nur Diyanet-'
            'Bezirks-IDs an ezanvakti.imsakiyem.com (sowie die Ersatzdienste '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) gesendet (keine '
            'GPS-Koordinaten). api.aladhan.com wird für weltweite Städte, '
            'benutzerdefinierte Städte, GPS-Koordinaten und als Ersatzdienst '
            'verwendet. Ihr Standort wird nicht zur Kontoerstellung verwendet '
            'und nicht von uns gespeichert.',
      ),
      (
        baslik: 'Standortnutzung',
        aciklama:
            'Die Qibla-Richtung wird mithilfe der Standort- und '
            'Kompasssensoren direkt auf Ihrem Gerät berechnet; Ihr Standort '
            'wird an keinen Server übertragen.',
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
            'enregistrés uniquement sur votre appareil (SharedPreferences) et '
            'ne sont jamais envoyés à un serveur. Si Android Auto Backup est '
            'activé, le système peut inclure ces données dans sa sauvegarde '
            'selon les réglages de votre appareil.',
      ),
      (
        baslik: 'Connexion Internet',
        aciklama:
            'Pour les horaires de prière des villes de Turquie, seuls les '
            'identifiants de district Diyanet sont envoyés à '
            'ezanvakti.imsakiyem.com (ainsi qu\'aux services de secours '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) ; aucune '
            'coordonnée GPS n\'y est transmise. api.aladhan.com est utilisé '
            'pour les villes du monde, les villes personnalisées, les '
            'coordonnées GPS et en secours. Votre position n\'est pas utilisée '
            'pour créer un compte et n\'est pas conservée par nos soins.',
      ),
      (
        baslik: 'Utilisation de la localisation',
        aciklama:
            'La direction de la Qibla est calculée sur votre appareil à l\'aide '
            'des capteurs de localisation et de boussole ; votre position '
            'n\'est envoyée à aucun serveur.',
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
            'привычек (Kamu Spotu) хранятся только на вашем устройстве '
            '(SharedPreferences) и никогда не отправляются на сервер. Если '
            'включён Android Auto Backup, система может включать эти данные в '
            'резервную копию в зависимости от настроек устройства.',
      ),
      (
        baslik: 'Подключение к интернету',
        aciklama:
            'Для расписания намаза в городах Турции на '
            'ezanvakti.imsakiyem.com (и резервные сервисы '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) передаются только '
            'идентификаторы районов Диянета (GPS-координаты туда не '
            'отправляются). Сервис api.aladhan.com используется для городов '
            'мира, пользовательских городов, GPS-координат и в качестве '
            'резервного. Ваше местоположение не используется для создания '
            'учётной записи и не сохраняется нами.',
      ),
      (
        baslik: 'Использование геолокации',
        aciklama:
            'Направление Киблы вычисляется непосредственно на вашем '
            'устройстве с помощью датчиков геолокации и компаса; ваши '
            'координаты не отправляются ни на какой сервер.',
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
            'məlumatları yalnız cihazınızda (SharedPreferences) saxlanılır və '
            'heç bir serverə göndərilmir. Android Auto Backup açıqdırsa, '
            'əməliyyat sistemi cihaz ayarlarınızdan asılı olaraq bu '
            'məlumatları ehtiyat nüsxəsinə daxil edə bilər.',
      ),
      (
        baslik: 'İnternet Bağlantısı',
        aciklama:
            'Namaz vaxtları üçün Türkiyə şəhərlərində yalnız Diyanət rayon '
            'kimliyi ezanvakti.imsakiyem.com (və ehtiyat xidmətlər '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) xidmətinə '
            'göndərilir (GPS koordinatı göndərilmir). Dünya şəhərləri, xüsusi '
            'şəhərlər, GPS koordinatları və ehtiyat hesablama üçün '
            'api.aladhan.com istifadə olunur. Məkanınız hesab yaratmaq üçün '
            'istifadə edilmir və tərəfimizdən saxlanılmır.',
      ),
      (
        baslik: 'Məkan İstifadəsi',
        aciklama:
            'Qiblə istiqaməti yalnız cihazınızın məkan və kompas sensorları '
            'ilə cihazda hesablanır; məkanınız heç bir serverə göndərilmir.',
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
            'odatlarni tashlash kuzatuv maʼlumotlari faqat qurilmangizda '
            '(SharedPreferences) saqlanadi va hech qanday serverga '
            'yuborilmaydi. Android Auto Backup yoqilgan boʻlsa, operatsion '
            'tizim qurilma sozlamalariga koʻra bu maʼlumotlarni zaxiralashi '
            'mumkin.',
      ),
      (
        baslik: 'Internetga ulanish',
        aciklama:
            'Namoz vaqtlari uchun Turkiya shaharlarida faqat Diyanet tuman '
            'IDsi ezanvakti.imsakiyem.com (hamda zaxira xizmatlar '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) xizmatiga '
            'yuboriladi (GPS koordinatalari yuborilmaydi). Dunyo shaharlari, '
            'maxsus shaharlar, GPS koordinatalari va zaxira hisoblash uchun '
            'api.aladhan.com ishlatiladi. Joylashuvingiz hisob yaratish uchun '
            'ishlatilmaydi va biz tomonimizdan saqlanmaydi.',
      ),
      (
        baslik: 'Joylashuvdan foydalanish',
        aciklama:
            'Qibla yoʻnalishi faqat qurilmangizning joylashuv va kompas '
            'datchiklari yordamida qurilmaning oʻzida hisoblanadi; '
            'joylashuvingiz hech bir serverga yuborilmaydi.',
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
            'Зікір саны, таңдалған зікір, қала және тіл таңдауы, Құранның '
            'соңғы оқылған беттері мен бетбелгілері, Асмаул Хусна таңдаулылары, '
            'Рамазан оразасы жазбасы және Kamu Spotu әдеттерден арылу бақылау '
            'деректері тек құрылғыңызда (SharedPreferences) сақталады және '
            'ешбір серверге жіберілмейді. Android Auto Backup қосулы болса, '
            'жүйе құрылғы баптауларына байланысты бұл деректерді сақтық '
            'көшірмеге қосуы мүмкін.',
      ),
      (
        baslik: 'Интернет байланысы',
        aciklama:
            'Намаз уақыттары үшін Түркия қалаларында тек Диянет аудан '
            'идентификаторы ezanvakti.imsakiyem.com (және қосалқы қызметтер '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) қызметіне '
            'жіберіледі (GPS координаттары жіберілмейді). Әлем қалалары, '
            'қосылған қалалар, GPS координаттары және қосалқы есептеулер '
            'үшін api.aladhan.com пайдаланылады. Орналасқан жеріңіз тіркелгі '
            'жасау үшін пайдаланылмайды және біз тарапымыздан сақталмайды.',
      ),
      (
        baslik: 'Орынды пайдалану',
        aciklama:
            'Құбыла бағыты тек құрылғыңыздың орналасу және компас '
            'сенсорлары арқылы құрылғыда есептеледі; орналасқан жеріңіз ешбір '
            'серверге жіберілмейді.',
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
            'تعداد ذکر، ذکر انتخابی، شهر و تنظیمات زبان، آخرین صفحات خوانده‌شده '
            'و نشانک‌های قرآن، موارد برگزیده اسماء الحسنی، گزارش روزه رمضان و '
            'داده‌های پیگیری ترک عادت (Kamu Spotu) فقط در دستگاه شما '
            '(SharedPreferences) ذخیره می‌شود و به هیچ سروری ارسال نمی‌گردد. '
            'اگر Android Auto Backup فعال باشد، سیستم‌عامل ممکن است بسته به '
            'تنظیمات دستگاه این داده‌ها را پشتیبان‌گیری کند.',
      ),
      (
        baslik: 'اتصال به اینترنت',
        aciklama:
            'برای اوقات شرعی شهرهای ترکیه تنها شناسه منطقه دیانت به '
            'ezanvakti.imsakiyem.com (و سرویس‌های پشتیبان '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) ارسال می‌شود و '
            'مختصات GPS به آنجا ارسال نمی‌گردد. سرویس api.aladhan.com برای '
            'شهرهای جهان، شهرهای دلخواه، مختصات GPS و به‌عنوان پشتیبان '
            'استفاده می‌شود. موقعیت شما برای ساخت حساب استفاده نمی‌شود و '
            'توسط ما ذخیره نمی‌گردد.',
      ),
      (
        baslik: 'استفاده از موقعیت مکانی',
        aciklama:
            'جهت قبله تنها با استفاده از حسگرهای موقعیت و قطب‌نمای دستگاه شما '
            'روی خود دستگاه محاسبه می‌شود و موقعیت مکانی به هیچ سروری ارسال '
            'نمی‌شود.',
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
            'آپ کی تسبیح کی تعداد، منتخب ذکر، شہر اور زبان کی ترجیح، قرآن کے '
            'آخری پڑھے گئے صفحات اور بک مارکس، اسماء الحسنیٰ کے پسندیدہ نام، '
            'رمضان کے روزوں کا ریکارڈ اور عادات ترک کرنے کی ٹریکنگ کا ڈیٹا '
            '(Kamu Spotu) صرف آپ کے آلے (SharedPreferences) میں محفوظ ہوتا '
            'ہے اور کسی سرور کو نہیں بھیجا جاتا۔ اگر Android Auto Backup فعال '
            'ہو تو آپ کے آلے کی ترتیبات کے مطابق آپریٹنگ سسٹم اسے بیک اپ میں '
            'شامل کر سکتا ہے۔',
      ),
      (
        baslik: 'انٹرنیٹ کنکشن',
        aciklama:
            'نماز کے اوقات کے لیے ترکی کے شہروں کا صرف دیانت ضلع آئی ڈی '
            'ezanvakti.imsakiyem.com (اور متبادل سروسز '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) کو بھیجا جاتا ہے '
            '(وہاں GPS کوآرڈینیٹس نہیں بھیجے جاتے)۔ دنیا کے شہروں، حسبِ '
            'منشا شہروں، GPS کوآرڈینیٹس اور متبادل حساب کے لیے '
            'api.aladhan.com استعمال ہوتا ہے۔ آپ کا مقام اکاؤنٹ بنانے کے لیے '
            'استعمال نہیں ہوتا اور ہم اسے محفوظ نہیں کرتے۔',
      ),
      (
        baslik: 'مقام کا استعمال',
        aciklama:
            'قبلہ کی سمت صرف آپ کے آلے کے لوکیشن اور کمپاس سینسرز کے ذریعے '
            'آلے پر ہی حساب کی جاتی ہے؛ آپ کا مقام کسی سرور کو نہیں بھیجا جاتا۔',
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
            'Jumlah zikir, zikir pilihan, kota dan preferensi bahasa, halaman '
            'terakhir dibaca dan penanda Al-Qur\'an, favorit Asmaul Husna, '
            'catatan puasa Ramadan, serta data pelacakan berhenti kebiasaan '
            '(Kamu Spotu) hanya disimpan di perangkat Anda (SharedPreferences) '
            'dan tidak pernah dikirim ke server. Jika Android Auto Backup '
            'aktif, sistem operasi dapat menyertakan data ini dalam cadangan '
            'sesuai pengaturan perangkat Anda.',
      ),
      (
        baslik: 'Koneksi Internet',
        aciklama:
            'Untuk waktu salat kota di Turki, hanya ID distrik Diyanet yang '
            'dikirim ke ezanvakti.imsakiyem.com (serta layanan cadangan '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev); koordinat GPS '
            'tidak dikirim ke sana. api.aladhan.com digunakan untuk kota '
            'dunia, kota khusus, koordinat GPS, dan cadangan. Lokasi Anda '
            'tidak digunakan untuk membuat akun dan tidak kami simpan.',
      ),
      (
        baslik: 'Penggunaan Lokasi',
        aciklama:
            'Arah kiblat dihitung di perangkat Anda menggunakan sensor lokasi '
            'dan kompas; lokasi Anda tidak dikirim ke server mana pun.',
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
            'Bilangan zikir, zikir pilihan, bandar dan pilihan bahasa, halaman '
            'terakhir dibaca dan penanda buku Al-Quran, kegemaran Asmaul '
            'Husna, log puasa Ramadan serta data penjejakan berhenti tabiat '
            '(Kamu Spotu) hanya disimpan pada peranti anda (SharedPreferences) '
            'dan tidak pernah dihantar ke pelayan. Jika Android Auto Backup '
            'diaktifkan, sistem pengendalian mungkin menyertakan data ini '
            'dalam sandaran bergantung pada tetapan peranti anda.',
      ),
      (
        baslik: 'Sambungan Internet',
        aciklama:
            'Untuk waktu solat bandar di Turki, hanya ID daerah Diyanet '
            'dihantar ke ezanvakti.imsakiyem.com (serta perkhidmatan sandaran '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev); koordinat GPS '
            'tidak dihantar ke sana. api.aladhan.com digunakan bagi bandar '
            'seluruh dunia, bandar tersuai, koordinat GPS dan sandaran. '
            'Lokasi anda tidak digunakan untuk mencipta akaun dan tidak '
            'disimpan oleh kami.',
      ),
      (
        baslik: 'Penggunaan Lokasi',
        aciklama:
            'Arah kiblat dikira pada peranti anda menggunakan penderia lokasi '
            'dan kompas; lokasi anda tidak dihantar ke mana-mana pelayan.',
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
            'idioma, las últimas páginas leídas y marcadores del Corán, los '
            'favoritos de Esmaül Hüsna, el registro de ayuno de Ramadán y los '
            'datos de seguimiento para dejar hábitos (Kamu Spotu) se guardan '
            'únicamente en tu dispositivo (SharedPreferences) y nunca se '
            'envían a ningún servidor. Si Android Auto Backup está activado, '
            'el sistema operativo puede incluir estos datos en su copia de '
            'seguridad según la configuración del dispositivo.',
      ),
      (
        baslik: 'Conexión a Internet',
        aciklama:
            'Para los horarios de oración en ciudades de Turquía, solo se '
            'envían los identificadores de distrito de Diyanet a '
            'ezanvakti.imsakiyem.com (y a los servicios de respaldo '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev); no reciben '
            'coordenadas GPS. api.aladhan.com se utiliza para ciudades del '
            'mundo, ciudades personalizadas, coordenadas GPS y respaldo. Tu '
            'ubicación no se utiliza para crear cuentas ni la almacenamos '
            'nosotros.',
      ),
      (
        baslik: 'Uso de la ubicación',
        aciklama:
            'La dirección de la Qibla se calcula en tu dispositivo mediante '
            'los sensores de ubicación y brújula; tu ubicación no se envía a '
            'ningún servidor.',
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
            'Il conteggio del dhikr, il dhikr selezionato, la città e la '
            'lingua, le ultime pagine lette e i segnalibri del Corano, i '
            'preferiti di Esmaül Hüsna, il registro del digiuno del Ramadan e '
            'i dati di monitoraggio per smettere con le abitudini (Kamu Spotu) '
            'sono salvati solo sul dispositivo (SharedPreferences) e non '
            'vengono mai inviati a server. Se Android Auto Backup è attivo, il '
            'sistema operativo può includere questi dati nel backup in base '
            'alle impostazioni del dispositivo.',
      ),
      (
        baslik: 'Connessione Internet',
        aciklama:
            'Per gli orari di preghiera delle città in Turchia vengono inviati '
            'solo gli ID di distretto Diyanet a ezanvakti.imsakiyem.com (e ai '
            'servizi di riserva ezanvakti.emushaf.net / '
            'namazvakti.mtopal.dev); non ricevono coordinate GPS. '
            'api.aladhan.com è utilizzato per le città del mondo, le città '
            'personalizzate, le coordinate GPS e come riserva. La tua posizione '
            'non viene usata per creare account e non viene memorizzata da noi.',
      ),
      (
        baslik: 'Utilizzo della posizione',
        aciklama:
            'La direzione della Qibla viene calcolata sul dispositivo tramite '
            'i sensori di posizione e bussola; la tua posizione non viene '
            'inviata ad alcun server.',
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
            'Uw dhikr-teller, geselecteerde dhikr, stad en taalvoorkeur, '
            'laatst gelezen Koran-pagina\'s en bladwijzers, Esmaül '
            'Hüsna-favorieten, het Ramadan-vastenlogboek en gegevens voor het '
            'stoppen met gewoonten (Kamu Spotu) worden uitsluitend op uw '
            'apparaat opgeslagen (SharedPreferences) en nooit naar een server '
            'verzonden. Als Android Auto Backup is ingeschakeld, kan het '
            'besturingssysteem deze gegevens afhankelijk van uw '
            'apparaatinstellingen opnemen in de back-up.',
      ),
      (
        baslik: 'Internetverbinding',
        aciklama:
            'Voor gebedstijden in Turkse steden worden alleen Diyanet-'
            'district-ID\'s verzonden naar ezanvakti.imsakiyem.com (en de '
            'reservediensten ezanvakti.emushaf.net / namazvakti.mtopal.dev); '
            'deze ontvangen geen GPS-coördinaten. api.aladhan.com wordt '
            'gebruikt voor wereldsteden, aangepaste steden, GPS-coördinaten '
            'en als reservedienst. Uw locatie wordt niet gebruikt om een '
            'account aan te maken en wordt niet door ons opgeslagen.',
      ),
      (
        baslik: 'Locatiegebruik',
        aciklama:
            'De Qibla-richting wordt op uw apparaat berekend met behulp van '
            'de locatie- en kompassensoren; uw locatie wordt naar geen enkele '
            'server verzonden.',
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
            'Broj zikra, odabrani zikr, grad i jezik, posljednje pročitane '
            'stranice i oznake Kur\'ana, favoriti Esmaul Husna, evidencija '
            'ramazanskog posta i podaci o praćenju odvikavanja od navika '
            '(Kamu Spotu) čuvaju se isključivo na vašem uređaju '
            '(SharedPreferences) i nikada se ne šalju na server. Ako je '
            'uključen Android Auto Backup, operativni sistem može uključiti '
            'ove podatke u sigurnosnu kopiju ovisno o postavkama uređaja.',
      ),
      (
        baslik: 'Internet veza',
        aciklama:
            'Za namaska vremena u gradovima Turske servisu '
            'ezanvakti.imsakiyem.com (te rezervnim servisima '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) šalju se samo '
            'Diyanet ID-ovi okruga (GPS koordinate se tamo ne šalju). '
            'api.aladhan.com se koristi za svjetske gradove, prilagođene '
            'gradove, GPS koordinate i kao rezervni servis. Vaša lokacija se '
            'ne koristi za kreiranje računa i mi je ne pohranjujemo.',
      ),
      (
        baslik: 'Korištenje lokacije',
        aciklama:
            'Pravac Kible se izračunava na vašem uređaju pomoću senzora '
            'lokacije i kompasa; vaša lokacija se ne šalje ni na jedan server.',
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
            'Numri i dhikrit, dhikri i zgjedhur, qyteti dhe gjuha e preferuar, '
            'faqet e fundit të lexuara dhe shënuesit e Kuranit, të preferuarat '
            'e Esmaul Husna, regjistri i agjërimit të Ramazanit dhe të dhënat '
            'e ndjekjes së lënies së zakoneve (Kamu Spotu) ruhen vetëm në '
            'pajisjen tuaj (SharedPreferences) dhe nuk dërgohen kurrë në '
            'server. Nëse Android Auto Backup është aktiv, sistemi operativ '
            'mund t\'i përfshijë këto të dhëna në kopjen rezervë sipas '
            'cilësimeve të pajisjes.',
      ),
      (
        baslik: 'Lidhja me internetin',
        aciklama:
            'Për kohët e namazit në qytetet e Turqisë, te '
            'ezanvakti.imsakiyem.com (dhe shërbimet rezervë '
            'ezanvakti.emushaf.net / namazvakti.mtopal.dev) dërgohen vetëm '
            'ID-të e rretheve të Diyanetit (nuk dërgohen koordinata GPS). '
            'api.aladhan.com përdoret për qytetet e botës, qytetet e '
            'personalizuara, koordinatat GPS dhe si shërbim rezervë. '
            'Vendndodhja juaj nuk përdoret për të krijuar llogari dhe nuk '
            'ruhet nga ne.',
      ),
      (
        baslik: 'Përdorimi i vendndodhjes',
        aciklama:
            'Drejtimi i Kiblës llogaritet në pajisjen tuaj duke përdorur '
            'sensorët e vendndodhjes dhe busullës; vendndodhja juaj nuk '
            'dërgohet në asnjë server.',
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
  static List<({String baslik, String aciklama})> maddelerForDil(String dil) {
    final temel = _maddelerMap[dil] ?? _maddelerMap['en']!;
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
