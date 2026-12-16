class AppConfig {
  AppConfig._();

  static const String appName = 'Apnaa Restro';
  static const String appTagline = 'Smart POS System for Restaurants & Cafes';
  static const String appVersion = '1.8.0';
  static const String supportEmail = 'hr@codechaintech.com';

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://restro.apnaa.in/backend/api/v1',
  );

  static const String socketUrl = String.fromEnvironment(
    'SOCKET_IO_URL',
    defaultValue: 'https://restro.apnaa.in/backend',
  );

  static const String imagesBaseUrl = String.fromEnvironment(
    'IMAGES_BASE_URL',
    defaultValue: 'https://restro.apnaa.in/backend',
  );

  static const String frontendDomain = 'https://restro.apnaa.in';

  static String getImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final normalized = path.startsWith('/') ? path : '/$path';
    return '$imagesBaseUrl$normalized';
  }
}
