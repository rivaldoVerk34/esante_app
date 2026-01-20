import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sante_afrique/core/models/user.dart';

// Provider pour l'utilisateur Firebase Auth
final firebaseUserProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// Provider pour l'utilisateur AppUser (avec données Firestore)
final appUserProvider = StreamProvider<AppUser?>((ref) async* {
  final authUserStream = ref.watch(firebaseUserProvider.stream);
  
  await for (final authUser in authUserStream) {
    if (authUser == null) {
      yield null;
      continue;
    }
    
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(authUser.uid)
          .get();
      
      if (userDoc.exists) {
        yield AppUser.fromFirestore(userDoc);
      } else {
        // Si le document n'existe pas, créez-le
        yield await _createUserDocument(authUser);
      }
    } catch (e) {
      print('Error loading user: $e');
      yield null;
    }
  }
});

// Fonction pour créer un document utilisateur s'il n'existe pas
Future<AppUser> _createUserDocument(User firebaseUser) async {
  final userData = {
    'email': firebaseUser.email ?? '',
    'fullName': firebaseUser.displayName,
    'role': 'patient', // Rôle par défaut
    'phoneNumber': firebaseUser.phoneNumber,
    'profileImage': firebaseUser.photoURL,
    'createdAt': Timestamp.now(),
    'isActive': true,
    'metadata': {
      'createdVia': 'auto',
      'lastLogin': Timestamp.now(),
    }
  };
  
  await FirebaseFirestore.instance
      .collection('users')
      .doc(firebaseUser.uid)
      .set(userData);
  
  return AppUser(
    uid: firebaseUser.uid,
    email: firebaseUser.email ?? '',
    fullName: firebaseUser.displayName,
    role: UserRole.patient,
    phoneNumber: firebaseUser.phoneNumber,
    profileImage: firebaseUser.photoURL,
    metadata: {'createdVia': 'auto'},
    createdAt: DateTime.now(),
    isActive: true,
  );
}

// Provider pour vérifier si l'utilisateur est authentifié
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(firebaseUserProvider);
  return authState.maybeWhen(
    data: (user) => user != null,
    orElse: () => false,
  );
});