// Define all enums used throughout the app

enum AlertPriority {
  low,
  medium,
  high,
}

enum PatientStatus {
  critical,    // Needs immediate attention
  stable,      // Condition stable
  improving,   // Getting better
  observation, // Under observation
  recovered,   // Fully recovered
}

enum AppointmentStatus {
  confirmed,   // Scheduled and confirmed
  pending,     // Awaiting confirmation
  cancelled,   // Cancelled
  inProgress,  // Currently happening
  upcoming,    // Scheduled for future
  completed,   // Finished
}

enum AppointmentType {
  consultation,
  teleconsultation,
}
