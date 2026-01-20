import 'package:sante_afrique/core/constants/app_constants.dart';

/// Tous les endpoints API de l'application
class ApiEndpoints {
  // Authentication
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  
  // User Management
  static const String userProfile = '/users/profile';
  static const String updateProfile = '/users/profile/update';
  
  // Doctors
  static const String doctors = '/doctors';
  static const String doctorProfile = '/doctors/{id}';
  static const String searchDoctors = '/doctors/search';
  
  // Appointments
  static const String appointments = '/appointments';
  static const String bookAppointment = '/appointments/book';
  static const String cancelAppointment = '/appointments/{id}/cancel';
  
  // Helper method pour construire des URLs complètes
  static String buildUrl(String endpoint, {Map<String, String>? pathParams}) {
    String url = AppConstants.baseUrl + AppConstants.apiVersion + endpoint;
    
    if (pathParams != null) {
      pathParams.forEach((key, value) {
        url = url.replaceAll('{$key}', value);
      });
    }
    
    return url;
  }
}