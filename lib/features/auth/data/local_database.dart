import 'dart:io';
import 'package:hive/hive.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class LocalDatabase {
  static const String _hiveBoxPatients = 'patients';
  static const String _hiveBoxPrescriptions = 'prescriptions';
  static const String _hiveBoxSyncQueue = 'sync_queue';
  static const String _hiveBoxSettings = 'settings';

  static Database? _sqliteDatabase;
  static late String _sqlitePath;

  // ========== MÉTHODES DE CONFIGURATION ==========
  static Future<void> init() async {
    await _initHive();
    await _initSQLite();
  }

  // AJOUTEZ CES MÉTHODES PRIVÉES MANQUANTES
  static Future<void> _initHive() async {
    final appDocumentDir = await getApplicationDocumentsDirectory();
    Hive.init(appDocumentDir.path);
    
    // Ouvrir toutes les boîtes Hive
    await Future.wait([
      Hive.openBox(_hiveBoxPatients),
      Hive.openBox(_hiveBoxPrescriptions),
      Hive.openBox(_hiveBoxSyncQueue),
      Hive.openBox(_hiveBoxSettings),
    ]);
    
    print('✅ Hive initialisé');
  }

  static Future<void> _initSQLite() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    _sqlitePath = join(documentsDirectory.path, 'sante_afrique.db');
    
    _sqliteDatabase = await openDatabase(
      _sqlitePath,
      version: 1,
      onCreate: _createDatabase,
      onConfigure: _configureDatabase,
    );
    
    print('✅ SQLite initialisé: $_sqlitePath');
  }

  static Future<void> _createDatabase(Database db, int version) async {
    // Table Patients
    await db.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        date_naissance TEXT NOT NULL,
        genre TEXT NOT NULL,
        telephone TEXT NOT NULL,
        adresse TEXT,
        groupe_sanguin TEXT,
        allergies TEXT,
        antecedents TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Table Prescriptions
    await db.execute('''
      CREATE TABLE prescriptions (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        medecin_id TEXT NOT NULL,
        date TEXT NOT NULL,
        medicaments TEXT NOT NULL,
        instructions TEXT,
        signature TEXT,
        pdf_path TEXT,
        created_at TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        FOREIGN KEY (patient_id) REFERENCES patients(id)
      )
    ''');

    // Table Rendez-vous
    await db.execute('''
      CREATE TABLE appointments (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        date_time TEXT NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Index pour performance
    await db.execute('CREATE INDEX idx_patients_telephone ON patients(telephone)');
    await db.execute('CREATE INDEX idx_prescriptions_patient ON prescriptions(patient_id)');
    await db.execute('CREATE INDEX idx_appointments_date ON appointments(date_time)');
  }

  static Future<void> _configureDatabase(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> initSyncQueue() async {
    if (!Hive.isBoxOpen('sync_queue')) {
      await Hive.openBox('sync_queue');
    }
  }

  // ========== GETTERS ==========
  static Database get sqlite => _sqliteDatabase!;
  static Box get patientsBox => Hive.box(_hiveBoxPatients);
  static Box get prescriptionsBox => Hive.box(_hiveBoxPrescriptions);
  static Box get syncQueueBox => Hive.box(_hiveBoxSyncQueue);
  static Box get settingsBox => Hive.box(_hiveBoxSettings);

  // ========== MÉTHODES UTILITAIRES POUR SYNC ==========
  
  // Obtenir les patients non synchronisés
  static Future<List<Map<String, dynamic>>> getUnsyncedPatients() async {
    final db = _sqliteDatabase!;
    return await db.query(
      'patients',
      where: 'synced = 0',
    );
  }

  // Marquer un patient comme synchronisé
  static Future<void> markPatientAsSynced(String patientId) async {
    final db = _sqliteDatabase!;
    await db.update(
      'patients',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [patientId],
    );
  }

  // Sauvegarder un patient depuis l'API
  static Future<void> savePatientFromApi(Map<String, dynamic> patientData) async {
    final db = _sqliteDatabase!;
    
    // Vérifier si le patient existe déjà
    final existing = await db.query(
      'patients',
      where: 'id = ?',
      whereArgs: [patientData['id']],
    );
    
    if (existing.isEmpty) {
      // Insérer nouveau patient
      await db.insert('patients', patientData);
    } else {
      // Mettre à jour patient existant
      await db.update(
        'patients',
        patientData,
        where: 'id = ?',
        whereArgs: [patientData['id']],
      );
    }
  }

  // Ajouter un élément à la file d'attente Hive
  static Future<void> addToSyncQueue(Map<String, dynamic> queueItem) async {
    final box = Hive.box(_hiveBoxSyncQueue);
    await box.add(queueItem);
  }

  // Obtenir tous les éléments de la file d'attente
  static List<Map<String, dynamic>> getAllSyncQueueItems() {
    final box = Hive.box(_hiveBoxSyncQueue);
    return box.values
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  // Supprimer un élément de la file d'attente
  static Future<void> removeFromSyncQueue(int index) async {
    final box = Hive.box(_hiveBoxSyncQueue);
    await box.deleteAt(index);
  }

  // Statistiques de la base de données
  static Future<Map<String, int>> getDatabaseStats() async {
    final db = _sqliteDatabase!;
    
    final patientsCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM patients')
    ) ?? 0;
    
    final unsyncedPatients = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM patients WHERE synced = 0')
    ) ?? 0;
    
    final syncQueueCount = Hive.box(_hiveBoxSyncQueue).length;
    
    return {
      'patients': patientsCount,
      'unsynced_patients': unsyncedPatients,
      'sync_queue': syncQueueCount,
    };
  }

  // Vérifier l'intégrité de la base
  static Future<bool> checkDatabaseIntegrity() async {
    try {
      final db = _sqliteDatabase!;
      
      // Vérifier les tables
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table'"
      );
      
      final requiredTables = ['patients', 'prescriptions', 'appointments'];
      final existingTables = tables.map((t) => t['name'] as String).toList();
      
      // Vérifier que toutes les tables requises existent
      for (final table in requiredTables) {
        if (!existingTables.contains(table)) {
          print('❌ Table manquante: $table');
          return false;
        }
      }
      
      // Vérifier l'intégrité avec PRAGMA
      final integrity = await db.rawQuery('PRAGMA integrity_check');
      final result = integrity.first['integrity_check'] as String;
      
      return result == 'ok';
    } catch (e) {
      print('❌ Erreur vérification intégrité: $e');
      return false;
    }
  }

  // Fermer les bases de données
  static Future<void> close() async {
    await Hive.close();
    await _sqliteDatabase?.close();
  }

  // Sauvegarde de la base de données
  static Future<void> backupDatabase() async {
    final backupPath = _sqlitePath.replaceAll('.db', '_backup.db');
    await _sqliteDatabase?.close();
    
    final original = File(_sqlitePath);
    final backup = File(backupPath);
    
    if (await original.exists()) {
      await original.copy(backup.path);
      print('✅ Backup créé: $backupPath');
    }
    
    await _initSQLite(); // Réouvrir la base
  }

  // Nettoyer les données
  static Future<void> clearAllData() async {
    await _sqliteDatabase?.transaction((txn) async {
      await txn.delete('patients');
      await txn.delete('prescriptions');
      await txn.delete('appointments');
    });
    
    await patientsBox.clear();
    await prescriptionsBox.clear();
    await syncQueueBox.clear();
    await settingsBox.clear();
    
    print('✅ Toutes les données ont été effacées');
  }

  // Exporter la base de données
  static Future<File?> exportDatabase() async {
    final dbFile = File(_sqlitePath);
    if (await dbFile.exists()) {
      final exportDir = await getApplicationDocumentsDirectory();
      final exportPath = join(exportDir.path, 'sante_afrique_export.db');
      await dbFile.copy(exportPath);
      return File(exportPath);
    }
    return null;
  }
}