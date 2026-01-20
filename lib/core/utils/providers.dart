
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sante_afrique/core/models/user.dart';

import 'package:sante_afrique/core/models/medical_models.dart' 
    hide UserRole; 


@immutable
class DashboardAction {
  final String action;
  final String? details;
  final DateTime timestamp;

  const DashboardAction({
    required this.action,
    this.details,
    required this.timestamp,
  });
}

@immutable
class UrineAnalysis {
  final String id;
  final String patientId;
  final DateTime date;
  final Map<String, dynamic> results;
  final String? notes;
  final String status;
  final DateTime createdAt;

  const UrineAnalysis({
    required this.id,
    required this.patientId,
    required this.date,
    required this.results,
    this.notes,
    required this.status,
    required this.createdAt,
  });

  factory UrineAnalysis.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UrineAnalysis(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      results: data['results'] ?? {},
      notes: data['notes'],
      status: data['status'] ?? 'completed',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}

final authProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});


final currentUserProvider = StreamProvider<AppUser?>((ref) async* {
  final authUser = ref.watch(authProvider).valueOrNull;
  
  if (authUser == null) {
    yield null;
    return;
  }

  try {
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(authUser.uid)
        .get();

    if (userDoc.exists) {
      // ✅ CORRECTION : Variable 'userData' inutilisée - soit utilisez-la, soit supprimez
      // final userData = userDoc.data() as Map<String, dynamic>; // ❌ Inutilisé
      final appUser = AppUser.fromFirestore(userDoc);
      yield appUser;
    } else {
      yield null;
    }
  } catch (e) {
    // En production, utilisez un logger au lieu de print
    debugPrint('Erreur récupération utilisateur: $e');
    yield null;
  }
});


final userRoleProvider = Provider<UserRole>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  return user?.role ?? UserRole.patient;
});


final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  final userRole = ref.read(userRoleProvider);
  
  if (userId == null) return DashboardStats.empty();

  try {
    if (userRole == UserRole.doctor || userRole == UserRole.nurse) {
      // Pour les médecins : compter leurs patients
      final patientsQuery = await FirebaseFirestore.instance
          .collection('users') // ✅ CORRECTION : 'users' au lieu de 'patients'
          .where('assignedDoctorId', isEqualTo: userId)
          .where('role', isEqualTo: 'patient')
          .get();

      final appointmentsQuery = await FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: DateTime.now())
          .where('date', isLessThan: DateTime.now().add(const Duration(days: 1)))
          .get();

      final emergencyQuery = await FirebaseFirestore.instance
          .collection('alerts')
          .where('doctorId', isEqualTo: userId)
          .where('priority', isEqualTo: 'critical')
          .where('createdAt', isGreaterThanOrEqualTo: 
              DateTime.now().subtract(const Duration(days: 30)))
          .get();

      // ✅ CORRECTION : Utilisez DashboardStats() avec TOUS les champs
      return DashboardStats(
        patientCount: patientsQuery.docs.length,
        appointmentCount: appointmentsQuery.docs.length,
        analysisCount: 0, // À implémenter
        emergencyCount: emergencyQuery.docs.length,
        revenue: 0, // À implémenter
        satisfactionRate: 0.0, // À implémenter
      );
    } else {
      // Pour les patients : leurs propres données
      // ✅ CORRECTION : Variable 'prescriptionsQuery' inutilisée - soit utilisez-la
      final prescriptionsQuery = await FirebaseFirestore.instance
          .collection('prescriptions')
          .where('patientId', isEqualTo: userId)
          .get();

      final appointmentsQuery = await FirebaseFirestore.instance
          .collection('appointments')
          .where('patientId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: DateTime.now())
          .get();

      return DashboardStats(
        patientCount: 1,
        appointmentCount: appointmentsQuery.docs.length,
        analysisCount: prescriptionsQuery.docs.length, // ✅ Utilise prescriptionsQuery
        emergencyCount: 0,
        revenue: 0,
        satisfactionRate: 0.0,
      );
    }
  } catch (e) {
    debugPrint('Erreur statistiques dashboard: $e');
    return DashboardStats.empty();
  }
});


final realTimeAlertsProvider = StreamProvider<List<MedicalAlert>>((ref) {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  final userRole = ref.read(userRoleProvider);
  
  if (userId == null) return Stream.value([]);

  try {
    if (userRole == UserRole.doctor || userRole == UserRole.nurse) {
      return FirebaseFirestore.instance
          .collection('alerts')
          .where('doctorId', isEqualTo: userId)
          .where('priority', whereIn: ['high', 'critical'])
          .orderBy('createdAt', descending: true)
          .limit(10)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => MedicalAlert.fromFirestore(doc))
              .toList());
    } else {
      return FirebaseFirestore.instance
          .collection('alerts')
          .where('patientId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(5)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => MedicalAlert.fromFirestore(doc))
              .toList());
    }
  } catch (e) {
    debugPrint('Erreur flux alertes: $e');
    return Stream.value([]);
  }
});


final todaysAppointmentsProvider = StreamProvider<List<Appointment>>((ref) {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  final userRole = ref.read(userRoleProvider);
  
  if (userId == null) return Stream.value([]);

  final today = DateTime.now();
  final startOfDay = DateTime(today.year, today.month, today.day);
  final endOfDay = startOfDay.add(const Duration(days: 1));

  try {
    if (userRole == UserRole.doctor || userRole == UserRole.nurse) {
      return FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .where('date', isLessThan: endOfDay)
          .orderBy('date')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => Appointment.fromFirestore(doc))
              .toList());
    } else {
      return FirebaseFirestore.instance
          .collection('appointments')
          .where('patientId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .where('date', isLessThan: endOfDay)
          .orderBy('date')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => Appointment.fromFirestore(doc))
              .toList());
    }
  } catch (e) {
    debugPrint('Erreur flux rendez-vous: $e');
    return Stream.value([]);
  }
});

// ============================================
// 7. PROVIDER PATIENTS ACTIFS (POUR MÉDECINS)
// ============================================
final activePatientsProvider = StreamProvider<List<Patient>>((ref) {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  final userRole = ref.read(userRoleProvider);
  
  if (userId == null || userRole != UserRole.doctor) {
    return Stream.value([]);
  }

  try {
    return FirebaseFirestore.instance
        .collection('users') // ✅ CORRECTION : 'users' au lieu de 'patients'
        .where('assignedDoctorId', isEqualTo: userId)
        .where('role', isEqualTo: 'patient')
        .where('lastVisit', isGreaterThanOrEqualTo: 
            DateTime.now().subtract(const Duration(days: 30)))
        .orderBy('lastVisit', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Patient.fromFirestore(doc))
            .toList());
  } catch (e) {
    debugPrint('Erreur flux patients: $e');
    return Stream.value([]);
  }
});


final notificationsProvider = StreamProvider<List<NotificationItem>>((ref) {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  
  if (userId == null) return Stream.value([]);

  try {
    return FirebaseFirestore.instance
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationItem.fromFirestore(doc))
            .toList());
  } catch (e) {
    debugPrint('Erreur flux notifications: $e');
    return Stream.value([]);
  }
});


final urineAnalysisProvider = StreamProvider<List<UrineAnalysis>>((ref) {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  
  if (userId == null) return Stream.value([]);

  try {
    return FirebaseFirestore.instance
        .collection('lab_results')
        .where('patientId', isEqualTo: userId)
        .where('type', isEqualTo: 'urine_analysis')
        .orderBy('date', descending: true)
        .limit(5)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UrineAnalysis.fromFirestore(doc))
            .toList());
  } catch (e) {
    debugPrint('Erreur flux analyses urinaires: $e');
    return Stream.value([]);
  }
});


final localeProvider = StateProvider<Locale>((ref) {
  return const Locale('fr', 'FR');
});


final dashboardActionsProvider = StateNotifierProvider<DashboardActionsNotifier, List<DashboardAction>>((ref) {
  return DashboardActionsNotifier();
});

class DashboardActionsNotifier extends StateNotifier<List<DashboardAction>> {
  DashboardActionsNotifier() : super([]);

  void logAction(String action, {String? details}) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final actionLog = DashboardAction(
      action: action,
      details: details,
      timestamp: DateTime.now(),
    );

    // Mettre à jour localement
    state = [actionLog, ...state].take(50).toList(); // ✅ Limite à 50 actions

    // Enregistrer dans Firestore
    try {
      await FirebaseFirestore.instance
          .collection('dashboard_logs')
          .add({
            'userId': userId,
            'action': action,
            'details': details,
            'timestamp': DateTime.now(),
            'deviceInfo': {
              'platform': 'flutter',
              'version': '1.0.0',
            }
          });
    } catch (e) {
      debugPrint('Erreur enregistrement action: $e');
    }
  }
}