db = db.getSiblingDB('medworld');

// Créer l'utilisateur admin de l'application
db.createUser({
  user: 'medworld_app',
  pwd: '${MONGO_APP_PASSWORD}',
  roles: [
    { role: 'readWrite', db: 'medworld' },
    { role: 'dbAdmin', db: 'medworld' }
  ]
});

// Créer les collections avec validation
db.createCollection('users', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['email', 'passwordHash', 'firstName', 'lastName', 'role', 'isActive'],
      properties: {
        email: {
          bsonType: 'string',
          description: 'doit être une chaîne et est requis',
          pattern: '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$'
        },
        role: {
          enum: ['patient', 'doctor', 'pharmacist', 'admin'],
          description: 'doit être l\'un des rôles autorisés'
        },
        isActive: {
          bsonType: 'bool',
          description: 'doit être un booléen'
        }
      }
    }
  }
});

// Index pour performance
db.users.createIndex({ email: 1 }, { unique: true });
db.users.createIndex({ role: 1 });
db.users.createIndex({ createdAt: -1 });

// Collection pour les prescriptions
db.createCollection('prescriptions', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['patientId', 'doctorId', 'medications', 'status', 'createdAt'],
      properties: {
        patientId: { bsonType: 'objectId' },
        doctorId: { bsonType: 'objectId' },
        status: { enum: ['pending', 'approved', 'rejected', 'fulfilled'] }
      }
    }
  }
});

db.prescriptions.createIndex({ patientId: 1 });
db.prescriptions.createIndex({ doctorId: 1 });
db.prescriptions.createIndex({ status: 1 });
db.prescriptions.createIndex({ createdAt: -1 });
