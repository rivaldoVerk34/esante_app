
import 'package:sante_afrique/core/api/api_client.dart';
import 'package:sante_afrique/core/models/api_response.dart';
import 'package:sante_afrique/core/models/patient.dart';
import 'package:sante_afrique/features/prescriptions/prescription_view_page.dart';

class ApiService {
  final ApiClient _client = ApiClient();

  // ========== AUTHENTIFICATION ==========
  
  Future<ApiResponse<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
        'device_id': await _getDeviceId(),
      },
    );
    
    return ApiResponse.fromJson(
      response.data,
      (json) => Map<String, dynamic>.from(json),
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
  }) async {
    final response = await _client.post(
      '/auth/register',
      data: {
        'email': email,
        'password': password,
        'first_name': firstName,
        'last_name': lastName,
        'phone': phone,
        'role': 'patient',
      },
    );
    
    return ApiResponse.fromJson(
      response.data,
      (json) => Map<String, dynamic>.from(json),
    );
  }

  // ========== PATIENTS ==========
  
  Future<ApiResponse<List<Patient>>> getPatients({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final response = await _client.get(
      '/patients',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search != null) 'search': search,
      },
    );
    
    return ApiResponse.fromJson(
      response.data,
      (json) => (json as List).map((e) => Patient.fromJson(e)).toList(),
    );
  }

  Future<ApiResponse<Patient>> getPatient(String id) async {
    final response = await _client.get('/patients/$id');
    
    return ApiResponse.fromJson(
      response.data,
      (json) => Patient.fromJson(json),
    );
  }

  Future<ApiResponse<Patient>> createPatient(Map<String, dynamic> data) async {
    final response = await _client.post('/patients', data: data);
    
    return ApiResponse.fromJson(
      response.data,
      (json) => Patient.fromJson(json),
    );
  }

  Future<ApiResponse<Patient>> updatePatient(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await _client.put('/patients/$id', data: data);
    
    return ApiResponse.fromJson(
      response.data,
      (json) => Patient.fromJson(json),
    );
  }

  Future<ApiResponse<void>> deletePatient(String id) async {
    final response = await _client.delete('/patients/$id');
    
    return ApiResponse.fromJson(
      response.data,
      (json) => null,
    );
  }

  // ========== PRESCRIPTIONS ==========
  
  Future<ApiResponse<List<Prescription>>> getPrescriptions({
    String? patientId,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _client.get(
      '/prescriptions',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (patientId != null) 'patient_id': patientId,
      },
    );
    
    return ApiResponse.fromJson(
      response.data,
      (json) => (json as List).map((e) => Prescription.fromJson(e)).toList(),
    );
  }

  Future<ApiResponse<Prescription>> createPrescription(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post('/prescriptions', data: data);
    
    return ApiResponse.fromJson(
      response.data,
      (json) => Prescription.fromJson(json),
    );
  }

  // ========== UPLOAD ==========
  
  Future<ApiResponse<String>> uploadPrescriptionPDF(
    String filePath,
    String prescriptionId,
  ) async {
    final response = await _client.uploadFile(
      '/prescriptions/$prescriptionId/upload',
      filePath,
      fieldName: 'pdf',
    );
    
    return ApiResponse.fromJson(
      response.data,
      (json) => json['pdf_url'] as String,
    );
  }

  // ========== STATISTIQUES ==========
  
  Future<ApiResponse<Map<String, dynamic>>> getStats() async {
    final response = await _client.get('/stats');
    
    return ApiResponse.fromJson(
      response.data,
      (json) => Map<String, dynamic>.from(json),
    );
  }

  // ========== UTILITAIRES ==========
  
  Future<String> _getDeviceId() async {
    // Implémentation pour obtenir un ID unique du device
    return 'device_id_placeholder';
  }

  // Vérifier la santé de l'API
  Future<bool> checkApiHealth() async {
    try {
      final response = await _client.get('/health');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}