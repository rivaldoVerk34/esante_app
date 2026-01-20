import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'dart:io' show Platform;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static late FirebaseMessaging _firebaseMessaging;
  static late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  // Canal de notifications Android
  static final AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'sante_afrique_channel',
    'Santé Afrique Notifications',
    description: 'Notifications de l\'application Santé Afrique',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  // Types de notifications
  static const String appointmentType = 'appointment';
  static const String consultationType = 'consultation';
  static const String prescriptionType = 'prescription';
  static const String labResultType = 'lab_result';
  static const String emergencyType = 'emergency';

  // Callback pour gérer les notifications tapées
  static Function(Map<String, dynamic>)? _onNotificationTapped;

  Future<void> initialize({
    Function(Map<String, dynamic>)? onNotificationTapped,
  }) async {
    try {
      _onNotificationTapped = onNotificationTapped;
      
      await _setupFirebase();
      await _setupLocalNotifications();
      await _configureMessageHandling();

      final token = await _firebaseMessaging.getToken();
      print('FCM Token: $token');
      await _saveDeviceToken(token);

      print('✅ NotificationService initialisé avec succès');
    } catch (e) {
      print('❌ Erreur initialisation NotificationService: $e');
      rethrow;
    }
  }

  Future<void> _setupFirebase() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      print('Firebase déjà initialisé ou erreur: $e');
    }

    _firebaseMessaging = FirebaseMessaging.instance;

    // Permissions iOS
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _setupLocalNotifications() async {
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      // Note: onDidReceiveLocalNotification a été supprimé dans les versions récentes
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: _onNotificationTap,
    );

    // Créer canal Android
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  Future<void> _configureMessageHandling() async {
    FirebaseMessaging.onMessage.listen(_showNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }
  }

  Future<void> _saveDeviceToken(String? token) async {
    if (token == null || token.isEmpty) return;
    
    // Ici, vous devriez envoyer le token à votre backend
    // Exemple:
    // await ApiService().registerDeviceToken(token);
    
    print('📱 Token FCM enregistré: $token');
  }

  static void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      print('🔔 Notification tapée, payload: $payload');
      _handleNotificationPayload(payload);
    }
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    required String type,
    Map<String, dynamic>? data,
    int id = 0,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('notification_sound'),
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 500, 1000, 500]),
      colorized: true,
      color: const Color(0xFF0A7E8B),
      largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      styleInformation: BigTextStyleInformation(body),
    );

    final iosDetails = DarwinNotificationDetails(
  presentAlert: true,
  presentBadge: true,
  presentSound: true,
  // Assign a String value for the sound name or use 'default'
  sound: 'default',
  badgeNumber: 1,
  subtitle: type,
  threadIdentifier: 'sante-afrique-notifications',
);

    final platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final payload = _createPayload(type, data);

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformDetails,
      payload: payload,
    );
  }

  Future<void> _showNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification != null) {
      await showLocalNotification(
        title: notification.title ?? 'Santé Afrique',
        body: notification.body ?? 'Nouvelle notification',
        type: data['type'] ?? 'general',
        data: data,
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      );
    }
  }

  Future<void> _onMessageOpenedApp(RemoteMessage message) async {
    _handleMessage(message);
  }

  void _handleMessage(RemoteMessage message) {
    final data = message.data;
    final type = data['type'] ?? 'general';
    
    // Appeler le callback si défini
    if (_onNotificationTapped != null) {
      _onNotificationTapped!({'type': type, ...data});
    } else {
      _handleNotificationType(type, data);
    }
  }

  static void _handleNotificationPayload(String payload) {
    print('📦 Traitement payload: $payload');
    
    // Parser le payload
    try {
      final parts = payload.split('|');
      String type = 'general';
      String dataStr = '';
      
      for (final part in parts) {
        if (part.startsWith('type:')) {
          type = part.substring(5);
        } else if (part.startsWith('data:')) {
          dataStr = part.substring(5);
        }
      }
      
      final data = dataStr.isNotEmpty ? {'raw_data': dataStr} : {};
      
      print('📋 Notification parsée - Type: $type, Data: $data');
      
      // Ici, vous pouvez appeler le callback si disponible
      // ou gérer la navigation
      
    } catch (e) {
      print('❌ Erreur parsing payload: $e');
    }
  }

  String _createPayload(String type, Map<String, dynamic>? data) {
    final dataStr = data?.toString() ?? "";
    return 'type:$type|data:$dataStr';
  }

  void _handleNotificationType(String type, Map<String, dynamic> data) {
    print('🔍 Notification de type: $type, données: $data');
    
    // Gérer la navigation en fonction du type
    switch (type) {
      case appointmentType:
        print('📅 Rendez-vous: ${data['id']}');
        break;
      case consultationType:
        print('👨‍⚕️ Consultation: ${data['id']}');
        break;
      case prescriptionType:
        print('💊 Prescription: ${data['id']}');
        break;
      case labResultType:
        print('🧪 Résultat labo: ${data['id']}');
        break;
      case emergencyType:
        print('🚨 Urgence: ${data['message']}');
        break;
      default:
        print('📢 Notification générale');
    }
  }

  // Méthode pour mettre à jour le badge - Utilise flutter_app_badger
  Future<void> setBadgeCount(int count) async {
    try {
      if (Platform.isIOS || Platform.isAndroid) {
        await FlutterAppBadger.updateBadgeCount(count);
        print('✅ Badge mis à jour: $count');
      }
    } catch (e) {
      print('❌ Erreur mise à jour badge: $e');
    }
  }

  // Réinitialiser le badge
  Future<void> clearBadge() async {
    await setBadgeCount(0);
  }

  // Effacer toutes les notifications
  Future<void> clearAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  // Test notification
  Future<void> testNotification() async {
    await showLocalNotification(
      title: 'Test Notification',
      body: 'Ceci est un test de notification locale',
      type: 'test',
      data: {
        'timestamp': DateTime.now().toString(),
        'test_id': '12345',
        'action': 'open_home'
      },
    );
  }

  // Méthode pour s'abonner à des topics
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      print('✅ Abonné au topic: $topic');
    } catch (e) {
      print('❌ Erreur abonnement topic $topic: $e');
    }
  }

  // Méthode pour se désabonner d'un topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      print('✅ Désabonné du topic: $topic');
    } catch (e) {
      print('❌ Erreur désabonnement topic $topic: $e');
    }
  }

  // Vérifier les permissions
  Future<bool> checkNotificationPermission() async {
    final settings = await _firebaseMessaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  // Demander les permissions (si refusées précédemment)
  Future<void> requestPermission() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
  }

  // Obtenir le token de notification
  Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }

  // Écouter les changements de token
  Stream<String?> get onTokenRefresh {
    return _firebaseMessaging.onTokenRefresh;
  }

  // Getters
  FirebaseMessaging get firebaseMessaging => _firebaseMessaging;
  FlutterLocalNotificationsPlugin get localNotifications => _flutterLocalNotificationsPlugin;
}