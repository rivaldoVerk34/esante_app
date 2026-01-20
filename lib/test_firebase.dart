import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    // Utilise la configuration Firebase de ton projet
    options: const FirebaseOptions(
      apiKey: "AIzaSyDdhDFrYfXQQxOvIO8fvu2iZrwcxkQjofY",
      authDomain: "santeafrique-74afa.firebaseapp.com",
      projectId: "santeafrique-74afa",
      storageBucket: "santeafrique-74afa.appspot.com",
      messagingSenderId: "493397070258",
      appId: "1:493397070258:web:1dfe382d761896395794ab",
      measurementId: "G-XSH8D21F29",
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Test Firebase - Santé Afrique',
      debugShowCheckedModeBanner: false,
      home: const TestFirebasePage(),
    );
  }
}

class TestFirebasePage extends StatefulWidget {
  const TestFirebasePage({super.key});

  @override
  State<TestFirebasePage> createState() => _TestFirebasePageState();
}

class _TestFirebasePageState extends State<TestFirebasePage> {
  String _authStatus = 'Non connecté';
  String _firestoreStatus = 'Pas encore testé';
  String _fcmToken = 'Token non récupéré';

  @override
  void initState() {
    super.initState();
    _testFirebase();
  }

  Future<void> _testFirebase() async {
    // 1️⃣ Authentification anonyme
    try {
      UserCredential user = await FirebaseAuth.instance.signInAnonymously();
      setState(() {
        _authStatus = 'Connecté anonymement avec UID: ${user.user!.uid}';
      });
      print(_authStatus);
    } catch (e) {
      setState(() {
        _authStatus = 'Erreur Auth: $e';
      });
      print(_authStatus);
    }

    // 2️⃣ Firestore - écrire et lire
    try {
      CollectionReference testCollection =
          FirebaseFirestore.instance.collection('test_app');
      await testCollection.doc('demo').set({
        'timestamp': DateTime.now(),
        'message': 'Test Firestore depuis Flutter'
      });

      DocumentSnapshot snapshot = await testCollection.doc('demo').get();
      setState(() {
        _firestoreStatus = 'Firestore OK: ${snapshot['message']}';
      });
      print(_firestoreStatus);
    } catch (e) {
      setState(() {
        _firestoreStatus = 'Erreur Firestore: $e';
      });
      print(_firestoreStatus);
    }

    // 3️⃣ Firebase Messaging - récupérer le token
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      setState(() {
        _fcmToken = token ?? 'Token non disponible';
      });
      print('FCM Token: $_fcmToken');
    } catch (e) {
      setState(() {
        _fcmToken = 'Erreur FCM: $e';
      });
      print(_fcmToken);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Firebase - Santé Afrique'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🔑 Auth: $_authStatus'),
            const SizedBox(height: 16),
            Text('📊 Firestore: $_firestoreStatus'),
            const SizedBox(height: 16),
            Text('📱 FCM Token: $_fcmToken'),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _testFirebase,
              child: const Text('Re-tester Firebase'),
            ),
          ],
        ),
      ),
    );
  }
}
