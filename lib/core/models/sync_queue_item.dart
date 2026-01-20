

class SyncQueueItem {
  final String id;
  final String type; // 'patient', 'prescription', 'appointment', etc.
  final String action; // 'create', 'update', 'delete'
  final Map<String, dynamic> data;
  final DateTime createdAt;
  int retryCount;

  SyncQueueItem({
    required this.id,
    required this.type,
    required this.action,
    required this.data,
    required this.createdAt,
    this.retryCount = 0,
  });

  // Convertir en Map pour Hive/SQLite
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'action': action,
      'data': data,
      'createdAt': createdAt.toIso8601String(),
      'retryCount': retryCount,
    };
  }

  // Créer depuis Map
  factory SyncQueueItem.fromJson(Map<String, dynamic> map) {
    return SyncQueueItem(
      id: map['id'] as String,
      type: map['type'] as String,
      action: map['action'] as String,
      data: Map<String, dynamic>.from(map['data'] as Map),
      createdAt: DateTime.parse(map['createdAt'] as String),
      retryCount: map['retryCount'] as int,
    );
  }
}