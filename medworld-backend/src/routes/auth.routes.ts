import { Router } from 'express';
import { AuthController } from '../controllers/auth.controller';
import { authMiddleware } from '../middleware/auth.middleware';

const router = Router();

// AJOUTEZ CETTE ROUTE TEMPORAIRE POUR DEBUG ↓
/**
 * @route   GET /api/auth/login
 * @desc    Debug - Vérifier que la route existe
 * @access  Public
 */
router.get('/login', (req, res) => {
  res.json({
    success: true,
    message: 'Route POST /api/auth/login est disponible',
    method: 'Utilisez POST avec {email, password} pour vous connecter',
    endpoint: 'POST /api/auth/login',
    availableRoutes: [
      'POST /api/auth/login - Connexion utilisateur',
      'POST /api/auth/register - Inscription utilisateur',
      'GET /api/auth/profile - Profil utilisateur (protégé)',
      'POST /api/auth/refresh-token - Rafraîchir token',
      'POST /api/auth/logout - Déconnexion'
    ],
    timestamp: new Date().toISOString()
  });
});
// FIN DE LA ROUTE TEMPORAIRE ↑

/**
 * @route   POST /api/auth/login
 * @desc    Connexion utilisateur
 * @access  Public
 */
router.post('/login', AuthController.login);

/**
 * @route   POST /api/auth/register
 * @desc    Inscription utilisateur
 * @access  Public
 */
router.post('/register', AuthController.register);

/**
 * @route   GET /api/auth/profile
 * @desc    Récupérer le profil utilisateur
 * @access  Private
 */
router.get('/profile', authMiddleware, AuthController.getProfile);

/**
 * @route   POST /api/auth/refresh-token
 * @desc    Rafraîchir le token JWT
 * @access  Public (mais avec token expiré)
 */
router.post('/refresh-token', AuthController.refreshToken);

/**
 * @route   POST /api/auth/logout
 * @desc    Déconnexion (côté client généralement)
 * @access  Private
 */
router.post('/logout', authMiddleware, (req, res) => {
  // Sur le backend, on pourrait invalider le token dans une blacklist
  // Pour l'instant, le client doit simplement supprimer le token
  
  res.status(200).json({
    success: true,
    message: 'Déconnexion réussie'
  });
});

export default router;