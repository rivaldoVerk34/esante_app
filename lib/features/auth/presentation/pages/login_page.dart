import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class UltraModernLoginPage extends StatefulWidget {
  const UltraModernLoginPage({super.key});

  @override
  State<UltraModernLoginPage> createState() => _UltraModernLoginPageState();
}

class _UltraModernLoginPageState extends State<UltraModernLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _hasNetwork = true;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Connectivity _connectivity = Connectivity();
  
  // ✅ GoogleSignIn v7.2.0
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  @override
  void initState() {
    super.initState();
    _checkCurrentSession();
    _checkNetworkStatus();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _checkCurrentSession() async {
    final user = _auth.currentUser;
    if (user != null && mounted) {
      await Future.delayed(const Duration(milliseconds: 500));
      context.go('/dashboard');
    }
  }

  Future<void> _checkNetworkStatus() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    setState(() {
      _hasNetwork = connectivityResult != ConnectivityResult.none;
    });
    
    _connectivity.onConnectivityChanged.listen((result) {
      if (mounted) {
        setState(() {
          _hasNetwork = result != ConnectivityResult.none;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0B0E11),
                  Color(0xFF1A2332),
                  Color(0xFF0B0E11),
                ],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 450),
                    child: Column(
                      children: [
                        _buildLogo(),
                        const SizedBox(height: 48),
                        _buildLoginForm(),
                        const SizedBox(height: 32),
                        _buildSocialButtons(),
                        const SizedBox(height: 24),
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          if (!_hasNetwork)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                color: Colors.orange,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off, size: 18, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Pas de connexion internet',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00D9FF), Color(0xFF0099FF)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00D9FF).withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Icon(
            Icons.local_hospital_rounded,
            size: 50,
            color: Colors.white,
          ),
        ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
        const SizedBox(height: 24),
        const Text(
          'SANTÉ AFRIQUE',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 8),
        Text(
          'Votre santé, notre priorité',
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 16,
          ),
        ).animate().fadeIn(delay: 300.ms),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Connexion',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 32),
            _buildTextField(
              controller: _emailController,
              label: 'Adresse email',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer votre email';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  return 'Email invalide';
                }
                return null;
              },
            ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.2),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _passwordController,
              label: 'Mot de passe',
              icon: Icons.lock_outline,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white.withOpacity(0.5),
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer votre mot de passe';
                }
                if (value.length < 6) {
                  return 'Minimum 6 caractères';
                }
                return null;
              },
            ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.2),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _handleForgotPassword,
                child: Text(
                  'Mot de passe oublié ?',
                  style: TextStyle(
                    color: const Color(0xFF00D9FF).withOpacity(0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildGradientButton(
              onPressed: _hasNetwork ? _handleLogin : null,
              label: _hasNetwork ? 'Se connecter' : 'Hors ligne',
              isLoading: _isLoading,
              isEnabled: _hasNetwork,
            ).animate().fadeIn(delay: 700.ms).scale(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        prefixIcon: Icon(icon, color: const Color(0xFF00D9FF)),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF00D9FF), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        errorStyle: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _buildGradientButton({
    required VoidCallback? onPressed,
    required String label,
    bool isLoading = false,
    bool isEnabled = true,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: isEnabled
            ? const LinearGradient(
                colors: [Color(0xFF00D9FF), Color(0xFF0099FF)],
              )
            : LinearGradient(
                colors: [
                  Colors.grey.withOpacity(0.5),
                  Colors.grey.withOpacity(0.3),
                ],
              ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: const Color(0xFF00D9FF).withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ]
            : [],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          disabledBackgroundColor: Colors.transparent,
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isEnabled ? Colors.white : Colors.white.withOpacity(0.5),
                ),
              ),
      ),
    );
  }

  Widget _buildSocialButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'OU CONTINUER AVEC',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _buildSocialButton(
                label: 'Google',
                color: const Color(0xFFDB4437),
                icon: Icons.g_mobiledata,
                onPressed: _hasNetwork ? _signInWithGoogle : null,
                isEnabled: _hasNetwork,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSocialButton(
                label: 'Facebook',
                color: const Color(0xFF1877F2),
                icon: Icons.facebook,
                onPressed: _hasNetwork ? () => _showComingSoon('Facebook') : null,
                isEnabled: _hasNetwork,
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 800.ms);
  }

  Widget _buildSocialButton({
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback? onPressed,
    bool isEnabled = true,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEnabled 
              ? Colors.white.withOpacity(0.1) 
              : Colors.grey.withOpacity(0.3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isEnabled ? color : color.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, 
                    color: Colors.white, 
                    size: 20
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isEnabled ? Colors.white : Colors.white.withOpacity(0.3),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Pas encore de compte ? ',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 15,
          ),
        ),
        TextButton(
          onPressed: _hasNetwork ? () => context.go('/register') : null,
          child: Text(
            'Créer un compte',
            style: TextStyle(
              color: _hasNetwork 
                  ? const Color(0xFF00D9FF) 
                  : const Color(0xFF00D9FF).withOpacity(0.3),
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 900.ms);
  }

  // ✅ GOOGLE SIGN-IN - Version 7.2.0
  Future<void> _signInWithGoogle() async {
    if (!_hasNetwork) {
      _showSnackbar('Connexion internet requise', isError: true);
      return;
    }

    print('🔵 Début Google Sign-In');
    setState(() => _isLoading = true);

    try {
      // Étape 1 : Connexion Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        _showSnackbar('Connexion annulée', isError: false);
        return;
      }

      final email = googleUser.email;
      if (email == null || 
          (!email.toLowerCase().endsWith('@gmail.com') && 
           !email.toLowerCase().endsWith('@googlemail.com'))) {
        await _googleSignIn.signOut();
        _showError('Veuillez utiliser un compte Google valide');
        return;
      }

      print('✅ Compte Google: $email');

      // Étape 2 : Obtenir l'authentification
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Étape 3 : Créer les credentials Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Étape 4 : Connexion Firebase
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        _showError('Erreur de connexion avec Firebase');
        return;
      }

      print('✅ Connexion réussie: ${user.email}');

      // Étape 5 : Vérifier/Créer dans Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      
      final userData = {
        'uid': user.uid,
        'email': user.email,
        'name': user.displayName ?? googleUser.displayName ?? 'Utilisateur',
        'photoURL': user.photoURL ?? googleUser.photoUrl,
        'provider': 'google',
        'role': 'patient',
        'lastLogin': FieldValue.serverTimestamp(),
        'emailVerified': user.emailVerified,
      };

      if (!userDoc.exists) {
        userData['createdAt'] = FieldValue.serverTimestamp();
        userData['status'] = 'active';
        await _firestore.collection('users').doc(user.uid).set(userData);
      } else {
        await _firestore.collection('users').doc(user.uid).update(userData);
      }

      if (mounted) {
        _showSnackbar('Connecté avec Google!', isError: false);
        await Future.delayed(const Duration(seconds: 1));
        context.go('/dashboard');
      }

    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Error: ${e.code}');
      _showError(_getErrorMessage(e.code));
    } on Exception catch (e) {
      print('❌ Error: $e');
      _showError('Erreur: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_hasNetwork) {
      _showSnackbar('Connexion internet requise', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (mounted) {
        _showSnackbar('Connexion réussie !', isError: false);
        await Future.delayed(const Duration(milliseconds: 500));
        context.go('/dashboard');
      }
    } on FirebaseAuthException catch (e) {
      _showError(_getErrorMessage(e.code));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleForgotPassword() async {
    if (!_hasNetwork) {
      _showSnackbar('Connexion internet requise', isError: true);
      return;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showError('Veuillez entrer votre email');
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      _showSnackbar('Email de réinitialisation envoyé !', isError: false);
    } on FirebaseAuthException catch (e) {
      _showError(_getErrorMessage(e.code));
    } catch (e) {
      _showError('Erreur lors de l\'envoi de l\'email');
    }
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Email invalide';
      case 'user-disabled':
        return 'Ce compte a été désactivé';
      case 'user-not-found':
        return 'Aucun compte trouvé avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé';
      case 'weak-password':
        return 'Le mot de passe est trop faible';
      case 'operation-not-allowed':
        return 'Cette méthode de connexion n\'est pas autorisée';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard';
      case 'network-request-failed':
        return 'Erreur réseau. Vérifiez votre connexion';
      case 'requires-recent-login':
        return 'Veuillez vous reconnecter';
      case 'account-exists-with-different-credential':
        return 'Un compte existe déjà avec cet email';
      case 'invalid-credential':
        return 'Identifiants invalides';
      default:
        return 'Une erreur est survenue';
    }
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? Colors.redAccent : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showError(String message) {
    _showSnackbar(message, isError: true);
  }

  void _showComingSoon(String provider) {
    _showSnackbar('Connexion via $provider bientôt disponible', isError: false);
  }
}