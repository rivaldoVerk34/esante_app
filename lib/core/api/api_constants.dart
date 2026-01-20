class ApiConstants {
  // Remplacez par votre URL d'API
  static const String baseUrl = 'https://votre-api.com';
  
  // Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String profile = '/user/profile';
  static const String patients = '/patients';
  static const String appointments = '/appointments';
  static const String prescriptions = '/prescriptions';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}