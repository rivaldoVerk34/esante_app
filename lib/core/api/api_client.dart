
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:5000/api';
  static const Duration timeout = Duration(seconds: 30);
  
  late Dio _dio;
  
  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: timeout,
      receiveTimeout: timeout,
      sendTimeout: timeout,
      contentType: 'application/json',
      headers: {
        'Accept': 'application/json',
        'Accept-Language': 'fr',
      },
    ));
    
    // Intercepteurs
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Ajouter le token JWT
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        
        // Log des requêtes
        if (kDebugMode) {
          print('🌐 API Request: ${options.method} ${options.path}');
          if (options.data != null) {
            print('📦 Request Data: ${options.data}');
          }
        }
        
        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (kDebugMode) {
          print('✅ API Response: ${response.statusCode} ${response.requestOptions.path}');
        }
        return handler.next(response);
      },
      onError: (DioException error, handler) {
        if (kDebugMode) {
          print('🔴 API Error: ${error.type}');
          print('🔴 Path: ${error.requestOptions.path}');
          print('🔴 Status: ${error.response?.statusCode}');
          print('🔴 Message: ${error.message}');
          print('🔴 Response: ${error.response?.data}');
        }
        
        // Gestion spécifique des erreurs
        if (error.response?.statusCode == 401) {
          // Token expiré - déconnecter l'utilisateur
          _handleUnauthorized();
        }
        
        return handler.next(error);
      },
    ));
  }
  
  void _handleUnauthorized() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    // Vous pouvez aussi éventuellement naviguer vers la page de login
  }
  
  // GET
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.get(
      path,
      queryParameters: queryParameters,
    );
  }
  
  // POST
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
    );
  }
  
  // PUT
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
    );
  }
  
  // DELETE
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
    );
  }
  
  // UPLOAD FILE
  Future<Response> uploadFile(
    String path,
    String filePath, {
    String fieldName = 'file',
    Map<String, dynamic>? data,
  }) async {
    final formData = FormData.fromMap({
      ...?data,
      fieldName: await MultipartFile.fromFile(filePath),
    });
    
    return await _dio.post(
      path,
      data: formData,
    );
  }
  
  // Télécharger un fichier
  Future<String> downloadFile(
    String url,
    String savePath,
  ) async {
    await _dio.download(url, savePath);
    return savePath;
  }
}