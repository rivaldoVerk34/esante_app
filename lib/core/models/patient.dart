import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'patient.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class Patient {
  @HiveField(0)
  @JsonKey(name: '_id')
  final String id;
  
  @HiveField(1)
  final String nom;
  
  @HiveField(2)
  final String prenom;
  
  @HiveField(3)
  @JsonKey(name: 'date_naissance')
  final DateTime dateNaissance;
  
  @HiveField(4)
  final String genre;
  
  @HiveField(5)
  final String telephone;
  
  @HiveField(6)
  final String? adresse;
  
  @HiveField(7)
  @JsonKey(name: 'groupe_sanguin')
  final String? groupeSanguin;
  
  @HiveField(8)
  final List<String>? allergies;
  
  @HiveField(9)
  final List<String>? antecedents;
  
  @HiveField(10)
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  
  @HiveField(11)
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  
  @HiveField(12)
  @JsonKey(defaultValue: false)
  final bool synced;
  
  @HiveField(13)
  @JsonKey(name: 'user_id')
  final String? userId;

  Patient({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    required this.genre,
    required this.telephone,
    this.adresse,
    this.groupeSanguin,
    this.allergies,
    this.antecedents,
    required this.createdAt,
    this.updatedAt,
    this.synced = false,
    this.userId,
  });

  factory Patient.fromJson(Map<String, dynamic> json) => _$PatientFromJson(json);
  Map<String, dynamic> toJson() => _$PatientToJson(this);

  // Pour SQLite
  Map<String, dynamic> toSqliteMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'date_naissance': dateNaissance.toIso8601String(),
      'genre': genre,
      'telephone': telephone,
      'adresse': adresse,
      'groupe_sanguin': groupeSanguin,
      'allergies': allergies?.join(';'),
      'antecedents': antecedents?.join(';'),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  factory Patient.fromSqliteMap(Map<String, dynamic> map) {
    return Patient(
      id: map['id'],
      nom: map['nom'],
      prenom: map['prenom'],
      dateNaissance: DateTime.parse(map['date_naissance']),
      genre: map['genre'],
      telephone: map['telephone'],
      adresse: map['adresse'],
      groupeSanguin: map['groupe_sanguin'],
      allergies: map['allergies']?.split(';'),
      antecedents: map['antecedents']?.split(';'),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
      synced: map['synced'] == 1,
    );
  }

  String get fullName => '$prenom $nom';
  int get age => DateTime.now().difference(dateNaissance).inDays ~/ 365;
}