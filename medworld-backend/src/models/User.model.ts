import mongoose, { Schema, Document } from 'mongoose';
import { EncryptionService } from '../utils/encryption';
import validator from 'validator';
import crypto from 'crypto';

export interface IUser extends Document {
  email: string;
  passwordHash: string;
  firstName: string;
  lastName: string;
  phone?: string;
  role: 'patient' | 'doctor' | 'pharmacist' | 'admin';
  isActive: boolean;
  isVerified: boolean;
  verificationToken?: string;
  resetPasswordToken?: string;
  resetPasswordExpires?: Date;
  lastLogin?: Date;
  loginAttempts: number;
  lockUntil?: Date;
  createdAt: Date;
  updatedAt: Date;
  
  comparePassword(password: string): Promise<boolean>;
  generateVerificationToken(): string;
  generatePasswordResetToken(): string;
}

const UserSchema: Schema = new Schema({
  email: {
    type: String,
    required: [true, 'Email est requis'],
    unique: true,
    lowercase: true,
    trim: true,
    validate: {
      validator: (email: string) => validator.isEmail(email),
      message: 'Email invalide'
    }
  },
  passwordHash: {
    type: String,
    required: [true, 'Mot de passe est requis'],
    minlength: [8, 'Mot de passe doit contenir au moins 8 caractères']
  },
  firstName: {
    type: String,
    required: [true, 'Prénom est requis'],
    trim: true,
    minlength: [2, 'Prénom doit contenir au moins 2 caractères'],
    maxlength: [50, 'Prénom ne peut pas dépasser 50 caractères']
  },
  lastName: {
    type: String,
    required: [true, 'Nom est requis'],
    trim: true,
    minlength: [2, 'Nom doit contenir au moins 2 caractères'],
    maxlength: [50, 'Nom ne peut pas dépasser 50 caractères']
  },
  phone: {
    type: String,
    trim: true,
    validate: {
      validator: function(v: string) {
        return !v || validator.isMobilePhone(v, 'any', { strictMode: false });
      },
      message: 'Numéro de téléphone invalide'
    }
  },
  role: {
    type: String,
    enum: {
      values: ['patient', 'doctor', 'pharmacist', 'admin'],
      message: 'Rôle {VALUE} n\'est pas supporté'
    },
    default: 'patient'
  },
  isActive: {
    type: Boolean,
    default: true
  },
  isVerified: {
    type: Boolean,
    default: false
  },
  verificationToken: String,
  resetPasswordToken: String,
  resetPasswordExpires: Date,
  lastLogin: Date,
  loginAttempts: {
    type: Number,
    default: 0,
    min: 0
  },
  lockUntil: Date
}, {
  timestamps: true,
  toJSON: {
    transform: function(doc, ret: any) {
      // Supprimer les champs sensibles
      delete ret.passwordHash;
      delete ret.verificationToken;
      delete ret.resetPasswordToken;
      delete ret.resetPasswordExpires;
      delete ret.loginAttempts;
      delete ret.lockUntil;
      delete ret.__v;
      return ret;
    },
    virtuals: true
  },
  toObject: {
    virtuals: true
  }
});

// Index pour performance
UserSchema.index({ email: 1 }, { unique: true });
UserSchema.index({ role: 1 });
UserSchema.index({ isActive: 1 });
UserSchema.index({ isVerified: 1 });
UserSchema.index({ createdAt: -1 });

// Virtual pour nom complet
UserSchema.virtual('fullName').get(function(this: any) {
  return `${this.firstName} ${this.lastName}`;
});

// Méthode pour vérifier le mot de passe avec protection brute-force
UserSchema.methods.comparePassword = async function(this: any, password: string): Promise<boolean> {
  // Vérifier si le compte est verrouillé
  if (this.lockUntil && this.lockUntil > new Date()) {
    const lockMinutes = Math.ceil((this.lockUntil.getTime() - Date.now()) / 60000);
    throw new Error(`Compte temporairement verrouillé. Réessayez dans ${lockMinutes} minutes.`);
  }

  try {
    const isMatch = await EncryptionService.verifyPassword(password, this.passwordHash);
    
    if (isMatch) {
      // Réinitialiser les tentatives en cas de succès
      this.loginAttempts = 0;
      this.lockUntil = undefined;
      this.lastLogin = new Date();
      await this.save();
      return true;
    } else {
      // Incrémenter les tentatives échouées
      this.loginAttempts += 1;
      
      // Verrouiller après 5 tentatives échouées
      if (this.loginAttempts >= 5) {
        this.lockUntil = new Date(Date.now() + 15 * 60 * 1000); // 15 minutes
      }
      
      await this.save();
      return false;
    }
  } catch (error) {
    console.error('Erreur de vérification du mot de passe:', error);
    return false;
  }
};

// Générer un token de vérification
UserSchema.methods.generateVerificationToken = function(this: any): string {
  const token = crypto.randomBytes(32).toString('hex');
  this.verificationToken = EncryptionService.encrypt(token);
  return token;
};

// Générer un token de réinitialisation de mot de passe
UserSchema.methods.generatePasswordResetToken = function(this: any): string {
  const token = crypto.randomBytes(32).toString('hex');
  this.resetPasswordToken = EncryptionService.encrypt(token);
  this.resetPasswordExpires = new Date(Date.now() + 3600000); // 1 heure
  return token;
};

// ========== CORRECTION ICI ==========
// Middleware de chiffrement - NOUVELLE SYNTAXE MONGOOSE 7
UserSchema.pre('save', async function() {
  const user = this as any;
  
  // Chiffrer seulement si modifié
  if (user.isModified('email')) {
    user.email = EncryptionService.encrypt(user.email.toLowerCase().trim());
  }
  
  if (user.isModified('firstName')) {
    user.firstName = EncryptionService.encrypt(user.firstName.trim());
  }
  
  if (user.isModified('lastName')) {
    user.lastName = EncryptionService.encrypt(user.lastName.trim());
  }
  
  if (user.isModified('phone') && user.phone) {
    user.phone = EncryptionService.encrypt(user.phone.trim());
  }
  
  // Hasher le mot de passe seulement si modifié
  if (user.isModified('passwordHash') && !user.passwordHash.startsWith('$2b$')) {
    user.passwordHash = await EncryptionService.hashPassword(user.passwordHash);
  }
});

// Hook post-save pour logs
UserSchema.post('save', function(doc: any) {
  console.log(`User ${doc.email} saved at ${new Date().toISOString()}`);
});

// Hook pour les erreurs
UserSchema.post('save', function(error: any, doc: any, next: (err?: Error) => void) {
  if (error && error.name === 'MongoServerError' && error.code === 11000) {
    next(new Error('Un utilisateur avec cet email existe déjà'));
  } else if (next) {
    next(error);
  }
});

export const UserModel = mongoose.model<IUser>('User', UserSchema);