import 'languages.dart';

/// Uygulama içi güncelleme satırı ve indirme diyaloğu metinleri.
///
/// Drawer ve diyalog aynı metinleri kullandığı için 18 dildeki karşılıklar
/// tek yerde tutulur.
class GuncellemeMetinleri {
  GuncellemeMetinleri._();

  static const Map<String, Map<String, String>> _ceviriler = {
    'tr': {
      'guncelle': 'Güncelle',
      'guncelleme_indiriliyor': 'Güncelleme indiriliyor',
      'iptal': 'İptal',
    },
    'en': {
      'guncelle': 'Update',
      'guncelleme_indiriliyor': 'Downloading update',
      'iptal': 'Cancel',
    },
    'ar': {
      'guncelle': 'تحديث',
      'guncelleme_indiriliyor': 'جارٍ تنزيل التحديث',
      'iptal': 'إلغاء',
    },
    'de': {
      'guncelle': 'Aktualisieren',
      'guncelleme_indiriliyor': 'Update wird heruntergeladen',
      'iptal': 'Abbrechen',
    },
    'fr': {
      'guncelle': 'Mettre à jour',
      'guncelleme_indiriliyor': 'Téléchargement de la mise à jour',
      'iptal': 'Annuler',
    },
    'ru': {
      'guncelle': 'Обновить',
      'guncelleme_indiriliyor': 'Загрузка обновления',
      'iptal': 'Отмена',
    },
    'az': {
      'guncelle': 'Yenilə',
      'guncelleme_indiriliyor': 'Yeniləmə endirilir',
      'iptal': 'Ləğv et',
    },
    'uz': {
      'guncelle': 'Yangilash',
      'guncelleme_indiriliyor': 'Yangilanish yuklanmoqda',
      'iptal': 'Bekor qilish',
    },
    'kk': {
      'guncelle': 'Жаңарту',
      'guncelleme_indiriliyor': 'Жаңарту жүктелуде',
      'iptal': 'Болдырмау',
    },
    'fa': {
      'guncelle': 'به‌روزرسانی',
      'guncelleme_indiriliyor': 'در حال دانلود به‌روزرسانی',
      'iptal': 'لغو',
    },
    'ur': {
      'guncelle': 'اپ ڈیٹ',
      'guncelleme_indiriliyor': 'اپ ڈیٹ ڈاؤن لوڈ ہو رہی ہے',
      'iptal': 'منسوخ',
    },
    'id': {
      'guncelle': 'Perbarui',
      'guncelleme_indiriliyor': 'Mengunduh pembaruan',
      'iptal': 'Batal',
    },
    'ms': {
      'guncelle': 'Kemas kini',
      'guncelleme_indiriliyor': 'Memuat turun kemas kini',
      'iptal': 'Batal',
    },
    'es': {
      'guncelle': 'Actualizar',
      'guncelleme_indiriliyor': 'Descargando actualización',
      'iptal': 'Cancelar',
    },
    'it': {
      'guncelle': 'Aggiorna',
      'guncelleme_indiriliyor': "Download dell'aggiornamento",
      'iptal': 'Annulla',
    },
    'nl': {
      'guncelle': 'Bijwerken',
      'guncelleme_indiriliyor': 'Update downloaden',
      'iptal': 'Annuleren',
    },
    'bs': {
      'guncelle': 'Ažuriraj',
      'guncelleme_indiriliyor': 'Preuzimanje ažuriranja',
      'iptal': 'Otkaži',
    },
    'sq': {
      'guncelle': 'Përditëso',
      'guncelleme_indiriliyor': 'Po shkarkohet përditësimi',
      'iptal': 'Anulo',
    },
  };

  static String ceviri(String dil, String anahtar) {
    return _ceviriler[dil]?[anahtar] ??
        _ceviriler['en']?[anahtar] ??
        _ceviriler['tr']?[anahtar] ??
        anahtar;
  }

  static String aktif(String anahtar) => ceviri(aktifDil, anahtar);
}
