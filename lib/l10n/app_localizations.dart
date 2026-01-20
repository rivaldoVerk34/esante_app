// lib/l10n/app_localizations.dart
import 'package:flutter/material.dart';

// CLASSE DE BASE
abstract class AppLocalizations {
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // AJOUTER CETTE LIGNE - GETTER STATIC
  static const LocalizationsDelegate<AppLocalizations> delegate = AppLocalizationsDelegate();

  // Toutes les méthodes nécessaires
  String get dashboardTitle;
  String get welcome;
  String get doctor;
  String get search;
  String get notifications;
  String get securityStatus;
  String get urgentAlerts;
  String get viewAll;
  String get statistics;
  String get patients;
  String get appointments;
  String get analyses;
  String get emergencies;
  String get quickActions;
  String get videoConsultation;
  String get ePrescription;
  String get aiAnalysis;
  String get connectedPharmacy;
  String get newLabel;
  String get todaysAppointments;
  String get activePatients;
  String get newPrescription;
  String get home;
  String get schedule;
  String get settings;
  String get searchPatientHint;
  String get emergencyAlert;
  String get noAlerts;
  String get errorLoadingAlerts;
  String get inProgress;
  String get upcoming;
  String get confirmed;
  String get cancelled;
  String get completed;
  String get years;
  String get joinCall;
  String get close;
  String get noNotifications;
  String get errorLoadingNotifications;
  
  String timeAgo(DateTime date);
}

// IMPLÉMENTATION FRANÇAISE
class AppLocalizationsFr extends AppLocalizations {
  @override String get dashboardTitle => 'Tableau de bord médical';
  @override String get welcome => 'Bienvenue';
  @override String get doctor => 'Docteur';
  @override String get search => 'Rechercher';
  @override String get notifications => 'Notifications';
  @override String get securityStatus => 'Statut de sécurité';
  @override String get urgentAlerts => 'Alertes urgentes';
  @override String get viewAll => 'Tout voir';
  @override String get statistics => 'Statistiques';
  @override String get patients => 'Patients';
  @override String get appointments => 'Rendez-vous';
  @override String get analyses => 'Analyses';
  @override String get emergencies => 'Urgences';
  @override String get quickActions => 'Actions rapides';
  @override String get videoConsultation => 'Visio Consultation';
  @override String get ePrescription => 'Ordonnance Électronique';
  @override String get aiAnalysis => 'Analyse IA';
  @override String get connectedPharmacy => 'Pharmacie Connectée';
  @override String get newLabel => 'Nouveau';
  @override String get todaysAppointments => 'Rendez-vous du jour';
  @override String get activePatients => 'Patients actifs';
  @override String get newPrescription => 'Nouvelle ordonnance';
  @override String get home => 'Accueil';
  @override String get schedule => 'Agenda';
  @override String get settings => 'Réglages';
  @override String get searchPatientHint => 'Rechercher un patient...';
  @override String get emergencyAlert => 'Alerte d\'urgence';
  @override String get noAlerts => 'Aucune alerte urgente';
  @override String get errorLoadingAlerts => 'Erreur de chargement des alertes';
  @override String get inProgress => 'En cours';
  @override String get upcoming => 'À venir';
  @override String get confirmed => 'Confirmé';
  @override String get cancelled => 'Annulé';
  @override String get completed => 'Terminé';
  @override String get years => 'ans';
  @override String get joinCall => 'Rejoindre l\'appel';
  @override String get close => 'Fermer';
  @override String get noNotifications => 'Aucune notification';
  @override String get errorLoadingNotifications => 'Erreur de chargement des notifications';
  
  @override
  String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inMinutes < 60) {
      return 'Il y a ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours} h';
    } else {
      return 'Il y a ${difference.inDays} j';
    }
  }
}

// DELEGATE POUR LA LOCALISATION
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) => ['fr', 'en'].contains(locale.languageCode);
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizationsFr(); // Retourne toujours français pour l'instant
  }
  
  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

// CLASSE UTILITAIRE POUR LES LOCALES
class L10n {
  static const List<Locale> all = [
    Locale('fr'),
    Locale('en'),
  ];
}

// EXTENSION POUR ACCÉDER FACILEMENT AUX TRADUCTIONS
extension LocalizationExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}