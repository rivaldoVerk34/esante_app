import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sante_afrique/core/models/patient.dart';

class PatientRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Box<Patient>? _patientBox;

  PatientRepository() : _patientBox = Hive.isBoxOpen('patients') ? Hive.box<Patient>('patients') : null;

  // Initialiser Hive
  static Future<void> initHive() async {
    await Hive.initFlutter();
    
    // Check if adapter is already registered
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PatientAdapter());
    }
    
    await Hive.openBox<Patient>('patients');
  }

  // ========== FIRESTORE OPERATIONS ==========

  // Ajouter un patient à Firestore
  Future<void> addPatientToFirestore(Patient patient, String doctorId) async {
    try {
      await _firestore.collection('patients').doc(patient.id).set({
        'nom': patient.nom,
        'prenom': patient.prenom,
        'date_naissance': patient.dateNaissance,
        'genre': patient.genre,
        'telephone': patient.telephone,
        'adresse': patient.adresse,
        'groupe_sanguin': patient.groupeSanguin,
        'allergies': patient.allergies,
        'antecedents': patient.antecedents,
        'doctor_id': doctorId, // Le médecin qui l'ajoute
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
        'user_id': patient.userId,
      });

      // Mettre à jour la liste des patients du médecin
      await _firestore.collection('doctors').doc(doctorId).update({
        'patients': FieldValue.arrayUnion([patient.id]),
      });

    } catch (e) {
      print('Error adding patient to Firestore: $e');
      rethrow;
    }
  }

  // Récupérer les patients d'un médecin depuis Firestore
  Stream<List<Patient>> getDoctorPatientsStream(String doctorId) {
    return _firestore
        .collection('patients')
        .where('doctor_id', isEqualTo: doctorId)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Patient.fromJson({
                  ...doc.data(),
                  '_id': doc.id,
                }))
            .toList());
  }

  // Mettre à jour un patient dans Firestore
  Future<void> updatePatientInFirestore(Patient patient) async {
    await _firestore.collection('patients').doc(patient.id).update({
      'nom': patient.nom,
      'prenom': patient.prenom,
      'date_naissance': patient.dateNaissance,
      'genre': patient.genre,
      'telephone': patient.telephone,
      'adresse': patient.adresse,
      'groupe_sanguin': patient.groupeSanguin,
      'allergies': patient.allergies,
      'antecedents': patient.antecedents,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  // ========== HIVE (LOCAL) OPERATIONS ==========

  // Sauvegarder un patient localement
  Future<void> savePatientLocally(Patient patient) async {
    if (_patientBox != null) {
      await _patientBox!.put(patient.id, patient);
    }
  }

  // Récupérer tous les patients locaux
  List<Patient> getAllLocalPatients() {
    return _patientBox?.values.toList() ?? [];
  }

  // Récupérer un patient local par ID
  Patient? getLocalPatient(String id) {
    return _patientBox?.get(id);
  }

  // Supprimer un patient localement
  Future<void> deleteLocalPatient(String id) async {
    await _patientBox?.delete(id);
  }

  // Synchroniser les patients avec Firestore
  Future<void> syncPatientsWithFirestore(String doctorId) async {
    final localPatients = getAllLocalPatients();
    
    for (final patient in localPatients) {
      if (!patient.synced) {
        try {
          await addPatientToFirestore(patient, doctorId);
          // Marquer comme synchronisé
          final syncedPatient = patient.copyWith(synced: true);
          await savePatientLocally(syncedPatient);
        } catch (e) {
          print('Error syncing patient ${patient.id}: $e');
        }
      }
    }
  }

  // ========== UTILITY METHODS ==========

  // Générer un ID unique
  String generatePatientId() {
    return 'pat_${DateTime.now().millisecondsSinceEpoch}_${UniqueKey().hashCode}';
  }

  // Vérifier si un patient existe
  Future<bool> patientExists(String phone, String doctorId) async {
    final snapshot = await _firestore
        .collection('patients')
        .where('telephone', isEqualTo: phone)
        .where('doctor_id', isEqualTo: doctorId)
        .get();
    
    return snapshot.docs.isNotEmpty;
  }

  // Rechercher des patients
  Future<List<Patient>> searchPatients(String query, String doctorId) async {
    final snapshot = await _firestore
        .collection('patients')
        .where('doctor_id', isEqualTo: doctorId)
        .get();
    
    return snapshot.docs
        .map((doc) => Patient.fromJson({
              ...doc.data(),
              '_id': doc.id,
            }))
        .where((patient) =>
            patient.fullName.toLowerCase().contains(query.toLowerCase()) ||
            patient.telephone.contains(query))
        .toList();
  }
}

// Extension pour ajouter copyWith à Patient
extension PatientCopyWith on Patient {
  Patient copyWith({
    String? id,
    String? nom,
    String? prenom,
    DateTime? dateNaissance,
    String? genre,
    String? telephone,
    String? adresse,
    String? groupeSanguin,
    List<String>? allergies,
    List<String>? antecedents,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? synced,
    String? userId,
  }) {
    return Patient(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      genre: genre ?? this.genre,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      groupeSanguin: groupeSanguin ?? this.groupeSanguin,
      allergies: allergies ?? this.allergies,
      antecedents: antecedents ?? this.antecedents,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      synced: synced ?? this.synced,
      userId: userId ?? this.userId,
    );
  }
}