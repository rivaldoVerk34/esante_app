import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sante_afrique/core/firebase_options.dart';
import 'package:sante_afrique/features/auth/presentation/pages/login_page.dart';
import 'package:sante_afrique/features/auth/presentation/pages/register_page.dart';
import 'package:sante_afrique/features/chat/messagerie%20m%C3%A9dicale.dart';
import 'package:sante_afrique/features/consultation/Visio-Consultation.dart';
import 'package:sante_afrique/features/consultation/presentation/pages/Pharmacie%20Connecte%CC%81e.dart';
// CORRIGEZ les imports pour pointer vers le bon chemin
import 'package:sante_afrique/features/dashboard/presentation/pages/doctor/dashboard_page.dart'; // MODIFIÉ
import 'package:sante_afrique/features/dashboard/presentation/pages/infimier/dashboard_stats.dart';
import 'package:sante_afrique/features/dashboard/presentation/pages/patient/patient_dashboard.dart';
import 'package:sante_afrique/features/laboratories/presentation/pages/laboratoire_dashboard.dart';
import 'package:sante_afrique/features/payments/payment_page.dart';
import 'package:sante_afrique/features/prescriptions/presentation/pages/prescriptions_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialisé avec succès');
  } catch (e) {
    debugPrint('❌ Erreur Firebase: $e');
  }

  runApp(const ProviderScope(child: MyApp()));
}

// ============================================================
// PROVIDERS RIVERPOD
// ============================================================

/// Provider pour l'état d'authentification Firebase
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

/// Provider pour vérifier si l'utilisateur est authentifié
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user != null,
    loading: () => false,
    error: (_, __) => false,
  );
});

/// Provider pour obtenir le rôle de l'utilisateur depuis Firestore
final userRoleProvider = StreamProvider<String>((ref) async* {
  final user = FirebaseAuth.instance.currentUser;
  
  if (user == null) {
    yield 'patient';
    return;
  }
  
  try {
    final docStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots();
    
    await for (final doc in docStream) {
      if (doc.exists) {
        final role = doc.data()?['role'] as String?;
        debugPrint('👤 Rôle utilisateur: $role');
        
        // Mapper les rôles vers les routes correspondantes
        String mappedRole = _mapRole(role);
        yield mappedRole;
      } else {
        yield 'patient';
      }
    }
  } catch (e) {
    debugPrint('⚠️ Erreur récupération rôle: $e');
    yield 'patient';
  }
});

/// Fonction helper pour mapper les rôles
String _mapRole(String? role) {
  if (role == null) return 'patient';
  
  final lowerRole = role.toLowerCase();
  
  if (lowerRole == 'medecin' || lowerRole == 'docteur' || lowerRole == 'doctor') {
    return 'doctor';
  } else if (lowerRole == 'infirmier' || lowerRole == 'infirmiere' || lowerRole == 'nurse') {
    return 'nurse';
  } else if (lowerRole == 'laboratoire' || lowerRole == 'laboratory') {
    return 'laboratory';
  }
  
  return 'patient';
}

// ============================================================
// APPLICATION PRINCIPALE
// ============================================================

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Santé Afrique',
      routerConfig: AppRouter.router(ref),
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
    );
  }
}

// ============================================================
// CONFIGURATION DU ROUTER
// ============================================================

class AppRouter {
  static GoRouter router(WidgetRef ref) {
    return GoRouter(
      initialLocation: '/login',
      debugLogDiagnostics: true,
      
      routes: [
        // ==================== ROUTES PUBLIQUES ====================
        GoRoute(
          path: '/login',
          name: 'login',
          pageBuilder: (context, state) => const MaterialPage(
            child: UltraModernLoginPage(),
          ),
        ),
        
        GoRoute(
          path: '/register',
          name: 'register',
          pageBuilder: (context, state) => const MaterialPage(
            child: UltraModernRegisterPage(),
          ),
        ),

        // ==================== ROUTES PROTÉGÉES ====================
        ShellRoute(
          builder: (context, state, child) {
            return Consumer(
              builder: (context, ref, _) {
                final authState = ref.watch(authStateProvider);
                
                return authState.when(
                  data: (user) {
                    if (user == null) {
                      return const UltraModernLoginPage();
                    }
                    
                    final bottomNav = AppNavigation.buildBottomNavBar(
                      context,
                      state,
                      ref,
                    );
                    
                    return Scaffold(
                      body: child,
                      bottomNavigationBar: bottomNav,
                    );
                  },
                  loading: () => const Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF00E5FF),
                      ),
                    ),
                  ),
                  error: (_, __) => const UltraModernLoginPage(),
                );
              },
            );
          },
          routes: [
            // ========== DASHBOARDS PAR RÔLE ==========
            GoRoute(
              path: '/dashboard',
              name: 'dashboard',
              pageBuilder: (context, state) => const MaterialPage(
                child: RoleBasedDashboardPage(),
              ),
            ),
            
            GoRoute(
              path: '/doctor-dashboard',
              name: 'doctor-dashboard',
              pageBuilder: (context, state) => const MaterialPage(
                child: MediWorldUltraDashboard(),
              ),
            ),
            
            GoRoute(
              path: '/patient-dashboard',
              name: 'patient-dashboard',
              pageBuilder: (context, state) => const MaterialPage(
                child: NeoHealthPatientDashboard(),
              ),
            ),
            
            GoRoute(
              path: '/nurse-dashboard',
              name: 'nurse-dashboard',
              pageBuilder: (context, state) => const MaterialPage(
                child: UltraModernNurseDashboard(),
              ),
            ),
            
            GoRoute(
              path: '/lab-dashboard',
              name: 'lab-dashboard',
              pageBuilder: (context, state) => const MaterialPage(
                child: NeoLabInternationalPage(),
              ),
            ),

            // ========== FONCTIONNALITÉS COMMUNES ==========
            GoRoute(
              path: '/laboratories',
              name: 'laboratories',
              pageBuilder: (context, state) => MaterialPage(
                child: _buildPageWithBack(
                  context,
                  const NeoLabInternationalPage(),
                ),
              ),
            ),
            
            GoRoute(
              path: '/prescription',
              name: 'prescription',
              pageBuilder: (context, state) {
                final args = state.extra as Map<String, dynamic>? ?? {};
                return MaterialPage(
                  child: _buildPageWithBack(
                    context,
                    FuturisticPrescriptionPage(
                      patientName: args['patientName'] ?? 'Patient',
                      patientAge: args['patientAge'] ?? '',
                      diagnosis: args['diagnosis'] ?? '',
                    ),
                  ),
                );
              },
            ),
            
            GoRoute(
              path: '/payment',
              name: 'payment',
              pageBuilder: (context, state) {
                final args = state.extra as Map<String, dynamic>? ?? {};
                return MaterialPage(
                  child: _buildPageWithBack(
                    context,
                    QuantumPaymentHub(
                      amount: args['amount'] ?? 0.0,
                      serviceName: args['service'] ?? 'Service',
                    ),
                  ),
                );
              },
            ),
            
            GoRoute(
              path: '/video-consultation',
              name: 'video_consultation',
              pageBuilder: (context, state) {
                final args = state.extra as Map<String, dynamic>? ?? {};
                return MaterialPage(
                  child: _buildPageWithBack(
                    context,
                    AdvancedVideoConsultationPage(
                      patientId: args['patientId'] ?? '',
                      appointmentId: args['appointmentId'] ?? '',
                      doctorId: args['doctorId'] ?? '',
                    ),
                  ),
                );
              },
            ),
            
            GoRoute(
              path: '/pharmacy',
              name: 'pharmacy',
              pageBuilder: (context, state) => MaterialPage(
                child: _buildPageWithBack(
                  context,
                  const PharmacyConnectPage(),
                ),
              ),
            ),
            
            GoRoute(
              path: '/chat',
              name: 'chat',
              pageBuilder: (context, state) => MaterialPage(
                child: _buildPageWithBack(
                  context,
                  const SecureMedicalMessagingPage(),
                ),
              ),
            ),
          ],
        ),

        // ==================== PAGES SPÉCIALES ====================
        GoRoute(
          path: '/payment/success',
          name: 'payment-success',
          pageBuilder: (context, state) {
            final args = state.extra as Map<String, dynamic>? ?? {};
            return MaterialPage(
              child: Scaffold(
                backgroundColor: const Color(0xFF0A0A0A),
                body: _buildPaymentSuccessPage(context, args),
              ),
            );
          },
        ),
      ],
      
      // ==================== LOGIQUE DE REDIRECTION ====================
      redirect: (context, state) async {
        final isAuthenticated = ref.read(isAuthenticatedProvider);
        final currentPath = state.uri.path;
        final isAuthPage = currentPath == '/login' || currentPath == '/register';
        final isSpecialPage = currentPath == '/payment/success';

        debugPrint('🔄 Redirect - Path: $currentPath, Auth: $isAuthenticated');

        // Si l'utilisateur est authentifié et essaie d'accéder aux pages d'auth
        if (isAuthenticated && isAuthPage) {
          final userRole = await _getUserRole();
          debugPrint('✅ Utilisateur authentifié, redirection vers dashboard: $userRole');
          return _getDashboardRoute(userRole);
        }

        // Si l'utilisateur n'est pas authentifié et essaie d'accéder à une page protégée
        if (!isAuthenticated && !isAuthPage && !isSpecialPage) {
          debugPrint('🔒 Non authentifié, redirection vers login');
          return '/login';
        }

        // Redirection du dashboard générique vers le dashboard spécifique
        if (isAuthenticated && currentPath == '/dashboard') {
          final userRole = await _getUserRole();
          return _getDashboardRoute(userRole);
        }

        return null;
      },

      errorBuilder: (context, state) => Scaffold(
        backgroundColor: const Color(0xFF0A0A0A),
        body: _buildErrorPage(context, state),
      ),
    );
  }

  // ==================== MÉTHODES D'AIDE ====================

  static Widget _buildPageWithBack(BuildContext context, Widget child) {
    return Stack(
      children: [
        child,
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 20,
          child: _buildBackButton(context),
        ),
      ],
    );
  }

  static Widget _buildBackButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (context.canPop()) {
          context.pop();
        } else {
          // Retour au dashboard approprié
          context.go('/dashboard');
        }
      },
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00E5FF), Color(0xFF00B8D4)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E5FF).withOpacity(0.5),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    ).animate().slideX(
      begin: -0.5,
      duration: 300.ms,
      curve: Curves.easeOut,
    );
  }

  static Future<String> _getUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'patient';
    
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      
      if (doc.exists) {
        final role = doc.data()?['role'] as String?;
        return _mapRole(role);
      }
    } catch (e) {
      debugPrint('⚠️ Erreur récupération rôle: $e');
    }
    
    return 'patient';
  }

  static String _getDashboardRoute(String role) {
    debugPrint('📍 Dashboard route pour rôle: $role');
    switch (role) {
      case 'doctor':
        return '/doctor-dashboard';
      case 'nurse':
        return '/nurse-dashboard';
      case 'laboratory':
        return '/lab-dashboard';
      case 'patient':
      default:
        return '/patient-dashboard';
    }
  }

  static Widget _buildPaymentSuccessPage(BuildContext context, Map<String, dynamic> args) {
    return Stack(
      children: [
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5FF).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF00E5FF),
                  size: 80,
                ),
              ).animate().scale(delay: 200.ms, curve: Curves.elasticOut),
              const SizedBox(height: 32),
              const Text(
                'PAIEMENT RÉUSSI',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 16),
              Text(
                '${args['amount'] ?? 0} FCFA',
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 36,
                  fontWeight: FontWeight.w600,
                ),
              ).animate().slideY(begin: 0.3, delay: 600.ms),
              const SizedBox(height: 8),
              Text(
                args['service'] ?? 'Service médical',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 18,
                ),
              ).animate().fadeIn(delay: 800.ms),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () => context.go('/dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                ),
                icon: const Icon(Icons.home_rounded, size: 24),
                label: const Text(
                  'RETOUR AU DASHBOARD',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),
              ).animate().scale(delay: 1000.ms),
            ],
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 20,
          child: _buildBackButton(context),
        ),
      ],
    );
  }

  static Widget _buildErrorPage(BuildContext context, GoRouterState state) {
    return Stack(
      children: [
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4081).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 80,
                  color: Color(0xFFFF4081),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                '404',
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Page non trouvée',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  state.uri.path,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 14,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () => context.go('/dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.home_rounded),
                label: const Text(
                  'RETOUR À L\'ACCUEIL',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 20,
          child: _buildBackButton(context),
        ),
      ],
    );
  }
}

// ============================================================
// PAGE DE DASHBOARD BASÉE SUR LE RÔLE
// ============================================================

class RoleBasedDashboardPage extends ConsumerWidget {
  const RoleBasedDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userRoleAsync = ref.watch(userRoleProvider);
    
    return userRoleAsync.when(
      data: (role) {
        switch (role) {
          case 'doctor':
            return const MediWorldUltraDashboard();
          case 'nurse':
            return const UltraModernNurseDashboard();
          case 'laboratory':
            return const NeoLabInternationalPage();
          case 'patient':
          default:
            return const NeoHealthPatientDashboard();
        }
      },
      loading: () => const Scaffold(
        backgroundColor: Color(0xFF0A0A0A),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF00E5FF),
          ),
        ),
      ),
      error: (_, __) => Scaffold(
        backgroundColor: const Color(0xFF0A0A0A),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Color(0xFFFF4081),
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Erreur de chargement',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text('RETOUR À LA CONNEXION'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// THÈME DE L'APPLICATION
// ============================================================

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: const Color(0xFF0A0A0A),
      primaryColor: const Color(0xFF00E5FF),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF00E5FF),
        secondary: Color(0xFFFF4081),
        surface: Color(0xFF0A0A0A),
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        error: Color(0xFFFF4081),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Color(0xFF00E5FF)),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withOpacity(0.05),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00E5FF),
          foregroundColor: Colors.black,
          elevation: 8,
          padding: const EdgeInsets.symmetric(
            horizontal: 32,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      useMaterial3: true,
    );
  }
}

// ============================================================
// NAVIGATION BAR INTELLIGENTE
// ============================================================

class AppNavigation {
  static Widget? buildBottomNavBar(
    BuildContext context,
    GoRouterState state,
    WidgetRef ref,
  ) {
    final currentPath = state.uri.path;
    final userRoleAsync = ref.watch(userRoleProvider);
    
    final userRole = userRoleAsync.whenOrNull(data: (role) => role) ?? 'patient';
    
    // Masquer la bottom nav sur certaines pages
    final hideNavPaths = ['/login', '/register', '/payment/success'];
    if (hideNavPaths.any((path) => currentPath.startsWith(path))) {
      return null; // Pas de bottom nav
    }
    
    return BottomNavigationBar(
      currentIndex: _getCurrentIndex(currentPath, userRole),
      onTap: (index) => _onBottomNavTap(context, index, userRole),
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color(0xFF1A1F2E),
      selectedItemColor: const Color(0xFF00E5FF),
      unselectedItemColor: Colors.white.withOpacity(0.6),
      selectedLabelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
      unselectedLabelStyle: const TextStyle(fontSize: 11),
      elevation: 16,
      items: _getNavItems(userRole),
    );
  }

  static List<BottomNavigationBarItem> _getNavItems(String userRole) {
    switch (userRole) {
      case 'doctor':
        return const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.science_outlined),
            activeIcon: Icon(Icons.science_rounded),
            label: 'Laboratoires',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication_outlined),
            activeIcon: Icon(Icons.medication_rounded),
            label: 'Ordonnances',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.payment_outlined),
            activeIcon: Icon(Icons.payment_rounded),
            label: 'Paiement',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_outlined),
            activeIcon: Icon(Icons.chat_rounded),
            label: 'Messages',
          ),
        ];
      
      case 'nurse':
        return const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.science_outlined),
            activeIcon: Icon(Icons.science_rounded),
            label: 'Laboratoires',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.payment_outlined),
            activeIcon: Icon(Icons.payment_rounded),
            label: 'Paiement',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_outlined),
            activeIcon: Icon(Icons.chat_rounded),
            label: 'Messages',
          ),
        ];
      
      case 'laboratory':
        return const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.science_outlined),
            activeIcon: Icon(Icons.science_rounded),
            label: 'Analyses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_outlined),
            activeIcon: Icon(Icons.chat_rounded),
            label: 'Messages',
          ),
        ];
      
      case 'patient':
      default:
        return const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication_outlined),
            activeIcon: Icon(Icons.medication_rounded),
            label: 'Ordonnances',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.payment_outlined),
            activeIcon: Icon(Icons.payment_rounded),
            label: 'Paiement',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_outlined),
            activeIcon: Icon(Icons.chat_rounded),
            label: 'Messages',
          ),
        ];
    }
  }

  static int _getCurrentIndex(String path, String userRole) {
    // Dashboard
    if (path.contains('dashboard') || path == '/') return 0;
    
    switch (userRole) {
      case 'doctor':
        if (path.startsWith('/laboratories')) return 1;
        if (path.startsWith('/prescription')) return 2;
        if (path.startsWith('/payment')) return 3;
        if (path.startsWith('/chat')) return 4;
        break;
        
      case 'nurse':
        if (path.startsWith('/laboratories')) return 1;
        if (path.startsWith('/payment')) return 2;
        if (path.startsWith('/chat')) return 3;
        break;
        
      case 'laboratory':
        if (path.startsWith('/laboratories')) return 1;
        if (path.startsWith('/chat')) return 2;
        break;
        
      case 'patient':
      default:
        if (path.startsWith('/prescription')) return 1;
        if (path.startsWith('/payment')) return 2;
        if (path.startsWith('/chat')) return 3;
        break;
    }
    
    return 0;
  }

  static void _onBottomNavTap(
    BuildContext context,
    int index,
    String userRole,
  ) {
    final routes = _getRoutesForRole(userRole);
    if (index >= 0 && index < routes.length) {
      final route = routes[index];
      if (route['extra'] != null) {
        context.go(route['path']!, extra: route['extra']);
      } else {
        context.go(route['path']!);
      }
    }
  }

  static List<Map<String, dynamic>> _getRoutesForRole(String userRole) {
    switch (userRole) {
      case 'doctor':
        return [
          {'path': '/doctor-dashboard'},
          {'path': '/laboratories'},
          {
            'path': '/prescription',
            'extra': {
              'patientName': 'Nouveau Patient',
              'patientAge': '',
              'diagnosis': ''
            }
          },
          {
            'path': '/payment',
            'extra': {
              'amount': 15000.0,
              'service': 'Consultation'
            }
          },
          {'path': '/chat'},
        ];
      
      case 'nurse':
        return [
          {'path': '/nurse-dashboard'},
          {'path': '/laboratories'},
          {
            'path': '/payment',
            'extra': {
              'amount': 15000.0,
              'service': 'Consultation'
            }
          },
          {'path': '/chat'},
        ];
      
      case 'laboratory':
        return [
          {'path': '/lab-dashboard'},
          {'path': '/laboratories'},
          {'path': '/chat'},
        ];
      
      case 'patient':
      default:
        return [
          {'path': '/patient-dashboard'},
          {
            'path': '/prescription',
            'extra': {
              'patientName': 'Mes Ordonnances',
              'patientAge': '',
              'diagnosis': ''
            }
          },
          {
            'path': '/payment',
            'extra': {
              'amount': 15000.0,
              'service': 'Consultation'
            }
          },
          {'path': '/chat'},
        ];
    }
  }
}