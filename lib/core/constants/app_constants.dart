/// Constantes globales de l'application
class AppConstants {
  // Configuration de l'application
  static const String appName = 'Santé Afrique';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  
  // URLs API
  static const String baseUrl = 'https://api.santeafrique.com';
  static const String apiVersion = '/v1';
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Cache
  static const Duration cacheDuration = Duration(minutes: 5);
  
  // Stockage local
  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String languageKey = 'app_language';
  static const String themeKey = 'app_theme';
  
  // Téléconsultation
  static const int maxConsultationDuration = 3600; // 1 heure
  
  // Validation
  static const int minPasswordLength = 6;
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
}