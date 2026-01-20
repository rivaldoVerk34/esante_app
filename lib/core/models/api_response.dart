import 'dart:convert';

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? errors;
  final int statusCode;
  final DateTime timestamp;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
    required this.statusCode,
    required this.timestamp,
  });

  // Factory pour créer depuis JSON
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      errors: json['errors'] != null
          ? Map<String, dynamic>.from(json['errors'] as Map)
          : null,
      statusCode: json['statusCode'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  // Méthode pour créer depuis une réponse HTTP
  factory ApiResponse.fromResponse(
    Map<String, dynamic> response,
    T Function(dynamic) fromJsonT,
  ) {
    return ApiResponse.fromJson(response, fromJsonT);
  }

  // Pour les erreurs
  factory ApiResponse.error({
    required String message,
    int statusCode = 500,
    Map<String, dynamic>? errors,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      data: null,
      errors: errors,
      statusCode: statusCode,
      timestamp: DateTime.now(),
    );
  }

  // Pour les succès
  factory ApiResponse.success({
    required String message,
    T? data,
    int statusCode = 200,
  }) {
    return ApiResponse<T>(
      success: true,
      message: message,
      data: data,
      errors: null,
      statusCode: statusCode,
      timestamp: DateTime.now(),
    );
  }

  // Convertir en Map
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'errors': errors,
      'statusCode': statusCode,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Vérifier si c'est un succès
  bool get isSuccess => success;

  // Vérifier s'il y a des erreurs
  bool get hasErrors => errors != null && errors!.isNotEmpty;

  // Méthodes utilitaires
  static ApiResponse<T> fromDynamic<T>(
    dynamic response,
    T Function(dynamic) fromJsonT,
  ) {
    if (response is Map<String, dynamic>) {
      return ApiResponse.fromJson(response, fromJsonT);
    } else if (response is String) {
      return ApiResponse.fromJson(jsonDecode(response), fromJsonT);
    } else {
      return ApiResponse.error(
        message: 'Format de réponse invalide',
        statusCode: 500,
      );
    }
  }

  @override
  String toString() {
    return 'ApiResponse{success: $success, message: $message, data: $data}';
  }
}