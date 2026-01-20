import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static late FirebaseMessaging _firebaseMessaging;
  static late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  // Notification channel Android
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

  Future<void> initialize() async {
    await _setupFirebase();
    await _setupLocalNotifications();
    await _configureMessageHandling();

    final token = await _firebaseMessaging.getToken();
    print('FCM Token: $token');
    _saveDeviceToken(token);
  }

  Future<void> _setupFirebase() async {
    await Firebase.initializeApp();
    _firebaseMessaging = FirebaseMessaging.instance;

    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _setupLocalNotifications() async {
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings =
        InitializationSettings(android: androidInit, iOS: iosInit);

    await _flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  Future<void> _configureMessageHandling() async {
    FirebaseMessaging.onMessage.listen(_showNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) _handleMessage(initialMessage);
  }

  Future<void> _saveDeviceToken(String? token) async {
    if (token == null || token.isEmpty) return;
    print('📱 Token FCM enregistré: $token');
    // TODO: envoyer au backend
  }

  static void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      print('🔔 Notification tapée, payload: $payload');
      _handleNotificationPayload(payload);
    }
  }

  static void _handleNotificationPayload(String payload) {
    print('📦 Traitement payload: $payload');
    // TODO: parser et naviguer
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
      ticker: 'ticker',
      playSound: true,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 500, 1000, 500]),
      colorized: true,
      color: const Color(0xFF0A7E8B),
      largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
      badgeNumber: 1,
    );

    final platformDetails =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    final payload = _createPayload(type, data);

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformDetails,
      payload: payload,
    );

    print('📤 Notification affichée: $title');
  }

  String _createPayload(String type, Map<String, dynamic>? data) {
    final dataStr = data?.map((k, v) => MapEntry(k, v.toString())).toString() ?? '';
    return 'type:$type|data:$dataStr';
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
    print('🔍 Notification type: $type');
    // TODO: navigation selon type
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  // -------------------------------------------
  // MÉTHODES SPÉCIFIQUES DE NOTIFICATIONS
  // -------------------------------------------

  Future<void> notifyNewAppointment({
    required String appointmentId,
    required String patientName,
    required String doctorName,
    required DateTime appointmentTime,
  }) async {
    await showLocalNotification(
      title: '📅 Nouveau rendez-vous',
      body: '$patientName avec $doctorName à ${_formatTime(appointmentTime)}',
      type: appointmentType,
      data: {
        'appointment_id': appointmentId,
        'patient_name': patientName,
        'doctor_name': doctorName,
        'time': appointmentTime.toIso8601String(),
        'action': 'view_appointment',
      },
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
    );
  }

  Future<void> notifyConsultationRequest({
    required String consultationId,
    required String patientName,
  }) async {
    await showLocalNotification(
      title: '📞 Demande de consultation',
      body: '$patientName demande une téléconsultation',
      type: consultationType,
      data: {
        'consultation_id': consultationId,
        'patient_name': patientName,
        'action': 'accept_consultation',
      },
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
    );
  }

  Future<void> notifyLabResultsReady({
    required String resultId,
    required String patientName,
    required String testType,
  }) async {
    await showLocalNotification(
      title: '🔬 Résultats disponibles',
      body: '$testType pour $patientName est prêt',
      type: labResultType,
      data: {
        'result_id': resultId,
        'patient_name': patientName,
        'test_type': testType,
        'action': 'view_results',
      },
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
    );
  }

  Future<void> notifyEmergencyAlert({
    required String patientName,
    required String condition,
    required String location,
  }) async {
    await showLocalNotification(
      title: '🚨 URGENCE MÉDICALE',
      body: '$patientName - $condition à $location',
      type: emergencyType,
      data: {
        'patient_name': patientName,
        'condition': condition,
        'location': location,
        'timestamp': DateTime.now().toIso8601String(),
        'action': 'emergency_response',
      },
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
    );
  }

  Future<void> notifyPrescriptionReady({
    required String prescriptionId,
    required String patientName,
  }) async {
    await showLocalNotification(
      title: '💊 Ordonnance prête',
      body: 'Ordonnance pour $patientName est disponible',
      type: prescriptionType,
      data: {
        'prescription_id': prescriptionId,
        'patient_name': patientName,
        'action': 'view_prescription',
      },
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
    );
  }

  // -------------------------------------------
  // AUTRES MÉTHODES UTILES
  // -------------------------------------------

  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
  }

  Future<void> clearAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> testNotification() async {
    await showLocalNotification(
      title: 'Test de notification',
      body: 'Ceci est un test',
      type: 'test',
      data: {'test': 'true'},
    );
  }

  // GETTERS
  static FirebaseMessaging get firebaseMessaging => _firebaseMessaging;
  static FlutterLocalNotificationsPlugin get localNotifications =>
      _flutterLocalNotificationsPlugin;
}
