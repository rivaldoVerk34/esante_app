import express from 'express';
import dotenv from 'dotenv';
import cors from 'cors';
import path from 'path';

// Import des routes d'authentification
import authRoutes from './routes/auth.routes';

// Charger les variables d'environnement
dotenv.config();

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors({
  origin: process.env.CLIENT_URL || 'http://localhost:3000',
  credentials: true
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Servir les fichiers statiques si nécessaire
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

// Route de santé
app.get('/api/health', (req, res) => {
  res.json({
    status: 'OK',
    message: 'MedWorld API en ligne',
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV || 'development',
    version: '1.0.0',
    services: {
      database: process.env.MONGODB_URI ? 'Configuré' : 'Non configuré',
      redis: process.env.REDIS_URL ? 'Configuré' : 'Non configuré'
    }
  });
});

// Route racine
app.get('/', (req, res) => {
  res.json({
    name: 'MedWorld API',
    description: 'API pour l\'application e-santé MedWorld',
    version: '1.0.0',
    endpoints: {
      health: '/api/health',
      auth: '/api/auth',
      documentation: 'À venir...'
    },
    status: 'actif'
  });
});

// Routes d'authentification
app.use('/api/auth', authRoutes);

// Gestion des erreurs 404
app.use((req, res) => {
  res.status(404).json({
    error: 'Route non trouvée',
    path: req.originalUrl,
    method: req.method,
    timestamp: new Date().toISOString()
  });
});

// Gestion des erreurs globales
app.use((err: Error, req: express.Request, res: express.Response, next: express.NextFunction) => {
  console.error('Erreur serveur:', err);
  res.status(500).json({
    error: 'Erreur interne du serveur',
    message: process.env.NODE_ENV === 'development' ? err.message : 'Une erreur est survenue',
    timestamp: new Date().toISOString()
  });
});

// Démarrer le serveur
const server = app.listen(PORT, () => {
  console.log('='.repeat(60));
  console.log(`🚀  Serveur MedWorld démarré avec succès`);
  console.log(`📍  URL: http://localhost:${PORT}`);
  console.log(`📁  Environnement: ${process.env.NODE_ENV || 'development'}`);
  console.log(`🗓️  Date: ${new Date().toLocaleString()}`);
  console.log('='.repeat(60));
});

// Gestion propre de l'arrêt
process.on('SIGTERM', () => {
  console.log('SIGTERM reçu. Arrêt propre du serveur...');
  server.close(() => {
    console.log('Serveur arrêté.');
    process.exit(0);
  });
});

process.on('SIGINT', () => {
  console.log('SIGINT reçu (Ctrl+C). Arrêt du serveur...');
  server.close(() => {
    console.log('Serveur arrêté.');
    process.exit(0);
  });
});