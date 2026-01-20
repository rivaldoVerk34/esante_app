// lib/features/dashboard/presentation/pages/dashboard_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider pour les logs du dashboard
final dashboardProvider = StateNotifierProvider<DashboardNotifier, int>((ref) {
  return DashboardNotifier();
});

class DashboardNotifier extends StateNotifier<int> {
  DashboardNotifier() : super(0);

  void logAction(String action) {
    // Logique pour enregistrer les actions
    print('Dashboard action: $action');
    state++; // Incrémente le compteur
  }
}

// Provider pour le rôle utilisateur
final userRoleProvider = Provider<String>((ref) {
  // Simulons que l'utilisateur est un docteur pour le moment
  return 'doctor';
});

// Provider pour les stats du dashboard (version temporaire)
final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  return DashboardStats(
    patientCount: 125,
    appointmentCount: 8,
    analysisCount: 24,
    emergencyCount: 2,
  );
});

// Provider pour les alertes (version temporaire)
final alertsProvider = FutureProvider<List<Alert>>((ref) async {
  return [
    Alert(
      id: '1',
      title: 'Patient Critique',
      message: 'Patient nécessitant une attention immédiate',
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      priority: AlertPriority.high,
    ),
  ];
});

// Provider pour les rendez-vous (version temporaire)
final todaysAppointmentsProvider = FutureProvider<List<Appointment>>((ref) async {
  return [
    Appointment(
      id: '1',
      patientName: 'Marie Curie',
      scheduledTime: DateTime.now().add(const Duration(hours: 1)),
      status: AppointmentStatus.upcoming,
    ),
  ];
});

// Provider pour les patients (version temporaire)
final activePatientsProvider = FutureProvider<List<Patient>>((ref) async {
  return [
    Patient(
      id: '1',
      name: 'Jean Martin',
      age: 45,
      status: PatientStatus.critical,
    ),
  ];
});

// Provider pour les notifications (version temporaire)
final notificationsProvider = FutureProvider<List<NotificationItem>>((ref) async {
  return [
    NotificationItem(
      id: '1',
      title: 'Nouveau Message',
      message: 'Message d\'un patient',
      time: DateTime.now(),
    ),
  ];
});

// Modèles de données
enum AlertPriority { low, medium, high, critical }
enum AppointmentStatus { inProgress, upcoming, confirmed, cancelled, completed }
enum PatientStatus { critical, stable, improving, observation, recovered }

class DashboardStats {
  final int patientCount;
  final int appointmentCount;
  final int analysisCount;
  final int emergencyCount;

  const DashboardStats({
    required this.patientCount,
    required this.appointmentCount,
    required this.analysisCount,
    required this.emergencyCount,
  });
}

class Alert {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final AlertPriority priority;
  
  const Alert({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.priority,
  });
}

class Appointment {
  final String id;
  final String patientName;
  final DateTime scheduledTime;
  final AppointmentStatus status;
  
  const Appointment({
    required this.id,
    required this.patientName,
    required this.scheduledTime,
    required this.status,
  });
}

class Patient {
  final String id;
  final String name;
  final int age;
  final PatientStatus status;
  
  const Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.status,
  });
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime time;
  
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
  });
}

class QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final String? badge;
  final String route;

  QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    this.badge,
    required this.route,
  });
}

class BottomNavigationItem {
  final IconData icon;
  final String label;
  final String route;

  BottomNavigationItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}