import 'package:hive/hive.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sante_afrique/core/models/patient.dart';

class SyncDatabase {
  final Database sqliteDb;
  final Box syncQueueBox;

  SyncDatabase(this.sqliteDb, this.syncQueueBox);

  // Sauvegarder les patients depuis l'API
  Future<void> savePatientsFromApi(List<dynamic> patientsData) async {
    for (final patientData in patientsData) {
      final patient = Patient.fromJson(patientData);
      
      // Vérifier si le patient existe déjà
      final existing = await sqliteDb.query(
        'patients',
        where: 'id = ?',
        whereArgs: [patient.id],
      );
      
      final patientMap = patient.toSqliteMap();
      patientMap['synced'] = 1; // Marquer comme synchronisé
      
      if (existing.isEmpty) {
        // Nouveau patient
        await sqliteDb.insert('patients', patientMap);
      } else {
        // Mettre à jour si plus récent
        final localUpdated = existing.first['updated_at'];
        final remoteUpdated = patient.updatedAt?.toIso8601String();
        
        if (remoteUpdated != null && localUpdated != remoteUpdated) {
          await sqliteDb.update(
            'patients',
            patientMap,
            where: 'id = ?',
            whereArgs: [patient.id],
          );
        }
      }
    }
  }

  // Obtenir les modifications locales
  Future<List<Map<String, dynamic>>> getLocalChanges() async {
    final unsyncedPatients = await sqliteDb.query(
      'patients',
      where: 'synced = 0',
    );
    
    return unsyncedPatients.map((patientMap) {
      final patient = Patient.fromSqliteMap(patientMap);
      final action = patient.id.startsWith('local_') ? 'create' : 'update';
      
      return {
        'type': 'patient',
        'action': action,
        'data': patient.toJson(),
        'local_id': patient.id,
      };
    }).toList();
  }

  // Marquer comme synchronisé
  Future<void> markAsSynced(String type, String localId) async {
    if (type == 'patient') {
      await sqliteDb.update(
        'patients',
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [localId],
      );
    }
    // Ajouter d'autres types ici
  }

  // Gérer la file d'attente Hive
  Future<void> addToQueue(String type, String action, Map<String, dynamic> data) async {
    final queueItem = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'type': type,
      'action': action,
      'data': data,
      'createdAt': DateTime.now().toIso8601String(),
      'retryCount': 0,
    };
    
    await syncQueueBox.add(queueItem);
  }

  Future<void> processQueueItem(int index) async {
    final item = syncQueueBox.getAt(index);
    if (item == null) return;
    
    // Implémentez la logique de traitement ici
    // ...
    
    await syncQueueBox.deleteAt(index);
  }

  Future<int> getQueueSize() async {
    return syncQueueBox.length;
  }
}