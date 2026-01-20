import 'enums.dart';

class Alert {
  final String id;
  final String title;
  final String description;
  final AlertPriority priority;
  final DateTime timestamp;

  Alert({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.timestamp,
  });
}
