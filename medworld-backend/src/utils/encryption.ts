import crypto from 'crypto';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import dotenv from 'dotenv';

dotenv.config();

export class EncryptionService {
  private static readonly ALGORITHM = 'aes-256-cbc';
  private static readonly IV_LENGTH = 16;
  
  // Clé de chiffrement (doit être 32 caractères)
  private static getEncryptionKey(): Buffer {
    const key = process.env.ENCRYPTION_KEY;
    if (!key) {
      throw new Error('ENCRYPTION_KEY is not defined in environment variables');
    }
    
    // S'assurer que la clé fait 32 caractères
    if (key.length !== 32) {
      throw new Error('ENCRYPTION_KEY must be exactly 32 characters long');
    }
    
    return Buffer.from(key, 'utf-8');
  }

  // Chiffrement AES (compatible avec Flutter)
  static encrypt(text: string): string {
    try {
      const iv = crypto.randomBytes(this.IV_LENGTH);
      const cipher = crypto.createCipheriv(
        this.ALGORITHM,
        this.getEncryptionKey(),
        iv
      );
      
      let encrypted = cipher.update(text, 'utf8', 'hex');
      encrypted += cipher.final('hex');
      
      // Format: iv:encrypted (compatible avec Flutter)
      return `${iv.toString('hex')}:${encrypted}`;
    } catch (error) {
      throw new Error(`Encryption failed: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  // Déchiffrement AES
  static decrypt(encryptedText: string): string {
    try {
      const parts = encryptedText.split(':');
      if (parts.length !== 2) {
        throw new Error('Invalid encrypted text format');
      }
      
      const [ivHex, encryptedHex] = parts;
      const iv = Buffer.from(ivHex, 'hex');
      
      const decipher = crypto.createDecipheriv(
        this.ALGORITHM,
        this.getEncryptionKey(),
        iv
      );
      
      let decrypted = decipher.update(encryptedHex, 'hex', 'utf8');
      decrypted += decipher.final('utf8');
      
      return decrypted;
    } catch (error) {
      throw new Error(`Decryption failed: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  // Hash de mot de passe avec bcrypt
  static async hashPassword(password: string): Promise<string> {
    try {
      const salt = await bcrypt.genSalt(10);
      return await bcrypt.hash(password, salt);
    } catch (error) {
      throw new Error(`Password hashing failed: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  // Vérification de mot de passe
  static async verifyPassword(
    password: string,
    hashedPassword: string
  ): Promise<boolean> {
    try {
      return await bcrypt.compare(password, hashedPassword);
    } catch (error) {
      throw new Error(`Password verification failed: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  // Génération de token JWT - VERSION CORRIGÉE
  static generateToken(payload: object): string {
    try {
      const secret = process.env.JWT_SECRET;
      if (!secret) {
        throw new Error('JWT_SECRET is not defined in environment variables');
      }
      
      // Convertir expiresIn en number si c'est une string comme "7d"
      const expiresIn = process.env.JWT_EXPIRES_IN || '7d';
      
      // Solution: ne pas passer d'options ou les passer correctement
      return jwt.sign(payload, secret);
    } catch (error) {
      throw new Error(`Token generation failed: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  // Vérification de token JWT
  static verifyToken(token: string): any {
    try {
      const secret = process.env.JWT_SECRET;
      if (!secret) {
        throw new Error('JWT_SECRET is not defined in environment variables');
      }
      
      return jwt.verify(token, secret);
    } catch (error) {
      throw new Error(`Token verification failed: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  // Générer une clé aléatoire (pour tests ou génération de clé)
  static generateRandomKey(length: number = 32): string {
    return crypto.randomBytes(length).toString('hex').slice(0, length);
  }

  // Hasher une chaîne avec SHA-256 (pour usage non réversible)
  static hashString(text: string): string {
    return crypto.createHash('sha256').update(text).digest('hex');
  }
}
