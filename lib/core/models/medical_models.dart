// lib/core/models/medical_models.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// =============================================
// 1. MODÈLES DE BASE
// =============================================

@immutable
class DashboardStats {
  final int patientCount;
  final int appointmentCount;
  final int analysisCount;
  final int emergencyCount;
  final int revenue;
  final double satisfactionRate;

  const DashboardStats({
    required this.patientCount,
    required this.appointmentCount,
    required this.analysisCount,
    required this.emergencyCount,
    required this.revenue,
    required this.satisfactionRate,
  });

  factory DashboardStats.empty() => const DashboardStats(
        patientCount: 0,
        appointmentCount: 0,
        analysisCount: 0,
        emergencyCount: 0,
        revenue: 0,
        satisfactionRate: 0.0,
      );

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
        patientCount: json['patientCount'] as int? ?? 0,
        appointmentCount: json['appointmentCount'] as int? ?? 0,
        analysisCount: json['analysisCount'] as int? ?? 0,
        emergencyCount: json['emergencyCount'] as int? ?? 0,
        revenue: json['revenue'] as int? ?? 0,
        satisfactionRate: (json['satisfactionRate'] as num?)?.toDouble() ?? 0.0,
      );

  DashboardStats copyWith({
    int? patientCount,
    int? appointmentCount,
    int? analysisCount,
    int? emergencyCount,
    int? revenue,
    double? satisfactionRate,
  }) =>
      DashboardStats(
        patientCount: patientCount ?? this.patientCount,
        appointmentCount: appointmentCount ?? this.appointmentCount,
        analysisCount: analysisCount ?? this.analysisCount,
        emergencyCount: emergencyCount ?? this.emergencyCount,
        revenue: revenue ?? this.revenue,
        satisfactionRate: satisfactionRate ?? this.satisfactionRate,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DashboardStats &&
          runtimeType == other.runtimeType &&
          patientCount == other.patientCount &&
          appointmentCount == other.appointmentCount &&
          analysisCount == other.analysisCount &&
          emergencyCount == other.emergencyCount &&
          revenue == other.revenue &&
          satisfactionRate == other.satisfactionRate;

  @override
  int get hashCode =>
      patientCount.hashCode ^
      appointmentCount.hashCode ^
      analysisCount.hashCode ^
      emergencyCount.hashCode ^
      revenue.hashCode ^
      satisfactionRate.hashCode;
}

// =============================================
// 2. MODÈLES MÉDICAUX AVEC DESIGN ULTRA-MODERNE
// =============================================

@immutable
class Patient {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? bloodGroup;
  final double? height;
  final double? weight;
  final List<String>? allergies;
  final List<String>? chronicDiseases;
  final String? photoUrl;
  final String? assignedDoctorId;
  final DateTime? lastVisit;
  final String status; // 'active', 'inactive', 'emergency'
  final DateTime createdAt;
  final DateTime updatedAt;

  const Patient({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
    this.height,
    this.weight,
    this.allergies,
    this.chronicDiseases,
    this.photoUrl,
    this.assignedDoctorId,
    this.lastVisit,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Patient.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Patient(
      id: doc.id,
      name: data['name'] ?? 'Patient inconnu',
      email: data['email'] ?? '',
      phone: data['phone'],
      address: data['address'],
      dateOfBirth: data['dateOfBirth'] != null
          ? (data['dateOfBirth'] as Timestamp).toDate()
          : null,
      gender: data['gender'],
      bloodGroup: data['bloodGroup'],
      height: (data['height'] as num?)?.toDouble(),
      weight: (data['weight'] as num?)?.toDouble(),
      allergies: List<String>.from(data['allergies'] ?? []),
      chronicDiseases: List<String>.from(data['chronicDiseases'] ?? []),
      photoUrl: data['photoUrl'] ?? data['photoURL'],
      assignedDoctorId: data['assignedDoctorId'],
      lastVisit: data['lastVisit'] != null
          ? (data['lastVisit'] as Timestamp).toDate()
          : null,
      status: data['status'] ?? 'active',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  int get age {
    if (dateOfBirth == null) return 0;
    final now = DateTime.now();
    return now.year -
        dateOfBirth!.year -
        (now.month > dateOfBirth!.month ||
                (now.month == dateOfBirth!.month && now.day >= dateOfBirth!.day)
            ? 0
            : 1);
  }

  double? get bmi {
    if (height == null || weight == null || height! <= 0) return null;
    return weight! / ((height! / 100) * (height! / 100));
  }

  String get bmiCategory {
    final bmiValue = bmi;
    if (bmiValue == null) return 'Non calculé';
    if (bmiValue < 18.5) return 'Insuffisance pondérale';
    if (bmiValue < 25) return 'Normal';
    if (bmiValue < 30) return 'Surpoids';
    return 'Obésité';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'dateOfBirth': dateOfBirth?.millisecondsSinceEpoch,
        'gender': gender,
        'bloodGroup': bloodGroup,
        'height': height,
        'weight': weight,
        'allergies': allergies,
        'chronicDiseases': chronicDiseases,
        'photoUrl': photoUrl,
        'assignedDoctorId': assignedDoctorId,
        'lastVisit': lastVisit?.millisecondsSinceEpoch,
        'status': status,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'emergency':
        return const Color(0xFFFF4757);
      case 'active':
        return const Color(0xFF10B981);
      case 'inactive':
        return const Color(0xFF6B7280);
      default:
        return const Color(0xFF6B7280);
    }
  }

  IconData get statusIcon {
    switch (status.toLowerCase()) {
      case 'emergency':
        return Icons.emergency_outlined;
      case 'active':
        return Icons.check_circle_outline;
      case 'inactive':
        return Icons.pause_circle_outline;
      default:
        return Icons.help_outline;
    }
  }
}

// =============================================
// 3. RENDEZ-VOUS MÉDICAUX
// =============================================

@immutable
class Appointment {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final DateTime date;
  final String timeSlot;
  final String reason;
  final String notes;
  final String status; // 'scheduled', 'confirmed', 'cancelled', 'completed', 'no_show'
  final String appointmentType; // 'consultation', 'follow_up', 'emergency', 'surgery'
  final int duration; // en minutes
  final double cost;
  final String? roomNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Appointment({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.date,
    required this.timeSlot,
    required this.reason,
    this.notes = '',
    required this.status,
    required this.appointmentType,
    required this.duration,
    required this.cost,
    this.roomNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Appointment(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      patientName: data['patientName'] ?? 'Patient',
      doctorId: data['doctorId'] ?? '',
      doctorName: data['doctorName'] ?? 'Docteur',
      date: (data['date'] as Timestamp).toDate(),
      timeSlot: data['timeSlot'] ?? '09:00 - 09:30',
      reason: data['reason'] ?? 'Consultation générale',
      notes: data['notes'] ?? '',
      status: data['status'] ?? 'scheduled',
      appointmentType: data['appointmentType'] ?? 'consultation',
      duration: (data['duration'] as num?)?.toInt() ?? 30,
      cost: (data['cost'] as num?)?.toDouble() ?? 0.0,
      roomNumber: data['roomNumber'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  String get formattedDate {
    return DateFormat('EEEE d MMMM y', 'fr_FR').format(date);
  }

  String get formattedTime {
    return '$timeSlot (${duration}min)';
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF10B981);
      case 'confirmed':
        return const Color(0xFF3B82F6);
      case 'scheduled':
        return const Color(0xFFF59E0B);
      case 'cancelled':
        return const Color(0xFFEF4444);
      case 'no_show':
        return const Color(0xFF6B7280);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Color get typeColor {
    switch (appointmentType.toLowerCase()) {
      case 'emergency':
        return const Color(0xFFFF4757);
      case 'surgery':
        return const Color(0xFF8B5CF6);
      case 'consultation':
        return const Color(0xFF3B82F6);
      case 'follow_up':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF6B7280);
    }
  }

  IconData get statusIcon {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'confirmed':
        return Icons.calendar_today;
      case 'scheduled':
        return Icons.access_time;
      case 'cancelled':
        return Icons.cancel;
      case 'no_show':
        return Icons.person_off;
      default:
        return Icons.calendar_month;
    }
  }

  bool get isUpcoming => date.isAfter(DateTime.now());
  bool get isToday => date.day == DateTime.now().day && date.month == DateTime.now().month && date.year == DateTime.now().year;
  bool get isPast => date.isBefore(DateTime.now());
}

// =============================================
// 4. ALERTES MÉDICALES
// =============================================

@immutable
class MedicalAlert {
  final String id;
  final String title;
  final String message;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String type; // 'critical', 'warning', 'info', 'lab_result', 'prescription'
  final String priority; // 'high', 'medium', 'low'
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic>? metadata;

  const MedicalAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.type,
    required this.priority,
    required this.createdAt,
    required this.isRead,
    this.metadata,
  });

  factory MedicalAlert.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicalAlert(
      id: doc.id,
      title: data['title'] ?? 'Nouvelle alerte',
      message: data['message'] ?? '',
      patientId: data['patientId'] ?? '',
      patientName: data['patientName'] ?? 'Patient',
      doctorId: data['doctorId'] ?? '',
      type: data['type'] ?? 'info',
      priority: data['priority'] ?? 'medium',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isRead: data['isRead'] ?? false,
      metadata: data['metadata'],
    );
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inMinutes < 1) return 'À l\'instant';
    if (difference.inMinutes < 60) return 'Il y a ${difference.inMinutes} min';
    if (difference.inHours < 24) return 'Il y a ${difference.inHours} h';
    if (difference.inDays < 7) return 'Il y a ${difference.inDays} j';
    return DateFormat('dd/MM/yyyy').format(createdAt);
  }

  Color get priorityColor {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFFF4757);
      case 'medium':
        return const Color(0xFFFFA502);
      case 'low':
        return const Color(0xFF2ED573);
      default:
        return const Color(0xFF3B82F6);
    }
  }

  Color get typeColor {
    switch (type.toLowerCase()) {
      case 'critical':
        return const Color(0xFFFF4757);
      case 'warning':
        return const Color(0xFFFFA502);
      case 'lab_result':
        return const Color(0xFF8B5CF6);
      case 'prescription':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF3B82F6);
    }
  }

  IconData get typeIcon {
    switch (type.toLowerCase()) {
      case 'critical':
        return Icons.warning_amber_rounded;
      case 'warning':
        return Icons.warning_outlined;
      case 'lab_result':
        return Icons.science_outlined;
      case 'prescription':
        return Icons.medication_outlined;
      default:
        return Icons.info_outline;
    }
  }
}

// =============================================
// 5. MÉDICAMENTS & ORDONNANCES
// =============================================

// lib/core/models/medical_models.dart - SECTION MÉDICAMENTS CORRIGÉE

@immutable
class Medication {
  final String id;
  final String name;
  final String genericName;
  final String dosage;
  final String form; // 'tablet', 'capsule', 'syrup', 'injection', 'cream', 'ointment', 'drops', 'inhaler', 'patch'
  final String frequency; // 'daily', 'bid', 'tid', 'qid', 'weekly', 'monthly', 'as_needed'
  final int duration; // en jours
  final String instructions;
  final String? sideEffects;
  final String? contraindications;
  final String? manufacturer;
  final String? imageUrl;
  final String category; // 'antibiotic', 'analgesic', 'antihypertensive', 'antidiabetic', 'psychiatric', 'cardiovascular', 'respiratory'
  final double price;
  final bool requiresPrescription;
  final DateTime? expiryDate;
  final int stockQuantity;
  final String? barcode;
  final String? atcCode; // Code Anatomical Therapeutic Chemical

  const Medication({
    required this.id,
    required this.name,
    required this.genericName,
    required this.dosage,
    required this.form,
    required this.frequency,
    required this.duration,
    required this.instructions,
    this.sideEffects,
    this.contraindications,
    this.manufacturer,
    this.imageUrl,
    required this.category,
    required this.price,
    this.requiresPrescription = true,
    this.expiryDate,
    this.stockQuantity = 0,
    this.barcode,
    this.atcCode,
  });

  factory Medication.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Medication(
      id: doc.id,
      name: data['name'] ?? '',
      genericName: data['genericName'] ?? '',
      dosage: data['dosage'] ?? '500mg',
      form: data['form'] ?? 'tablet',
      frequency: data['frequency'] ?? 'daily',
      duration: (data['duration'] as num?)?.toInt() ?? 7,
      instructions: data['instructions'] ?? 'Prendre après les repas',
      sideEffects: data['sideEffects'],
      contraindications: data['contraindications'],
      manufacturer: data['manufacturer'],
      imageUrl: data['imageUrl'],
      category: data['category'] ?? 'general',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      requiresPrescription: data['requiresPrescription'] ?? true,
      expiryDate: data['expiryDate'] != null
          ? (data['expiryDate'] as Timestamp).toDate()
          : null,
      stockQuantity: (data['stockQuantity'] as num?)?.toInt() ?? 0,
      barcode: data['barcode'],
      atcCode: data['atcCode'],
    );
  }

  String get dosageFormatted {
    final dosageText = dosage;
    switch (form.toLowerCase()) {
      case 'tablet':
        return '$dosageText comprimé${dosageText.contains('1') && !dosageText.contains('10') ? '' : 's'}';
      case 'capsule':
        return '$dosageText capsule${dosageText.contains('1') && !dosageText.contains('10') ? '' : 's'}';
      case 'syrup':
        return '$dosageText de sirop';
      case 'injection':
        return '$dosageText injection';
      case 'cream':
      case 'ointment':
        return '$dosageText de pommade';
      case 'drops':
        return '$dosageText goutte${dosageText.contains('1') && !dosageText.contains('10') ? '' : 's'}';
      case 'inhaler':
        return '$dosageText inhalation';
      case 'patch':
        return '$dosageText patch';
      default:
        return dosageText;
    }
  }

  String get frequencyFormatted {
    switch (frequency.toLowerCase()) {
      case 'daily':
        return '1 fois par jour';
      case 'bid':
        return '2 fois par jour (matin et soir)';
      case 'tid':
        return '3 fois par jour';
      case 'qid':
        return '4 fois par jour';
      case 'weekly':
        return '1 fois par semaine';
      case 'monthly':
        return '1 fois par mois';
      case 'as_needed':
        return 'Au besoin';
      case 'every_other_day':
        return 'Un jour sur deux';
      case 'hourly':
        return 'Toutes les heures';
      default:
        return frequency;
    }
  }

  // ✅ ICÔNES CORRECTES QUI EXISTENT DANS FLUTTER
  IconData get formIcon {
    switch (form.toLowerCase()) {
      case 'tablet':
        return Icons.medication_outlined; // ✅ Existe
      case 'capsule':
        return Icons.medical_information_outlined; // ✅ Existe
      case 'syrup':
        return Icons.liquor_outlined; // ✅ Existe
      case 'injection':
        return Icons.vaccines_outlined; // ✅ Existe (meilleur choix)
      case 'cream':
        return Icons.spa_outlined; // ✅ Existe (pour crème/pommade)
      case 'ointment':
        return Icons.medical_information_outlined; // ✅ Existe
      case 'drops':
        return Icons.water_drop_outlined; // ✅ Existe
      case 'inhaler':
        return Icons.air_outlined; // ✅ Existe
      case 'patch':
        return Icons.healing_outlined; // ✅ Existe
      default:
        return Icons.medication_outlined; // ✅ Existe
    }
  }

  Color get categoryColor {
    switch (category.toLowerCase()) {
      case 'antibiotic':
        return const Color(0xFF3B82F6); // Blue
      case 'analgesic':
        return const Color(0xFF10B981); // Green
      case 'antihypertensive':
        return const Color(0xFF8B5CF6); // Purple
      case 'antidiabetic':
        return const Color(0xFFF59E0B); // Amber
      case 'psychiatric':
        return const Color(0xFFEC4899); // Pink
      case 'cardiovascular':
        return const Color(0xFFEF4444); // Red
      case 'respiratory':
        return const Color(0xFF06B6D4); // Cyan
      case 'gastrointestinal':
        return const Color(0xFFF97316); // Orange
      case 'hormonal':
        return const Color(0xFF8B5CF6); // Purple
      case 'vaccine':
        return const Color(0xFF10B981); // Green
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }

  Color get formColor {
    switch (form.toLowerCase()) {
      case 'tablet':
        return const Color(0xFF3B82F6); // Blue
      case 'capsule':
        return const Color(0xFF8B5CF6); // Purple
      case 'syrup':
        return const Color(0xFFF59E0B); // Amber
      case 'injection':
        return const Color(0xFFEF4444); // Red
      case 'cream':
      case 'ointment':
        return const Color(0xFF10B981); // Green
      case 'drops':
        return const Color(0xFF06B6D4); // Cyan
      case 'inhaler':
        return const Color(0xFFEC4899); // Pink
      case 'patch':
        return const Color(0xFFF97316); // Orange
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }

  bool get isExpired {
    if (expiryDate == null) return false;
    return expiryDate!.isBefore(DateTime.now());
  }

  bool get isLowStock {
    return stockQuantity <= 10 && stockQuantity > 0;
  }

  bool get isOutOfStock {
    return stockQuantity <= 0;
  }

  String get stockStatus {
    if (isOutOfStock) return 'Rupture de stock';
    if (isLowStock) return 'Stock faible';
    return 'En stock';
  }

  Color get stockStatusColor {
    if (isOutOfStock) return const Color(0xFFEF4444);
    if (isLowStock) return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }

  IconData get stockStatusIcon {
  if (isOutOfStock) return Icons.error_outline; // ✅ Existe
  if (isLowStock) return Icons.warning_amber_outlined; // ✅ CORRECTION: warning_amber_outlined au lieu de warning_outline
  return Icons.check_circle_outline; // ✅ Existe
}

  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    final now = DateTime.now();
    final thirtyDaysFromNow = now.add(const Duration(days: 30));
    return expiryDate!.isAfter(now) && expiryDate!.isBefore(thirtyDaysFromNow);
  }

  String get formattedPrice {
    if (price == 0) return 'Gratuit';
    return '${price.toStringAsFixed(0)} FCFA';
  }

  String get safetyInfo {
    final warnings = <String>[];
    if (requiresPrescription) {
      warnings.add('Prescription médicale requise');
    }
    if (sideEffects?.isNotEmpty == true) {
      warnings.add('Effets secondaires possibles');
    }
    if (contraindications?.isNotEmpty == true) {
      warnings.add('Contre-indications existantes');
    }
    return warnings.join(' • ');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'genericName': genericName,
        'dosage': dosage,
        'form': form,
        'frequency': frequency,
        'duration': duration,
        'instructions': instructions,
        'sideEffects': sideEffects,
        'contraindications': contraindications,
        'manufacturer': manufacturer,
        'imageUrl': imageUrl,
        'category': category,
        'price': price,
        'requiresPrescription': requiresPrescription,
        'expiryDate': expiryDate?.millisecondsSinceEpoch,
        'stockQuantity': stockQuantity,
        'barcode': barcode,
        'atcCode': atcCode,
      };

  Medication copyWith({
    String? id,
    String? name,
    String? genericName,
    String? dosage,
    String? form,
    String? frequency,
    int? duration,
    String? instructions,
    String? sideEffects,
    String? contraindications,
    String? manufacturer,
    String? imageUrl,
    String? category,
    double? price,
    bool? requiresPrescription,
    DateTime? expiryDate,
    int? stockQuantity,
    String? barcode,
    String? atcCode,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      genericName: genericName ?? this.genericName,
      dosage: dosage ?? this.dosage,
      form: form ?? this.form,
      frequency: frequency ?? this.frequency,
      duration: duration ?? this.duration,
      instructions: instructions ?? this.instructions,
      sideEffects: sideEffects ?? this.sideEffects,
      contraindications: contraindications ?? this.contraindications,
      manufacturer: manufacturer ?? this.manufacturer,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      price: price ?? this.price,
      requiresPrescription: requiresPrescription ?? this.requiresPrescription,
      expiryDate: expiryDate ?? this.expiryDate,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      barcode: barcode ?? this.barcode,
      atcCode: atcCode ?? this.atcCode,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Medication &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          genericName == other.genericName;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ genericName.hashCode;
}

// ✅ CLASSE MedicationItem CORRIGÉE
@immutable
class MedicationItem {
  final String medicationId;
  final String medicationName;
  final String dosage;
  final String frequency;
  final int quantity;
  final double medicationCost;
  final String instructions;
  final DateTime startDate;
  final DateTime endDate;
  final bool taken;
  final List<DateTime>? takenDates;

  const MedicationItem({
    required this.medicationId,
    required this.medicationName,
    required this.dosage,
    required this.frequency,
    required this.quantity,
    required this.medicationCost,
    required this.instructions,
    required this.startDate,
    required this.endDate,
    this.taken = false,
    this.takenDates,
  });

  String get totalCostFormatted {
    final total = medicationCost * quantity;
    return '${total.toStringAsFixed(0)} FCFA';
  }

  String get treatmentDuration {
    final difference = endDate.difference(startDate).inDays;
    return '$difference jour${difference > 1 ? 's' : ''}';
  }

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  bool get isCompleted {
    return DateTime.now().isAfter(endDate);
  }

  bool get isUpcoming {
    return DateTime.now().isBefore(startDate);
  }

  Color get statusColor {
    if (isCompleted) return const Color(0xFF10B981);
    if (isActive) return const Color(0xFF3B82F6);
    return const Color(0xFF6B7280);
  }

  IconData get statusIcon {
    if (isCompleted) return Icons.check_circle;
    if (isActive) return Icons.timelapse;
    return Icons.schedule;
  }
}

@immutable
class Prescription {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final DateTime date;
  final List<MedicationItem> medications;
  final String diagnosis;
  final String instructions;
  final String status; // 'active', 'completed', 'cancelled'
  final DateTime validUntil;
  final String? qrCodeUrl;
  final DateTime createdAt;

  const Prescription({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.date,
    required this.medications,
    required this.diagnosis,
    required this.instructions,
    required this.status,
    required this.validUntil,
    this.qrCodeUrl,
    required this.createdAt,
  });

  double get totalCost => medications.fold(
      0.0, (sum, item) => sum + (item.medicationCost * item.quantity));
}


// =============================================
// 6. ANALYSES & RÉSULTATS
// =============================================

@immutable
class LabAnalysis {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String type; // 'blood', 'urine', 'imaging', 'biopsy'
  final DateTime date;
  final String testName;
  final Map<String, dynamic> results;
  final String? labTechnician;
  final String status; // 'pending', 'completed', 'reviewed'
  final String? notes;
  final String? fileUrl;
  final DateTime createdAt;

  const LabAnalysis({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.type,
    required this.date,
    required this.testName,
    required this.results,
    this.labTechnician,
    required this.status,
    this.notes,
    this.fileUrl,
    required this.createdAt,
  });

  Color get typeColor {
    switch (type.toLowerCase()) {
      case 'blood':
        return const Color(0xFFEF4444);
      case 'urine':
        return const Color(0xFF3B82F6);
      case 'imaging':
        return const Color(0xFF8B5CF6);
      case 'biopsy':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF6B7280);
    }
  }

  IconData get typeIcon {
    switch (type.toLowerCase()) {
      case 'blood':
        return Icons.bloodtype_outlined;
      case 'urine':
        return Icons.water_drop_outlined;
      case 'imaging':
        return Icons.photo_camera_back_outlined;
      case 'biopsy':
        return Icons.biotech_outlined;
      default:
        return Icons.science_outlined;
    }
  }
}

// =============================================
// 7. NOTIFICATIONS & MESSAGES
// =============================================

@immutable
class NotificationItem {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String type; // 'appointment', 'alert', 'message', 'lab_result', 'prescription'
  final DateTime createdAt;
  final bool read;
  final String? actionUrl;
  final Map<String, dynamic>? metadata;

  const NotificationItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    required this.read,
    this.actionUrl,
    this.metadata,
  });

  factory NotificationItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationItem(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? 'Notification',
      message: data['message'] ?? '',
      type: data['type'] ?? 'info',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      read: data['read'] ?? false,
      actionUrl: data['actionUrl'],
      metadata: data['metadata'],
    );
  }

  Color get typeColor {
    switch (type.toLowerCase()) {
      case 'appointment':
        return const Color(0xFF3B82F6);
      case 'alert':
        return const Color(0xFFFF4757);
      case 'message':
        return const Color(0xFF10B981);
      case 'lab_result':
        return const Color(0xFF8B5CF6);
      case 'prescription':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF6B7280);
    }
  }

  IconData get typeIcon {
    switch (type.toLowerCase()) {
      case 'appointment':
        return Icons.calendar_today;
      case 'alert':
        return Icons.warning_amber;
      case 'message':
        return Icons.message;
      case 'lab_result':
        return Icons.science;
      case 'prescription':
        return Icons.medication;
      default:
        return Icons.notifications;
    }
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inMinutes < 1) return 'Maintenant';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m';
    if (difference.inHours < 24) return '${difference.inHours}h';
    if (difference.inDays < 7) return '${difference.inDays}j';
    return DateFormat('dd/MM').format(createdAt);
  }
}

// =============================================
// 8. DOCTEURS & SPÉCIALISTES
// =============================================

@immutable
class Doctor {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String specialty;
  final String? hospital;
  final int yearsOfExperience;
  final double rating;
  final int totalReviews;
  final String? bio;
  final String? photoUrl;
  final List<String>? languages;
  final List<String>? certifications;
  final Map<String, List<String>>? availability; // {"monday": ["09:00-12:00", "14:00-17:00"]}
  final double consultationFee;
  final bool isAvailable;
  final DateTime createdAt;

  const Doctor({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.specialty,
    this.hospital,
    required this.yearsOfExperience,
    required this.rating,
    required this.totalReviews,
    this.bio,
    this.photoUrl,
    this.languages,
    this.certifications,
    this.availability,
    required this.consultationFee,
    required this.isAvailable,
    required this.createdAt,
  });

  Color get specialtyColor {
    switch (specialty.toLowerCase()) {
      case 'cardiologue':
        return const Color(0xFFEF4444);
      case 'pédiatre':
        return const Color(0xFF3B82F6);
      case 'dermatologue':
        return const Color(0xFF8B5CF6);
      case 'gynécologue':
        return const Color(0xFFEC4899);
      case 'neurologue':
        return const Color(0xFF10B981);
      case 'orthopédiste':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String get formattedFee => '${consultationFee.toStringAsFixed(0)} FCFA';
  String get experience => '$yearsOfExperience an${yearsOfExperience > 1 ? 's' : ''} d\'expérience';
}

// =============================================
// 9. HÔPITAUX & CENTRES DE SANTÉ
// =============================================



@immutable
class Hospital {
  final String id;
  final String name;
  final String address;
  final String city;
  final String country;
  final String? phone;
  final String? email;
  final String type; // 'public', 'private', 'clinic'
  final List<String>? specialties;
  final double rating;
  final int totalBeds;
  final int availableBeds;
  final List<String>? facilities;
  final String? photoUrl;
  final GeoPoint? location;
  final bool isEmergencyAvailable;
  final bool hasAmbulance;
  final DateTime createdAt;

  const Hospital({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.country,
    this.phone,
    this.email,
    required this.type,
    this.specialties,
    required this.rating,
    required this.totalBeds,
    required this.availableBeds,
    this.facilities,
    this.photoUrl,
    this.location,
    required this.isEmergencyAvailable,
    required this.hasAmbulance,
    required this.createdAt,
  });

  Color get typeColor {
    switch (type.toLowerCase()) {
      case 'public':
        return const Color(0xFF3B82F6);
      case 'private':
        return const Color(0xFF10B981);
      case 'clinic':
        return const Color(0xFF8B5CF6);
      default:
        return const Color(0xFF6B7280);
    }
  }

  double get bedAvailability => totalBeds > 0 ? (availableBeds / totalBeds) * 100 : 0;
  Color get availabilityColor => bedAvailability > 30 ? const Color(0xFF10B981) : 
                                bedAvailability > 10 ? const Color(0xFFF59E0B) : 
                                const Color(0xFFEF4444);
}


// =============================================
// 10. ENUMS & UTILITAIRES
// =============================================

enum UserRole {
  patient,
  doctor,
  admin,
  nurse,
  pharmacist,
  laboratoryTechnician,
}

enum AppointmentStatus {
  scheduled,
  confirmed,
  cancelled,
  completed,
  noShow,
}

enum AlertPriority {
  high,
  medium,
  low,
}

enum MedicationForm {
  tablet,
  capsule,
  syrup,
  injection,
  cream,
  ointment,
  drops,
  inhaler,
}

enum AnalysisType {
  blood,
  urine,
  imaging,
  biopsy,
  culture,
}

// Helper pour les couleurs
class MedicalColors {
  static const Color primary = Color(0xFF00D9FF);
  static const Color primaryDark = Color(0xFF0099FF);
  static const Color secondary = Color(0xFF8B5CF6);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color dark = Color(0xFF0B0E11);
  static const Color light = Color(0xFFF9FAFB);
  
  // Gradients pré-définis
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [success, Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient dangerGradient = LinearGradient(
    colors: [danger, Color(0xFFFF6B6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// Helper pour les ombres
class MedicalShadows {
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.05),
      blurRadius: 10,
      offset: Offset(0, 2),
    ),
  ];
  
  static const List<BoxShadow> medium = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];
  
  static const List<BoxShadow> strong = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.2),
      blurRadius: 30,
      offset: Offset(0, 8),
    ),
  ];
  
  static const List<BoxShadow> glow = [
    BoxShadow(
      color: Color.fromRGBO(0, 217, 255, 0.3),
      blurRadius: 20,
      spreadRadius: 2,
      offset: Offset(0, 0),
    ),
  ];
}

// Formatters
class MedicalFormatters {
  static String formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0)} FCFA';
  }
  
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
  }
  
  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR').format(date);
  }
  
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm', 'fr_FR').format(date);
  }
  
  static String formatPhone(String? phone) {
    if (phone == null) return 'Non renseigné';
    return phone.replaceAllMapped(
      RegExp(r'(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})'),
      (match) => '+${match[1]} ${match[2]} ${match[3]} ${match[4]} ${match[5]}'
    );
  }
}

// Validators
class MedicalValidators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'L\'email est requis';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Email invalide';
    }
    return null;
  }
  
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value.replaceAll(' ', ''))) {
      return 'Numéro de téléphone invalide';
    }
    return null;
  }
  
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis';
    }
    return null;
  }
}