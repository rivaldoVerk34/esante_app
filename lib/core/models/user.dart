
import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  patient,
  doctor,
  nurse,
  pharmacist,
  admin,
}

class AppUser {
  final String uid;
  final String email;
  final String? fullName;
  final UserRole role;
  final String? phoneNumber;
  final String? profileImage;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final bool isActive;

  AppUser({
    required this.uid,
    required this.email,
    this.fullName,
    required this.role,
    this.phoneNumber,
    this.profileImage,
    this.metadata,
    required this.createdAt,
    this.isActive = true,
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'],
      role: _parseRole(data['role'] ?? 'patient'),
      phoneNumber: data['phoneNumber'],
      profileImage: data['profileImage'],
      metadata: data['metadata'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
    );
  }

  static UserRole _parseRole(String role) {
    switch (role.toLowerCase()) {
      case 'doctor': return UserRole.doctor;
      case 'nurse': return UserRole.nurse;
      case 'pharmacist': return UserRole.pharmacist;
      case 'admin': return UserRole.admin;
      default: return UserRole.patient;
    }
  }

  bool get isMedicalProfessional => 
      role == UserRole.doctor || 
      role == UserRole.nurse ||
      role == UserRole.pharmacist;
}