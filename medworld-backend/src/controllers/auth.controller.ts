import { Request, Response } from 'express';
import { EncryptionService } from '../utils/encryption';

export class AuthController {
  // Exemple: Connexion utilisateur
  static async login(req: Request, res: Response): Promise<void> {
    try {
      const { email, password } = req.body;

      // Validation basique
      if (!email || !password) {
        res.status(400).json({
          success: false,
          error: 'Données manquantes',
          message: 'Email et mot de passe requis'
        });
        return;
      }

      // Ici, vous récupéreriez l'utilisateur depuis MongoDB
      // const user = await UserModel.findOne({ email });
      
      // Pour l'exemple, un utilisateur fictif
      // REMPLACEZ CE CODE par votre logique de base de données
      const mockUser = {
        id: '123456789',
        email: email,
        passwordHash: await EncryptionService.hashPassword('password123'), // En vrai, récupérez depuis la DB
        firstName: 'John',
        lastName: 'Doe',
        role: 'patient',
        isActive: true,
        createdAt: new Date()
      };

      // Vérifier si l'utilisateur existe et est actif
      if (!mockUser || !mockUser.isActive) {
        res.status(401).json({
          success: false,
          error: 'Identifiants invalides',
          message: 'Email ou mot de passe incorrect'
        });
        return;
      }

      // Vérifier le mot de passe
      const isValidPassword = await EncryptionService.verifyPassword(
        password,
        mockUser.passwordHash
      );

      if (!isValidPassword) {
        res.status(401).json({
          success: false,
          error: 'Identifiants invalides',
          message: 'Email ou mot de passe incorrect'
        });
        return;
      }

      // Créer le payload du token
      const tokenPayload = {
        userId: mockUser.id,
        email: mockUser.email,
        role: mockUser.role,
        firstName: mockUser.firstName,
        lastName: mockUser.lastName
      };

      // Générer le token JWT
      const token = EncryptionService.generateToken(tokenPayload);

      // Réponse réussie
      res.status(200).json({
        success: true,
        message: 'Connexion réussie',
        data: {
          user: {
            id: mockUser.id,
            email: mockUser.email,
            firstName: mockUser.firstName,
            lastName: mockUser.lastName,
            role: mockUser.role
          },
          token,
          expiresIn: process.env.JWT_EXPIRES_IN || '7d'
        }
      });

    } catch (error) {
      console.error('Login error:', error);
      res.status(500).json({
        success: false,
        error: 'Erreur serveur',
        message: 'Une erreur est survenue lors de la connexion'
      });
    }
  }

  // Exemple: Inscription utilisateur
  static async register(req: Request, res: Response): Promise<void> {
    try {
      const { email, password, firstName, lastName, role = 'patient' } = req.body;

      // Validation
      if (!email || !password || !firstName || !lastName) {
        res.status(400).json({
          success: false,
          error: 'Données manquantes',
          message: 'Tous les champs sont requis'
        });
        return;
      }

      // Vérifier si l'utilisateur existe déjà
      // const existingUser = await UserModel.findOne({ email });
      // if (existingUser) {
      //   res.status(409).json({
      //     success: false,
      //     error: 'Email déjà utilisé',
      //     message: 'Un compte avec cet email existe déjà'
      //   });
      //   return;
      // }

      // Chiffrer les données sensibles (optionnel, selon vos besoins)
      const encryptedEmail = EncryptionService.encrypt(email);
      const encryptedFirstName = EncryptionService.encrypt(firstName);
      const encryptedLastName = EncryptionService.encrypt(lastName);

      // Hasher le mot de passe
      const passwordHash = await EncryptionService.hashPassword(password);

      // Créer l'utilisateur dans la base de données
      // const newUser = await UserModel.create({
      //   email: encryptedEmail,
      //   passwordHash,
      //   firstName: encryptedFirstName,
      //   lastName: encryptedLastName,
      //   role,
      //   isActive: true
      // });

      // Pour l'exemple, un utilisateur fictif
      const newUser = {
        id: 'new_user_123',
        email: encryptedEmail,
        firstName: encryptedFirstName,
        lastName: encryptedLastName,
        role,
        isActive: true,
        createdAt: new Date()
      };

      // Générer le token pour la nouvelle session
      const tokenPayload = {
        userId: newUser.id,
        email: email, // Email original pour le payload
        role: newUser.role,
        firstName: firstName,
        lastName: lastName
      };

      const token = EncryptionService.generateToken(tokenPayload);

      res.status(201).json({
        success: true,
        message: 'Compte créé avec succès',
        data: {
          user: {
            id: newUser.id,
            email: email,
            firstName: firstName,
            lastName: lastName,
            role: newUser.role
          },
          token
        }
      });

    } catch (error) {
      console.error('Registration error:', error);
      res.status(500).json({
        success: false,
        error: 'Erreur serveur',
        message: 'Une erreur est survenue lors de l\'inscription'
      });
    }
  }

  // Récupérer le profil utilisateur
  static async getProfile(req: Request, res: Response): Promise<void> {
    try {
      // L'utilisateur est attaché à req par le middleware auth
      const user = (req as any).user;
      
      // Récupérer les données utilisateur depuis la base de données
      // const userData = await UserModel.findById(user.userId);
      
      // Pour l'exemple, retourner les données du token
      res.status(200).json({
        success: true,
        data: {
          user: {
            id: user.userId,
            email: user.email,
            firstName: user.firstName,
            lastName: user.lastName,
            role: user.role
          }
        }
      });

    } catch (error) {
      console.error('Get profile error:', error);
      res.status(500).json({
        success: false,
        error: 'Erreur serveur',
        message: 'Une erreur est survenue lors de la récupération du profil'
      });
    }
  }

  // Rafraîchir le token
  static async refreshToken(req: Request, res: Response): Promise<void> {
    try {
      const oldToken = req.body.token;
      
      if (!oldToken) {
        res.status(400).json({
          success: false,
          error: 'Token manquant',
          message: 'Le token est requis'
        });
        return;
      }

      // Vérifier l'ancien token
      const decoded = EncryptionService.verifyToken(oldToken);
      
      // Générer un nouveau token avec les mêmes données
      const newToken = EncryptionService.generateToken({
        userId: decoded.userId,
        email: decoded.email,
        role: decoded.role,
        firstName: decoded.firstName,
        lastName: decoded.lastName
      });

      res.status(200).json({
        success: true,
        message: 'Token rafraîchi',
        data: {
          token: newToken,
          expiresIn: process.env.JWT_EXPIRES_IN || '7d'
        }
      });

    } catch (error) {
      console.error('Refresh token error:', error);
      res.status(401).json({
        success: false,
        error: 'Token invalide',
        message: 'Impossible de rafraîchir le token'
      });
    }
  }
}
