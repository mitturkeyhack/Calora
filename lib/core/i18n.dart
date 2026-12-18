import 'dart:ui';

enum AppRegion { tr, eu, us }

class CaloraI18n {
  /// Automatically detect initial region from Android system locale (no onboarding language wall!)
  static AppRegion detectSystemRegion() {
    final locale = PlatformDispatcher.instance.locale;
    final lang = locale.languageCode.toLowerCase();
    final country = (locale.countryCode ?? '').toUpperCase();
    if (lang == 'tr' || country == 'TR') return AppRegion.tr;
    if (country == 'US' || country == 'CA') return AppRegion.us;
    if (const {'DE', 'FR', 'ES', 'IT', 'NL', 'GB', 'SE', 'PL', 'BE', 'AT', 'CH', 'PT'}.contains(country) ||
        const {'de', 'fr', 'es', 'it', 'nl', 'pt', 'pl'}.contains(lang)) {
      return AppRegion.eu;
    }
    return AppRegion.tr; // Default to TR for Türkiye users when emulator locale is generic
  }

  static bool isTR(AppRegion region) => region == AppRegion.tr;

  static String regionLabel(AppRegion r) {
    switch (r) {
      case AppRegion.tr:
        return 'Türkiye (TR • ₺)';
      case AppRegion.eu:
        return 'Avrupa (EU • €)';
      case AppRegion.us:
        return 'ABD (US • \$)';
    }
  }

  static String monthlyPrice(AppRegion r) {
    switch (r) {
      case AppRegion.tr:
        return '₺79,99';
      case AppRegion.eu:
        return '€5,99';
      case AppRegion.us:
        return '\$7.99';
    }
  }

  static String yearlyPrice(AppRegion r) {
    switch (r) {
      case AppRegion.tr:
        return '₺499,99';
      case AppRegion.eu:
        return '€34,99';
      case AppRegion.us:
        return '\$44.99';
    }
  }

  static String yearlyMonthlyEq(AppRegion r) {
    switch (r) {
      case AppRegion.tr:
        return '₺41,66 / ay';
      case AppRegion.eu:
        return '€2,91 / mo';
      case AppRegion.us:
        return '\$3.75 / mo';
    }
  }

  static String timeGreeting(AppRegion region) {
    final h = DateTime.now().hour;
    final tr = isTR(region);
    if (h >= 5 && h < 12) return tr ? 'Günaydın' : 'Good Morning';
    if (h >= 12 && h < 17) return tr ? 'Tünaydın' : 'Good Afternoon';
    if (h >= 17 && h < 22) return tr ? 'İyi akşamlar' : 'Good Evening';
    return tr ? 'İyi geceler' : 'Good Night';
  }

  static String formattedToday(AppRegion region) {
    final now = DateTime.now();
    if (isTR(region)) {
      const months = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
      const days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
      return '${now.day} ${months[now.month - 1]} • ${days[now.weekday - 1]}';
    }
    const monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const daysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return '${monthsEn[now.month - 1]} ${now.day} • ${daysEn[now.weekday - 1]}';
  }

  static String fastingGuide(String plan, AppRegion region) {
    final tr = isTR(region);
    switch (plan) {
      case '14:10':
        return tr
            ? '14 saat açlık / 10 saat beslenme • Başlangıç için en rahat ritim'
            : '14h fast / 10h eating window • Gentle beginner rhythm';
      case '18:6':
        return tr
            ? '18 saat açlık / 6 saat beslenme • İleri seviye derin yağ yakımı'
            : '18h fast / 6h eating window • Advanced deep fat burn';
      case '20:4':
        return tr
            ? '20 saat açlık / 4 saat beslenme • Savaşçı protokolü & yüksek otofaji'
            : '20h fast / 4h eating window • Warrior protocol & autophagy';
      default:
        return tr
            ? '16 saat açlık / 8 saat beslenme • Bilimsel olarak en popüler yağ yakımı'
            : '16h fast / 8h eating window • Most popular science-backed fat burn';
    }
  }
}
