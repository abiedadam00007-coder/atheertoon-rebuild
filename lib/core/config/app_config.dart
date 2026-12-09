class AppConfig {
  static const String appName = 'AtheerToon';
  static const String packageName = 'com.atheertoon.app';
  static const String versionName = '2.1.0';
  static const int versionCode = 43;

  // API & CDN endpoints observed in binary analysis
  static const String apiBaseUrl = 'https://api.atheertoon.com/api/v1';
  static const String webAppUrl = 'https://app.atheertoon.com';
  static const String cdnBaseUrl = 'https://cdn.atheertoon.com';
  static const String telegramUrl = 'https://t.me/AtheerToon';

  // Clean-room offline demo mode so the app runs out-of-the-box without auth
  static const bool useDemoCatalogByDefault = true;

  // Deep link schemes
  static const List<String> deepLinkSchemes = ['atheer', 'atheertoon'];
}
