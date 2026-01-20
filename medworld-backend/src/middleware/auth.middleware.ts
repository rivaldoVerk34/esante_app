import { Request, Response, NextFunction } from 'express';
import { EncryptionService } from '../utils/encryption';

// Étendre l'interface Request pour inclure l'utilisateur
export interface AuthRequest extends Request {
  user?: any;
}

export const authMiddleware = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    // Récupérer le token depuis le header Authorization
    const authHeader = req.header('Authorization');
    if (!authHeader) {
      res.status(401).json({ 
        success: false,
        error: 'Token d\'authentification manquant',
        message: 'Veuillez vous connecter pour accéder à cette ressource'
      });
      return;
    }

    // Vérifier le format du header (Bearer token)
    const parts = authHeader.split(' ');
    if (parts.length !== 2 || parts[0] !== 'Bearer') {
      res.status(401).json({ 
        success: false,
        error: 'Format de token invalide',
        message: 'Le token doit être au format: Bearer <token>'
      });
      return;
    }

    const token = parts[1];
    
    // Vérifier et décoder le token
    const decoded = EncryptionService.verifyToken(token);
    
    // Attacher l'utilisateur à la requête
    req.user = decoded;
    
    // Ajouter des logs en développement
    if (process.env.NODE_ENV === 'development') {
      console.log(`User authenticated: ${decoded.userId || decoded.email}`);
    }
    
    next();
  } catch (error) {
    const err = error as Error;
    
    // Gérer différents types d'erreurs JWT
    if (err.name === 'JsonWebTokenError') {
      res.status(401).json({ 
        success: false,
        error: 'Token invalide',
        message: 'Le token fourni est invalide'
      });
    } else if (err.name === 'TokenExpiredError') {
      res.status(401).json({ 
        success: false,
        error: 'Token expiré',
        message: 'Votre session a expiré, veuillez vous reconnecter'
      });
    } else {
      res.status(401).json({ 
        success: false,
        error: 'Erreur d\'authentification',
        message: err.message || 'Échec de l\'authentification'
      });
    }
  }
};

// Middleware pour vérifier les rôles
export const requireRole = (...allowedRoles: string[]) => {
  return (req: AuthRequest, res: Response, next: NextFunction) => {
    if (!req.user) {
      res.status(401).json({ 
        success: false,
        error: 'Non authentifié',
        message: 'Vous devez être connecté pour accéder à cette ressource'
      });
      return;
    }

    const userRole = req.user.role;
    
    // Vérifier si l'utilisateur a un des rôles autorisés
    if (!allowedRoles.includes(userRole)) {
      res.status(403).json({ 
        success: false,
        error: 'Permissions insuffisantes',
        message: `Accès refusé. Rôles autorisés: ${allowedRoles.join(', ')}`,
        userRole
      });
      return;
    }

    next();
  };
};

// Middleware pour vérifier la propriété (user ID correspond)
export const requireOwnership = (paramName: string = 'userId') => {
  return (req: AuthRequest, res: Response, next: NextFunction) => {
    if (!req.user) {
      res.status(401).json({ 
        success: false,
        error: 'Non authentifié'
      });
      return;
    }

    const requestedId = req.params[paramName];
    const userId = req.user.userId || req.user.id;

    // Admin peut tout faire
    if (req.user.role === 'admin') {
      return next();
    }

    // Vérifier que l'utilisateur accède à ses propres ressources
    if (requestedId !== userId) {
      res.status(403).json({ 
        success: false,
        error: 'Accès non autorisé',
        message: 'Vous ne pouvez accéder qu\'à vos propres ressources'
      });
      return;
    }

    next();
  };
};
