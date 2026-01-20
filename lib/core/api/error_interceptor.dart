import 'package:dio/dio.dart';

class ErrorInterceptor extends Interceptor {
  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Personnaliser les erreurs
    if (err.response != null) {
      switch (err.response!.statusCode) {
        case 401:
          // Gérer l'expiration du token
          // Par exemple: naviguer vers l'écran de login
          break;
        case 403:
          // Accès interdit
          break;
        case 404:
          // Ressource non trouvée
          break;
        case 500:
          // Erreur serveur
          break;
      }
    }
    
    // Vous pouvez logger l'erreur ici
    print('API Error: ${err.message}');
    
    return handler.next(err);
  }
}