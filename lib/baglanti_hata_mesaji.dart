import 'languages.dart';

String baglantiAcilamadiMesaji() {
  return switch (LanguageManager.current) {
    'tr' => 'Bağlantı açılamadı.',
    'ar' => 'تعذّر فتح الرابط.',
    'de' => 'Link konnte nicht geöffnet werden.',
    'fr' => 'Impossible d’ouvrir le lien.',
    'ru' => 'Не удалось открыть ссылку.',
    'az' => 'Bağlantı açıla bilmədi.',
    'uz' => 'Havolani ochib bo‘lmadi.',
    'kk' => 'Сілтемені ашу мүмкін болмады.',
    'fa' => 'باز کردن پیوند ممکن نشد.',
    'ur' => 'لنک کھولاجا نہیں سکا۔',
    'id' => 'Tautan tidak dapat dibuka.',
    'ms' => 'Pautan tidak dapat dibuka.',
    'es' => 'No se pudo abrir el enlace.',
    'it' => 'Impossibile aprire il link.',
    'nl' => 'Link kon niet worden geopend.',
    'bs' => 'Link nije moguće otvoriti.',
    'sq' => 'Lidhja nuk u hap dot.',
    'en' || _ => 'Could not open the link.',
  };
}
