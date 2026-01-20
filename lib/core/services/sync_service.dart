import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class SyncService {
  final Connectivity _connectivity; // Gardez-le, il est utilisé dans hasInternetConnection()

  SyncService()
      : _connectivity = Connectivity() {
    // Initialiser SyncDatabase
  }

  // Vérifier la connexion (UTILISE _connectivity ici)
  Future<bool> hasInternetConnection() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  // ... [le reste de votre code] ...
}