class Prescription {
  final String id;
  final String patientName;
  final String patientAge;
  final String diagnosis;
  final String doctorName;
  final DateTime date;
  final List<Medication> medications;
  final String? instructions;
  final String? signatureUrl;
  final String? pdfUrl;
  final bool isValid;
  final DateTime createdAt;

  Prescription({
    required this.id,
    required this.patientName,
    required this.patientAge,
    required this.diagnosis,
    required this.doctorName,
    required this.date,
    required this.medications,
    this.instructions,
    this.signatureUrl,
    this.pdfUrl,
    required this.isValid,
    required this.createdAt,
  });

  // Factory pour créer depuis JSON
  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      id: json['id'] as String,
      patientName: json['patientName'] as String,
      patientAge: json['patientAge'] as String,
      diagnosis: json['diagnosis'] as String,
      doctorName: json['doctorName'] as String,
      date: DateTime.parse(json['date'] as String),
      medications: (json['medications'] as List)
          .map((item) => Medication.fromJson(item))
          .toList(),
      instructions: json['instructions'] as String?,
      signatureUrl: json['signatureUrl'] as String?,
      pdfUrl: json['pdfUrl'] as String?,
      isValid: json['isValid'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  // Convertir en Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientName': patientName,
      'patientAge': patientAge,
      'diagnosis': diagnosis,
      'doctorName': doctorName,
      'date': date.toIso8601String(),
      'medications': medications.map((m) => m.toJson()).toList(),
      'instructions': instructions,
      'signatureUrl': signatureUrl,
      'pdfUrl': pdfUrl,
      'isValid': isValid,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class Medication {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;
  final String? notes;
  final bool isAvailable;

  Medication({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
    this.notes,
    this.isAvailable = true,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      name: json['name'] as String,
      dosage: json['dosage'] as String,
      frequency: json['frequency'] as String,
      duration: json['duration'] as String,
      notes: json['notes'] as String?,
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'notes': notes,
      'isAvailable': isAvailable,
    };
  }
}