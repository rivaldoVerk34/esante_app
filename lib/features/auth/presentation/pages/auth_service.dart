import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // ✅ CORRECTION : Configuration GoogleSignIn compatible toutes versions
  late final GoogleSignIn _googleSignIn;
  
  AuthService() {
    if (kIsWeb) {
      // Configuration pour le web
      _googleSignIn = GoogleSignIn(
        clientId: '493397070258-dhe99oqkc50hjm0uuuokbcpivrd2hpb3.apps.googleusercontent.com',
        scopes: ['email', 'profile'],
      );
    } else {
      // Configuration pour mobile - constructeur par défaut
      _googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );
    }
  }

  // ========== CONNEXION GOOGLE (CORRIGÉ POUR TOUTES VERSIONS) ==========
  Future<UserCredential?> signInWithGoogle() async {
    try {
      debugPrint('🔵 Tentative connexion Google...');
      
      if (kIsWeb) {
        return await _signInWithGoogleWeb();
      } else {
        return await _signInWithGoogleMobile();
      }
      
    } catch (e) {
      debugPrint('🔴 Erreur Google Sign In: $e');
      rethrow;
    }
  }

  // Méthode Google pour le web
  Future<UserCredential?> _signInWithGoogleWeb() async {
    try {
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');
      
      final userCredential = await _auth.signInWithPopup(googleProvider);
      
      if (userCredential.user != null) {
        await _createOrUpdateUserProfile(
          userId: userCredential.user!.uid,
          email: userCredential.user!.email ?? '',
          displayName: userCredential.user!.displayName ?? 'Utilisateur',
          photoURL: userCredential.user!.photoURL,
          provider: 'google',
        );
      }
      
      debugPrint('✅ Connexion Google Web réussie');
      return userCredential;
      
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-blocked') {
        debugPrint('⚠️ Popup bloqué, tentative avec redirect...');
        await _auth.signInWithRedirect(GoogleAuthProvider());
        return null;
      }
      rethrow;
    }
  }

  // ✅ MÉTHODE GOOGLE MOBILE COMPATIBLE TOUTES VERSIONS
  Future<UserCredential?> _signInWithGoogleMobile() async {
    try {
      // Étape 1 : Déconnexion préalable
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        debugPrint('⚠️ Impossible de se déconnecter: $e');
      }
      
      debugPrint('📱 Lancement connexion Google interactive...');
      
      // Étape 2 : Connexion interactive (la seule méthode universelle)
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        debugPrint('🔴 Utilisateur a annulé Google Sign-In');
        return null;
      }

      debugPrint('✅ Compte Google sélectionné: ${googleUser.email}');

      // Étape 3 : Obtenir l'authentification
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // ✅ CORRECTION : Accès direct aux propriétés (pas de await)
      final String? idToken = googleAuth.idToken;
      final String? accessToken = googleAuth.accessToken;
      
      if (idToken == null) {
        throw Exception('Token ID Google introuvable');
      }

      debugPrint('✅ Tokens obtenus');

      // Étape 4 : Créer les credentials Firebase
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );

      // Étape 5 : Se connecter à Firebase
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      // Étape 6 : Créer/Mettre à jour le profil
      await _createOrUpdateUserProfile(
        userId: userCredential.user!.uid,
        email: userCredential.user!.email ?? googleUser.email,
        displayName: userCredential.user!.displayName ?? googleUser.displayName ?? 'Utilisateur',
        photoURL: userCredential.user!.photoURL ?? googleUser.photoUrl,
        provider: 'google',
      );
      
      debugPrint('✅ Connexion Google Mobile réussie: ${userCredential.user!.email}');
      return userCredential;
      
    } catch (e, stackTrace) {
      debugPrint('🔴 Erreur Google Sign-In Mobile: $e');
      debugPrint('🔴 StackTrace: $stackTrace');
      rethrow;
    }
  }

  // ========== CONNEXION FACEBOOK ==========
  Future<UserCredential?> signInWithFacebook() async {
    try {
      debugPrint('🔵 Tentative connexion Facebook...');
      
      if (kIsWeb) {
        return await _signInWithFacebookWeb();
      } else {
        return await _signInWithFacebookMobile();
      }
      
    } catch (e) {
      debugPrint('🔴 Erreur Facebook Sign In: $e');
      rethrow;
    }
  }

  Future<UserCredential?> _signInWithFacebookWeb() async {
    try {
      final FacebookAuthProvider facebookProvider = FacebookAuthProvider();
      facebookProvider.addScope('email');
      facebookProvider.addScope('public_profile');
      
      final userCredential = await _auth.signInWithPopup(facebookProvider);
      
      if (userCredential.user != null) {
        await _createOrUpdateUserProfile(
          userId: userCredential.user!.uid,
          email: userCredential.user!.email ?? '',
          displayName: userCredential.user!.displayName ?? 'Utilisateur',
          photoURL: userCredential.user!.photoURL,
          provider: 'facebook',
        );
      }
      
      debugPrint('✅ Connexion Facebook Web réussie');
      return userCredential;
      
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-blocked') {
        debugPrint('⚠️ Popup bloqué, utilisation de redirect...');
        await _auth.signInWithRedirect(FacebookAuthProvider());
        return null;
      }
      rethrow;
    }
  }

  Future<UserCredential?> _signInWithFacebookMobile() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
        loginBehavior: LoginBehavior.nativeOnly,
      );

      if (result.status == LoginStatus.success) {
        final AccessToken? accessToken = result.accessToken;
        
        if (accessToken == null) {
          throw Exception('Token Facebook introuvable');
        }
        
        final OAuthCredential credential = FacebookAuthProvider.credential(
          accessToken.tokenString,
        );

        final userCredential = await _auth.signInWithCredential(credential);
        
        final userData = await FacebookAuth.instance.getUserData(
          fields: "email,name,picture",
        );
        
        await _createOrUpdateUserProfile(
          userId: userCredential.user!.uid,
          email: userCredential.user!.email ?? userData['email'] ?? '',
          displayName: userCredential.user!.displayName ?? userData['name'] ?? 'Utilisateur',
          photoURL: userCredential.user!.photoURL ?? userData['picture']?['data']?['url'],
          provider: 'facebook',
        );
        
        debugPrint('✅ Connexion Facebook Mobile réussie: ${userCredential.user!.email}');
        return userCredential;
        
      } else if (result.status == LoginStatus.cancelled) {
        debugPrint('🔴 Utilisateur a annulé Facebook Sign-In');
        return null;
      } else {
        throw Exception('Erreur Facebook: ${result.message}');
      }
    } catch (e) {
      debugPrint('🔴 Erreur Facebook Sign-In Mobile: $e');
      rethrow;
    }
  }

  // ========== CONNEXION APPLE ==========
  Future<UserCredential?> signInWithApple() async {
    try {
      debugPrint('🔵 Tentative connexion Apple...');
      
      if (!kIsWeb && !Platform.isIOS && !Platform.isMacOS) {
        throw Exception('Sign in with Apple n\'est disponible que sur iOS/macOS/web');
      }

      if (kIsWeb) {
        return await _signInWithAppleWeb();
      } else {
        return await _signInWithAppleMobile();
      }
      
    } catch (e) {
      debugPrint('🔴 Erreur Apple Sign In: $e');
      rethrow;
    }
  }

  Future<UserCredential?> _signInWithAppleWeb() async {
    try {
      final OAuthProvider oauthProvider = OAuthProvider("apple.com");
      oauthProvider.addScope("email");
      oauthProvider.addScope("name");
      
      final userCredential = await _auth.signInWithPopup(oauthProvider);
      
      if (userCredential.user != null) {
        await _createOrUpdateUserProfile(
          userId: userCredential.user!.uid,
          email: userCredential.user!.email ?? '',
          displayName: userCredential.user!.displayName ?? 'Utilisateur Apple',
          photoURL: null,
          provider: 'apple',
        );
      }
      
      debugPrint('✅ Connexion Apple Web réussie');
      return userCredential;
      
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-blocked') {
        debugPrint('⚠️ Popup bloqué, utilisation de redirect...');
        await _auth.signInWithRedirect(OAuthProvider("apple.com"));
        return null;
      }
      rethrow;
    }
  }

  Future<UserCredential?> _signInWithAppleMobile() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        webAuthenticationOptions: WebAuthenticationOptions(
          clientId: 'com.yourdomain.santeafrique.service',
          redirectUri: Uri.parse(
            'https://yourdomain.com/callbacks/sign_in_with_apple',
          ),
        ),
      );

      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final userCredential = await _auth.signInWithCredential(oauthCredential);
      
      final fullName = '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'.trim();
      
      await _createOrUpdateUserProfile(
        userId: userCredential.user!.uid,
        email: userCredential.user!.email ?? appleCredential.email ?? '',
        displayName: fullName.isNotEmpty ? fullName : 'Utilisateur Apple',
        photoURL: null,
        provider: 'apple',
      );
      
      debugPrint('✅ Connexion Apple Mobile réussie: ${userCredential.user!.email}');
      return userCredential;
    } catch (e) {
      debugPrint('🔴 Erreur Apple Sign-In Mobile: $e');
      rethrow;
    }
  }

  // ========== CRÉER/METTRE À JOUR LE PROFIL FIRESTORE ==========
  Future<void> _createOrUpdateUserProfile({
    required String userId,
    required String email,
    required String displayName,
    String? photoURL,
    required String provider,
  }) async {
    try {
      final userDoc = _firestore.collection('users').doc(userId);
      final userSnapshot = await userDoc.get();
      
      final now = FieldValue.serverTimestamp();
      
      if (!userSnapshot.exists) {
        await userDoc.set({
          'uid': userId,
          'email': email,
          'name': displayName,
          'photoURL': photoURL,
          'provider': provider,
          'role': 'patient',
          'createdAt': now,
          'updatedAt': now,
          'status': 'active',
          'isEmailVerified': true,
          'lastLogin': now,
        });
        debugPrint('✅ Profil Firestore créé pour $email');
      } else {
        await userDoc.update({
          'name': displayName,
          'photoURL': photoURL,
          'provider': provider,
          'updatedAt': now,
          'lastLogin': now,
        });
        debugPrint('✅ Profil Firestore mis à jour pour $email');
      }
    } catch (e) {
      debugPrint('⚠️ Erreur lors de la création du profil Firestore: $e');
    }
  }

  // ========== MÉTHODES UTILITAIRES ==========
  
  // ✅ Déconnexion simplifiée
  Future<void> signOut() async {
    try {
      // Déconnexion Google (sans vérifier isSignedIn qui n'existe pas partout)
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        debugPrint('⚠️ Google signOut: $e');
      }
      
      // Déconnexion Facebook
      try {
        await FacebookAuth.instance.logOut();
      } catch (e) {
        debugPrint('⚠️ Facebook logOut: $e');
      }
      
      // Déconnexion Firebase
      await _auth.signOut();
      
      debugPrint('✅ Déconnexion réussie');
    } catch (e) {
      debugPrint('🔴 Erreur lors de la déconnexion: $e');
      rethrow;
    }
  }
  
  // Obtenir l'utilisateur actuel
  User? get currentUser => _auth.currentUser;
  
  // Vérifier si connecté
  bool get isLoggedIn => _auth.currentUser != null;
  
  // Stream pour les changements d'authentification
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  // Obtenir les données utilisateur depuis Firestore
  Future<DocumentSnapshot> getUserData(String userId) async {
    return await _firestore.collection('users').doc(userId).get();
  }
  
  // Stream des données utilisateur
  Stream<DocumentSnapshot> getUserStream(String userId) {
    return _firestore.collection('users').doc(userId).snapshots();
  }
  
  // Méthode pour vérifier l'état après un redirect (pour web)
  Future<User?> getRedirectResult() async {
    if (!kIsWeb) return null;
    
    try {
      final userCredential = await _auth.getRedirectResult();
      if (userCredential.user != null) {
        final user = userCredential.user!;
        await _createOrUpdateUserProfile(
          userId: user.uid,
          email: user.email ?? '',
          displayName: user.displayName ?? 'Utilisateur',
          photoURL: user.photoURL,
          provider: userCredential.credential?.providerId ?? 'unknown',
        );
      }
      return userCredential.user;
    } catch (e) {
      debugPrint('🔴 Erreur lors de getRedirectResult: $e');
      return null;
    }
  }
}