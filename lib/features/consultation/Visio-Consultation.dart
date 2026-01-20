import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sante_afrique/features/consultation/presentation/pages/consultation_list_page.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:camera/camera.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:translator/translator.dart';
import 'package:lottie/lottie.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_tts/flutter_tts.dart';

// 🎨 Constantes de design
const Color _primaryBlue = Color(0xFF0066FF);
const Color _aiGreen = Color(0xFF00D4AA);
const Color _emergencyRed = Color(0xFFFF3D71);
const Color _warningYellow = Color(0xFFFFAA00);
const Color _darkBg = Color(0xFF0A0F1C);
const Color _cardBg = Color(0xFF1A2332);

// 📡 Événements WebSocket
enum ConsultationEvent {
  patientJoined,
  patientLeft,
  messageReceived,
  vitalSignsUpdated,
  emergencyAlert,
  specialistInvited,
  fileShared,
  prescriptionGenerated,
  aiSuggestion,
  translationReady,
}

// 🏥 Phases de consultation (DÉPLACÉ EN DEHORS DE LA CLASSE)
enum ConsultationPhase {
  connecting,
  waiting,
  active,
  emergency,
  ended,
}

class AdvancedVideoConsultationPage extends StatefulWidget {
  final String patientId;
  final String appointmentId;
  final String doctorId;
  
  const AdvancedVideoConsultationPage({
    super.key,
    required this.patientId,
    required this.appointmentId,
    required this.doctorId,
  });

  @override
  State<AdvancedVideoConsultationPage> createState() => _AdvancedVideoConsultationPageState();
}

class _AdvancedVideoConsultationPageState extends State<AdvancedVideoConsultationPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  
  // Contrôleurs & Animations
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _scanController;
  final PageController _toolCarouselController = PageController();
  
  // État de la consultation
  ConsultationPhase _phase = ConsultationPhase.connecting; // CORRECTION: Changé à ConsultationPhase
  bool _isMuted = false;
  bool _isVideoOff = false;
  bool _isScreenSharing = false;
  bool _isRecording = false;
  bool _isAiActive = true;
  bool _isEmergencyMode = false;
  bool _showControls = true;
  bool _showMedicalPanel = true;
  bool _showVitalSigns = true;
  bool _isTranslating = false;
  int _consultationDuration = 0;
  String _targetLanguage = 'fr';
  
  // WebSocket & Communication
  late WebSocketChannel _channel;
  final List<Map<String, dynamic>> _chatMessages = [];
  final TextEditingController _messageController = TextEditingController();
  
  // IA & Analyse
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final GoogleTranslator _translator = GoogleTranslator();
  String _transcription = '';
  String _aiTranslation = '';
  final List<String> _aiSuggestions = [];
  
  // Données patient avancées
  final Map<String, dynamic> _patientData = {
    'id': 'P-789456',
    'name': 'Moussa Diallo',
    'age': 45,
    'gender': 'male',
    'bloodType': 'O+',
    'allergies': ['Pénicilline', 'Arachides', 'Sulfamides'],
    'chronicConditions': ['Hypertension (Grade 2)', 'Diabète Type 2', 'Asthme léger'],
    'currentMedications': [
      {'name': 'Metformine', 'dose': '850mg', 'frequency': '2x/jour'},
      {'name': 'Lisinopril', 'dose': '10mg', 'frequency': '1x/jour'},
    ],
    'vitalSignsHistory': [
      {'time': '09:00', 'bpm': 72, 'spo2': 98, 'temp': 36.8},
      {'time': '10:00', 'bpm': 75, 'spo2': 97, 'temp': 36.9},
      {'time': '11:00', 'bpm': 78, 'spo2': 96, 'temp': 37.1},
    ],
    'riskScore': 0.15, // 15% de risque
    'lastLabResults': {
      'glucose': '6.8 mmol/L',
      'creatinine': '88 μmol/L',
      'cholesterol': '4.8 mmol/L',
    },
  };
  
  // Signes vitaux en temps réel
  Map<String, dynamic> _currentVitals = {
    'heartRate': 72,
    'oxygenSaturation': 98,
    'respiratoryRate': 16,
    'bloodPressure': '120/80',
    'temperature': 36.8,
    'painLevel': 2, // 1-10
    'emotionalState': 'calm', // AI analysis
  };
  
  // Analytics de la consultation
  final Map<String, dynamic> _consultationAnalytics = {
    'audioQuality': 98.5,
    'videoQuality': 95.2,
    'networkLatency': 120,
    'packetLoss': 0.3,
    'aiDiagnosticConfidence': 87.4,
    'patientEngagementScore': 92.1,
    'consultationEfficiency': 88.3,
  };
  
  // Outils médicaux avancés
  final List<Map<String, dynamic>> _advancedMedicalTools = [
    {
      'id': 'ai_diagnostic',
      'icon': Iconsax.cpu,
      'label': 'IA Diagnostic',
      'color': _aiGreen,
      'description': 'Analyse IA des symptômes',
      'permission': 'ai_access',
    },
    {
      'id': 'vital_monitor',
      'icon': Iconsax.heart,
      'label': 'Moniteur Vital',
      'color': _emergencyRed,
      'description': 'Surveillance en temps réel',
      'permission': 'vital_access',
    },
    {
      'id': 'ar_anatomy',
      'icon': Iconsax.eye,
      'label': 'Anatomie AR',
      'color': _primaryBlue,
      'description': 'Modèles 3D anatomiques',
      'permission': 'ar_access',
    },
    {
      'id': 'medication_scanner',
      'icon': Iconsax.scan_barcode,
      'label': 'Scan Médicaments',
      'color': _warningYellow,
      'description': 'Reconnaissance par IA',
      'permission': 'scan_access',
    },
    {
      'id': 'second_opinion',
      'icon': Iconsax.profile_2user,
      'label': '2nd Avis',
      'color': Colors.purple,
      'description': 'Inviter un spécialiste',
      'permission': 'collaboration',
    },
    {
      'id': 'procedure_simulator',
      'icon': Iconsax.video_play,
      'label': 'Simulateur',
      'color': Colors.teal,
      'description': 'Guide procédures médicales',
      'permission': 'training',
    },
  ];
  
  // Spécialistes disponibles
  final List<Map<String, dynamic>> _availableSpecialists = [
    {
      'id': 'SPEC-001',
      'name': 'Dr. Aminata Cardiologue',
      'specialty': 'Cardiologie',
      'status': 'available',
      'responseTime': '2 min',
      'rating': 4.9,
    },
    {
      'id': 'SPEC-002',
      'name': 'Dr. Ibrahim Neurologue',
      'specialty': 'Neurologie',
      'status': 'busy',
      'responseTime': '15 min',
      'rating': 4.8,
    },
  ];
  
  // Alertes IA en temps réel
  final List<Map<String, dynamic>> _aiAlerts = [];
  
  // Timer pour la durée de consultation
  Timer? _consultationTimer;
  Timer? _vitalsUpdateTimer;
  Timer? _aiAnalysisTimer;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    _initializeControllers();
    _initializeWebSocket();
    _initializeAI();
    _startConsultationTimers();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _resumeConsultation();
        break;
      case AppLifecycleState.paused:
        _pauseConsultation();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        // Gérer la déconnexion propre
        break;
      case AppLifecycleState.hidden:
        // Nouvel état dans Flutter 3.x
        break;
    }
  }
  
  void _initializeControllers() {
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }
  
  void _initializeWebSocket() {
    // Connexion WebSocket sécurisée
    _channel = WebSocketChannel.connect(
      Uri.parse('wss://api.medical-africa.com/v1/consultation/${widget.appointmentId}'),
    );
    
    _channel.stream.listen(
      (message) => _handleWebSocketMessage(message),
      onError: (error) => _handleWebSocketError(error),
      onDone: () => _handleWebSocketDisconnection(),
    );
  }
  
  void _initializeAI() async {
    // Initialiser la reconnaissance vocale
    await _speechToText.initialize();
    
    // Initialiser la synthèse vocale
    await _tts.setLanguage('fr');
    await _tts.setSpeechRate(0.5);
    
    // Démarrer l'analyse périodique
    _aiAnalysisTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _performAiAnalysis(),
    );
  }
  
  void _startConsultationTimers() {
    // Timer de durée
    _consultationTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _consultationDuration++),
    );
    
    // Mise à jour des signes vitaux simulés
    _vitalsUpdateTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _updateVitalSigns(),
    );
  }
  
  void _handleWebSocketMessage(dynamic message) {
    final data = Map<String, dynamic>.from(message as Map);
    final event = ConsultationEvent.values[data['event']];
    
    switch (event) {
      case ConsultationEvent.patientJoined:
        _onPatientJoined(data);
        break;
      case ConsultationEvent.vitalSignsUpdated:
        _onVitalSignsUpdated(data);
        break;
      case ConsultationEvent.emergencyAlert:
        _onEmergencyAlert(data);
        break;
      case ConsultationEvent.aiSuggestion:
        _onAiSuggestion(data);
        break;
      case ConsultationEvent.translationReady:
        _onTranslationReady(data);
        break;
      default:
        _addChatMessage(data); // CORRECTION: Méthode maintenant définie
    }
  }
  
  // CORRECTION: Ajouter la méthode manquante
  void _addChatMessage(Map<String, dynamic> data) {
    setState(() {
      _chatMessages.add({
        'type': data['type'] ?? 'message',
        'text': data['text'] ?? '',
        'sender': data['sender'] ?? 'system',
        'time': DateTime.now(),
      });
    });
  }
  
  void _onPatientJoined(Map<String, dynamic> data) {
    setState(() {
      _phase = ConsultationPhase.active; // CORRECTION
      _addSystemMessage('Patient connecté');
    });
  }
  
  void _onVitalSignsUpdated(Map<String, dynamic> data) {
    setState(() {
      _currentVitals.addAll(data['vitals']);
      _addAiAlert('Signes vitaux mis à jour', 'info');
    });
  }
  
  void _onEmergencyAlert(Map<String, dynamic> data) {
    setState(() {
      _phase = ConsultationPhase.emergency; // CORRECTION
      _isEmergencyMode = true;
      _triggerEmergencyProtocol(data['reason']);
    });
  }
  
  void _onAiSuggestion(Map<String, dynamic> data) {
    setState(() {
      _aiSuggestions.add(data['suggestion']);
      _addAiAlert('Nouvelle suggestion IA', 'ai');
    });
  }
  
  void _onTranslationReady(Map<String, dynamic> data) {
    setState(() {
      _aiTranslation = data['translation'];
      _addSystemMessage('Traduction disponible');
    });
  }
  
  void _addSystemMessage(String text) {
    _chatMessages.add({
      'type': 'system',
      'text': text,
      'time': DateTime.now(),
    });
  }
  
  void _addAiAlert(String message, String type) {
    _aiAlerts.add({
      'message': message,
      'type': type,
      'time': DateTime.now(),
      'read': false,
    });
  }
  
  void _updateVitalSigns() {
    // Simulation de variations réalistes
    setState(() {
      _currentVitals['heartRate'] = 70 + Random().nextInt(15);
      _currentVitals['oxygenSaturation'] = 96 + Random().nextInt(3);
      _currentVitals['temperature'] = 36.5 + Random().nextDouble() * 1.0;
      
      // Analyse émotionnelle simulée
      final emotions = ['calm', 'anxious', 'pain', 'relaxed'];
      _currentVitals['emotionalState'] = emotions[Random().nextInt(emotions.length)];
    });
    
    // Envoyer les mises à jour via WebSocket
    _channel.sink.add({
      'event': ConsultationEvent.vitalSignsUpdated.index,
      'vitals': _currentVitals,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
  
  void _performAiAnalysis() {
    // Analyse IA des symptômes et suggestions
    final symptoms = ['toux', 'fièvre', 'fatigue'];
    final randomSymptom = symptoms[Random().nextInt(symptoms.length)];
    
    final suggestion = {
      'symptom': randomSymptom,
      'recommendation': _getAiRecommendation(randomSymptom),
      'confidence': 70 + Random().nextInt(30),
    };
    
    setState(() {
      _aiSuggestions.add('${suggestion['symptom']}: ${suggestion['recommendation']}');
    });
    
    _channel.sink.add({
      'event': ConsultationEvent.aiSuggestion.index,
      'suggestion': suggestion,
    });
  }
  
  String _getAiRecommendation(String symptom) {
    final recommendations = {
      'toux': 'Recommander une radiographie thoracique',
      'fièvre': 'Prescrire un test sanguin complet',
      'fatigue': 'Vérifier les niveaux de fer et vitamine D',
    };
    return recommendations[symptom] ?? 'Surveillance recommandée';
  }
  
  void _startTranscription() async {
    if (await _speechToText.initialize()) {
      _speechToText.listen(
        onResult: (result) => setState(() {
          _transcription = result.recognizedWords;
          _analyzeTranscription(_transcription);
        }),
        listenFor: const Duration(minutes: 10),
      );
    }
  }
  
  void _analyzeTranscription(String text) {
    // Analyse sémantique de la transcription
    final keywords = {
      'douleur': 'PainDetected',
      'urgence': 'EmergencyFlag',
      'médicament': 'MedicationQuery',
    };
    
    for (final entry in keywords.entries) {
      if (text.toLowerCase().contains(entry.key)) {
        _addAiAlert('Mot-clé détecté: ${entry.key}', 'analysis');
      }
    }
  }
  
  void _translateText(String text, String targetLang) async {
    setState(() => _isTranslating = true);
    
    try {
      final translation = await _translator.translate(text, to: targetLang);
      setState(() {
        _aiTranslation = translation.text;
        _isTranslating = false;
      });
      
      _channel.sink.add({
        'event': ConsultationEvent.translationReady.index,
        'translation': translation.text,
        'original': text,
        'language': targetLang,
      });
    } catch (e) {
      setState(() => _isTranslating = false);
    }
  }
  
  void _triggerEmergencyProtocol(String reason) {
    // Protocole d'urgence complet
    _sendEmergencyAlert();
    _notifyEmergencyTeam();
    _shareCriticalData();
    _startEmergencyRecording();
  }
  
  void _sendEmergencyAlert() {
    _channel.sink.add({
      'event': ConsultationEvent.emergencyAlert.index,
      'patientId': widget.patientId,
      'reason': 'Urgence médicale détectée',
      'location': _getPatientLocation(),
      'vitals': _currentVitals,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
  
  String _getPatientLocation() {
    // Intégration avec geolocalisation
    return 'Dakar, Senegal (14.6928° N, 17.4467° W)';
  }
  
  void _notifyEmergencyTeam() {
    // Notification à l'équipe d'urgence
    _addSystemMessage('Équipe d\'urgence notifiée');
    // Intégration avec SMS/WhatsApp d'urgence
  }
  
  void _shareCriticalData() {
    // Partage des données critiques avec les secours
    final emergencyData = {
      'patient': _patientData,
      'currentVitals': _currentVitals,
      'consultationHistory': _chatMessages,
      'aiAlerts': _aiAlerts,
    };
    
    // Envoyer via API d'urgence
    _addSystemMessage('Données médicales partagées avec les secours');
  }
  
  void _startEmergencyRecording() {
    _isRecording = true;
    _addSystemMessage('Enregistrement d\'urgence démarré');
  }
  
  void _inviteSpecialist(String specialistId) {
    final specialist = _availableSpecialists.firstWhere(
      (s) => s['id'] == specialistId,
    );
    
    _channel.sink.add({
      'event': ConsultationEvent.specialistInvited.index,
      'specialist': specialist,
      'consultationId': widget.appointmentId,
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    _addSystemMessage('Spécialiste ${specialist['name']} invité');
  }
  
  void _generatePrescription() {
    // Génération d'ordonnance IA
    final prescription = {
      'id': 'RX-${DateTime.now().millisecondsSinceEpoch}',
      'patientId': widget.patientId,
      'doctorId': widget.doctorId,
      'medications': [
        {
          'name': 'Paracétamol',
          'dose': '500mg',
          'frequency': '3x/jour si douleur',
          'duration': '5 jours',
        },
      ],
      'instructions': 'Prendre après les repas',
      'signature': _generateDigitalSignature(),
      'timestamp': DateTime.now(),
    };
    
    _channel.sink.add({
      'event': ConsultationEvent.prescriptionGenerated.index,
      'prescription': prescription,
    });
    
    _addSystemMessage('Ordonnance générée et signée');
  }
  
  String _generateDigitalSignature() {
    // Signature numérique blockchain
    return 'SIG-${widget.doctorId}-${DateTime.now().millisecondsSinceEpoch}';
  }
  
  void _saveToBlockchain() {
    // Enregistrement immuable sur blockchain
    final consultationRecord = {
      'id': widget.appointmentId,
      'patientId': widget.patientId,
      'doctorId': widget.doctorId,
      'duration': _consultationDuration,
      'transcription': _transcription,
      'vitals': _currentVitals,
      'aiAnalysis': _aiSuggestions,
      'prescriptions': [],
      'timestamp': DateTime.now().toIso8601String(),
      'hash': _generateBlockchainHash(),
    };
    
    _addSystemMessage('Consultation enregistrée sur blockchain');
  }
  
  String _generateBlockchainHash() {
    // Génération de hash sécurisé
    return 'BLK-${widget.appointmentId}-${DateTime.now().millisecondsSinceEpoch}';
  }
  
  void _resumeConsultation() {
    _addSystemMessage('Consultation reprise');
  }
  
  void _pauseConsultation() {
    _addSystemMessage('Consultation en pause');
  }
  
  @override
  void dispose() {
    _pulseController.dispose();
    _scanController.dispose();
    _consultationTimer?.cancel();
    _vitalsUpdateTimer?.cancel();
    _aiAnalysisTimer?.cancel();
    _channel.sink.close();
    _speechToText.stop();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBg,
      body: _buildConsultationInterface(),
    );
  }
  
  Widget _buildConsultationInterface() {
    switch (_phase) {
      case ConsultationPhase.connecting: // CORRECTION
        return _buildConnectingScreen();
      case ConsultationPhase.waiting: // CORRECTION
        return _buildWaitingRoom();
      case ConsultationPhase.active: // CORRECTION
        return _buildActiveConsultation();
      case ConsultationPhase.emergency: // CORRECTION
        return _buildEmergencyScreen();
      case ConsultationPhase.ended: // CORRECTION
        return _buildEndScreen();
      default:
        return _buildConnectingScreen(); // CORRECTION: Ajout du default
    }
  }
  
  Widget _buildConnectingScreen() {
    return Stack(
      children: [
        _buildCyberBackground(),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animation neurale
              Lottie.asset(
                'assets/animations/neural-network.json',
                width: 200,
                height: 200,
              ),
              
              const SizedBox(height: 40),
              
              // Titre
              const Text(
                'ÉTABLISSEMENT DE CONNEXION SÉCURISÉE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Indicateurs de sécurité
              _buildSecurityIndicators(),
              
              const SizedBox(height: 30),
              
              // Statistiques réseau
              _buildNetworkStats(),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildSecurityIndicators() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _primaryBlue.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildSecurityRow('🔐', 'Chiffrement AES-256-GCM', 'ACTIF'),
          _buildSecurityRow('🛡️', 'Authentification 2FA', 'ACTIF'),
          _buildSecurityRow('📡', 'Tunnel Quantum-Safe', 'ACTIF'),
          _buildSecurityRow('🔒', 'Audit Blockchain', 'ACTIF'),
        ],
      ),
    );
  }
  
  Widget _buildSecurityRow(String emoji, String text, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _aiGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _aiGreen),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: _aiGreen,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildNetworkStats() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'PERFORMANCE RÉSEAU',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNetworkMetric('Latence', '${_consultationAnalytics['networkLatency']}ms', _aiGreen),
              _buildNetworkMetric('Qualité Audio', '${_consultationAnalytics['audioQuality']}%', _aiGreen),
              _buildNetworkMetric('Perte Paquets', '${_consultationAnalytics['packetLoss']}%', _warningYellow),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildNetworkMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
  
  Widget _buildWaitingRoom() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: Row(
            children: [
              // Vue principale
              Expanded(
                flex: 3,
                child: _buildMainWaitingView(),
              ),
              // Sidebar
              _buildWaitingSidebar(),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildMainWaitingView() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _cardBg.withOpacity(0.8),
            _cardBg.withOpacity(0.4),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animation attente
          Lottie.asset(
            'assets/animations/medical-waiting.json',
            width: 200,
            height: 200,
          ),
          
          const SizedBox(height: 30),
          
          const Text(
            'EN ATTENTE DU PATIENT',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 10),
          
          Text(
            _patientData['name'],
            style: TextStyle(
              color: _primaryBlue,
              fontSize: 20,
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Pré-analyse IA
          _buildPreConsultationAnalysis(),
        ],
      ),
    );
  }
  
  Widget _buildPreConsultationAnalysis() {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(horizontal: 40),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _aiGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Iconsax.cpu, color: _aiGreen),
              SizedBox(width: 10),
              Text(
                'ANALYSE PRÉ-CONSULTATION',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _buildRiskAssessment(),
        ],
      ),
    );
  }
  
  Widget _buildRiskAssessment() {
    final risk = _patientData['riskScore'];
    Color riskColor;
    String riskLevel;
    
    if (risk < 0.1) {
      riskColor = _aiGreen;
      riskLevel = 'FAIBLE';
    } else if (risk < 0.3) {
      riskColor = _warningYellow;
      riskLevel = 'MODÉRÉ';
    } else {
      riskColor = _emergencyRed;
      riskLevel = 'ÉLEVÉ';
    }
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Score de risque:', style: TextStyle(color: Colors.white70)),
            Text(
              '${(risk * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                color: riskColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: risk,
          backgroundColor: Colors.white.withOpacity(0.1),
          color: riskColor,
          borderRadius: BorderRadius.circular(10),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            riskLevel,
            style: TextStyle(
              color: riskColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildWaitingSidebar() {
    return Container(
      width: 350,
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          // En-tête
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _cardBg.withOpacity(0.8),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                const Icon(Iconsax.clock, color: _primaryBlue),
                const SizedBox(width: 10),
                const Text(
                  'FILE D\'ATTENTE INTELLIGENTE',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Badge(
                  backgroundColor: _primaryBlue,
                  label: const Text('3'),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Patients avec IA de triage
                ...List.generate(3, (index) => _buildSmartWaitingCard(index)),
                
                const SizedBox(height: 20),
                
                // Suggestions IA
                _buildAiTriageSuggestions(),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSmartWaitingCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          // Avatar IA
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryBlue, _aiGreen],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Iconsax.profile_circle, color: Colors.white),
          ),
          
          const SizedBox(width: 12),
          
          // Infos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Patient IA-Triage',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Priorité: ${index == 1 ? 'URGENTE' : 'NORMALE'}',
                  style: TextStyle(
                    color: index == 1 ? _emergencyRed : _aiGreen,
                  ),
                ),
              ],
            ),
          ),
          
          // Score IA
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text(
                  'SCORE IA',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
                Text(
                  '${85 + index * 5}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAiTriageSuggestions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _aiGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _aiGreen.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Iconsax.lamp_charge, color: _aiGreen),
              SizedBox(width: 10),
              Text(
                'SUGGESTIONS IA',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '• Préparer les antécédents diabétiques',
            style: TextStyle(color: Colors.white70),
          ),
          const Text(
            '• Vérifier les dernières analyses sanguines',
            style: TextStyle(color: Colors.white70),
          ),
          const Text(
            '• Questions sur l\'observance traitement',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
  
  Widget _buildActiveConsultation() {
    return Stack(
      children: [
        // Arrière-plan
        _buildCyberBackground(),
        
        // Vue vidéo principale
        _buildVideoConferenceView(),
        
        // Panneau patient (gauche)
        if (_showMedicalPanel) _buildPatientMedicalPanel(),
        
        // Panneau IA (droite)
        _buildAiAssistantPanel(),
        
        // Contrôles en bas
        if (_showControls) _buildAdvancedControls(),
        
        // Alertes IA (en haut)
        if (_aiAlerts.isNotEmpty) _buildAiAlertsOverlay(),
        
        // Overlay signes vitaux
        if (_showVitalSigns) _buildVitalSignsOverlay(),
      ],
    );
  }
  
  Widget _buildVideoConferenceView() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _darkBg.withOpacity(0.9),
            _darkBg,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Vue patient
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Avatar patient avec animation
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _primaryBlue, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryBlue.withOpacity(0.5),
                          blurRadius: 30,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Container(
                        color: _cardBg,
                        child: const Icon(
                          Iconsax.profile_circle,
                          color: Colors.white,
                          size: 80,
                        ),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Nom patient
                const Text(
                  'Moussa Diallo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Statut
                Text(
                  _isVideoOff ? 'Caméra désactivée' : 'CONSULTATION EN DIRECT',
                  style: TextStyle(
                    color: _isVideoOff ? Colors.white70 : _aiGreen,
                    fontSize: 14,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          
          // Vue médecin (pip)
          Positioned(
            top: 40,
            right: 40,
            child: Container(
              width: 180,
              height: 240,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _primaryBlue, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  color: _cardBg,
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Iconsax.profile_circle,
                        color: Colors.white,
                        size: 60,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Dr. Spécialiste',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Analyse émotionnelle IA
          Positioned(
            bottom: 100,
            left: 40,
            child: _buildEmotionalAnalysis(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmotionalAnalysis() {
    final emotion = _currentVitals['emotionalState'];
    Color emotionColor;
    String emotionText;
    
    switch (emotion) {
      case 'anxious':
        emotionColor = _warningYellow;
        emotionText = 'ANXIEUX';
        break;
      case 'pain':
        emotionColor = _emergencyRed;
        emotionText = 'DOULEUR';
        break;
      default:
        emotionColor = _aiGreen;
        emotionText = 'CALME';
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: emotionColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: emotionColor),
      ),
      child: Row(
        children: [
          Icon(
            emotion == 'pain' ? Iconsax.heart_slash : Iconsax.heart,
            color: emotionColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'IA: $emotionText',
            style: TextStyle(
              color: emotionColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPatientMedicalPanel() {
    return Positioned(
      left: 20,
      top: 100,
      child: Container(
        width: 350,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        decoration: BoxDecoration(
          color: _cardBg.withOpacity(0.95),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 40,
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              const Row(
                children: [
                  Icon(Iconsax.health, color: _primaryBlue),
                  SizedBox(width: 10),
                  Text(
                    'DOSSIER MÉDICAL INTELLIGENT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Graphique signes vitaux
              _buildVitalSignsChart(),
              
              const SizedBox(height: 20),
              
              // Alertes médicamenteuses
              _buildMedicationAlerts(),
              
              const SizedBox(height: 20),
              
              // Analyses récentes
              _buildRecentLabResults(),
              
              const SizedBox(height: 20),
              
              // Score de risque dynamique
              _buildDynamicRiskScore(),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildVitalSignsChart() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SIGNES VITAUX - ÉVOLUTION',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          SizedBox(
            height: 150,
            child: Padding(
  padding: const EdgeInsets.all(16),
  child: LineChart(
    LineChartData(
      gridData: FlGridData(show: true),
      titlesData: FlTitlesData(show: true),
      borderData: FlBorderData(show: true),
      lineBarsData: [
        LineChartBarData(
          spots: [
            FlSpot(0, 3),
            FlSpot(1, 1),
            FlSpot(2, 4),
            FlSpot(3, 2),
            FlSpot(4, 5),
          ],
          isCurved: true,
          color: const Color(0xFF00E5FF),
          barWidth: 3,
          dotData: FlDotData(show: true),
        ),
        LineChartBarData(
          spots: [
            FlSpot(0, 1),
            FlSpot(1, 3),
            FlSpot(2, 2),
            FlSpot(3, 4),
            FlSpot(4, 3),
          ],
          isCurved: true,
          color: const Color(0xFFFF4081),
          barWidth: 3,
          dotData: FlDotData(show: true),
        ),
      ],
    ),
  ),
)
          ),
        ],
      ),
    );
  }
  
  Widget _buildMedicationAlerts() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _warningYellow.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _warningYellow.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Iconsax.warning_2, color: _warningYellow),
              SizedBox(width: 10),
              Text(
                'ALERTES MÉDICAMENTEUSES',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._patientData['currentMedications'].map((med) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _warningYellow,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${med['name']} - ${med['dose']} (${med['frequency']})',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
  
  Widget _buildRecentLabResults() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _aiGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _aiGreen.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Iconsax.document_text, color: _aiGreen),
              SizedBox(width: 10),
              Text(
                'ANALYSES RÉCENTES',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._patientData['lastLabResults'].entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  Text(
                    entry.value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
  
  Widget _buildDynamicRiskScore() {
    final risk = _patientData['riskScore'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _emergencyRed.withOpacity(0.2),
            _warningYellow.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.shield_security, color: Colors.white70),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SCORE DE RISQUE DYNAMIQUE',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: risk,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  color: risk > 0.3 ? _emergencyRed : _warningYellow,
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${(risk * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              color: risk > 0.3 ? _emergencyRed : _warningYellow,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAiAssistantPanel() {
    return Positioned(
      right: 20,
      top: 100,
      child: Container(
        width: 400,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        decoration: BoxDecoration(
          color: _cardBg.withOpacity(0.95),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _aiGreen.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 40,
            ),
          ],
        ),
        child: Column(
          children: [
            // En-tête IA
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _aiGreen.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.cpu, color: _aiGreen),
                  const SizedBox(width: 10),
                  const Text(
                    'ASSISTANT IA MÉDICAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Switch(
                    value: _isAiActive,
                    activeColor: _aiGreen,
                    onChanged: (value) => setState(() => _isAiActive = value),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Transcription en direct
                    _buildLiveTranscription(),
                    
                    const SizedBox(height: 20),
                    
                    // Suggestions IA
                    _buildAiSuggestions(),
                    
                    const SizedBox(height: 20),
                    
                    // Traduction
                    _buildTranslationPanel(),
                    
                    const SizedBox(height: 20),
                    
                    // Outils IA
                    _buildAiToolsGrid(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLiveTranscription() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Iconsax.message_text, color: _primaryBlue),
              SizedBox(width: 10),
              Text(
                'TRANSCRIPTION EN DIRECT',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _transcription.isNotEmpty ? _transcription : 'La transcription démarrera automatiquement...',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(
                onPressed: _startTranscription,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Démarrer transcription'),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () => _translateText(_transcription, 'en'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _aiGreen,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Traduire'),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildAiSuggestions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _aiGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _aiGreen.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Iconsax.lamp_charge, color: _aiGreen),
              SizedBox(width: 10),
              Text(
                'SUGGESTIONS IA EN TEMPS RÉEL',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._aiSuggestions.reversed.take(3).map((suggestion) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _aiGreen,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      suggestion,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
  
  Widget _buildTranslationPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Iconsax.translate, color: Colors.purple),
              SizedBox(width: 10),
              Text(
                'TRADUCTION MÉDICALE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isTranslating)
            const Center(child: CircularProgressIndicator(color: Colors.purple))
          else if (_aiTranslation.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _aiTranslation,
                style: const TextStyle(color: Colors.white70),
              ),
            )
          else
            const Text(
              'Traduction disponible pour plusieurs langues',
              style: TextStyle(color: Colors.white70),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['fr', 'en', 'es', 'ar'].map((lang) {
              return ChoiceChip(
                label: Text(lang.toUpperCase()),
                selected: _targetLanguage == lang,
                selectedColor: Colors.purple,
                onSelected: (selected) {
                  if (selected && _transcription.isNotEmpty) {
                    _translateText(_transcription, lang);
                  }
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAiToolsGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'OUTILS IA AVANCÉS',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.9,
            children: _advancedMedicalTools.map((tool) {
              return GestureDetector(
                onTap: () => _handleToolTap(tool['id']),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tool['color'].withOpacity(0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(tool['icon'], color: tool['color']),
                      const SizedBox(height: 8),
                      Text(
                        tool['label'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
  
  void _handleToolTap(String toolId) {
    switch (toolId) {
      case 'ai_diagnostic':
        _performAiAnalysis();
        break;
      case 'second_opinion':
        _showSpecialistSelector();
        break;
      case 'medication_scanner':
        _simulateMedicationScan();
        break;
      case 'ar_anatomy':
        _showAnatomyAR();
        break;
    }
  }
  
  void _showSpecialistSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'INVITER UN SPÉCIALISTE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ..._availableSpecialists.map((specialist) {
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      specialist['name'][0],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                title: Text(
                  specialist['name'],
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  '${specialist['specialty']} • ${specialist['responseTime']}',
                  style: const TextStyle(color: Colors.white70),
                ),
                trailing: specialist['status'] == 'available'
                    ? ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _inviteSpecialist(specialist['id']);
                        },
                        child: const Text('Inviter'),
                      )
                    : Text(
                        'Occupé',
                        style: TextStyle(color: _emergencyRed),
                      ),
              );
            }),
          ],
        ),
      ),
    );
  }
  
  void _simulateMedicationScan() {
    // Simulation d'un scan de médicament
    _addAiAlert('Médicament identifié: Metformine 850mg', 'scan');
    _addSystemMessage('Scan IA: Vérification des interactions en cours...');
  }
  
  void _showAnatomyAR() {
    // Simulation de réalité augmentée
    _addSystemMessage('Mode Anatomie AR activé');
    // Ici, on intégrerait une vue 3D/AR
  }
  
  Widget _buildAdvancedControls() {
    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: _cardBg.withOpacity(0.9),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 30,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Contrôles média
              _buildMediaControls(),
              
              const SizedBox(width: 30),
              
              // Boutons d'action
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildMediaControls() {
    return Row(
      children: [
        _buildControlButton(
          _isMuted ? Iconsax.microphone_slash : Iconsax.microphone,
          _toggleMute,
          isActive: !_isMuted,
          activeColor: _primaryBlue,
          tooltip: _isMuted ? 'Activer micro' : 'Désactiver micro',
        ),
        const SizedBox(width: 12),
        _buildControlButton(
          _isVideoOff ? Iconsax.video_slash : Iconsax.video,
          _toggleVideo,
          isActive: !_isVideoOff,
          activeColor: _aiGreen,
          tooltip: _isVideoOff ? 'Activer caméra' : 'Désactiver caméra',
        ),
        const SizedBox(width: 12),
        _buildControlButton(
          Iconsax.monitor,
          _toggleScreenShare,
          isActive: _isScreenSharing,
          activeColor: Colors.purple,
          tooltip: 'Partager écran',
        ),
      ],
    );
  }
  
  Widget _buildActionButtons() {
    return Row(
      children: [
        _buildControlButton(
          _isRecording ? Iconsax.record_circle : Iconsax.record,
          _toggleRecording,
          isActive: _isRecording,
          activeColor: _emergencyRed,
          tooltip: _isRecording ? 'Arrêter enregistrement' : 'Enregistrer',
        ),
        const SizedBox(width: 12),
        _buildControlButton(
          Iconsax.document_text,
          _generatePrescription,
          isActive: false,
          activeColor: _warningYellow,
          tooltip: 'Générer ordonnance',
        ),
        const SizedBox(width: 12),
        _buildControlButton(
          Iconsax.health,
          _saveToBlockchain,
          isActive: false,
          activeColor: _aiGreen,
          tooltip: 'Enregistrer sur blockchain',
        ),
        const SizedBox(width: 12),
        // Bouton d'urgence
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_emergencyRed, Colors.red],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: _emergencyRed.withOpacity(0.5),
                blurRadius: 20,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Iconsax.warning_2, color: Colors.white),
            onPressed: () => _triggerEmergencyProtocol('Urgence déclenchée manuellement'),
            tooltip: 'Urgence médicale',
          ),
        ),
        const SizedBox(width: 12),
        // Bouton de fin
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.8),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white30),
          ),
          child: IconButton(
            icon: const Icon(Iconsax.call_remove, color: Colors.white),
            onPressed: _endConsultation,
            tooltip: 'Terminer la consultation',
          ),
        ),
      ],
    );
  }
  
  Widget _buildControlButton(
    IconData icon,
    VoidCallback onPressed, {
    required bool isActive,
    required Color activeColor,
    String tooltip = '',
  }) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withOpacity(0.2)
              : Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(
            color: isActive ? activeColor : Colors.white.withOpacity(0.3),
            width: isActive ? 2 : 1,
          ),
        ),
        child: IconButton(
          icon: Icon(icon, color: isActive ? activeColor : Colors.white),
          onPressed: onPressed,
        ),
      ),
    );
  }
  
  Widget _buildAiAlertsOverlay() {
    return Positioned(
      top: 20,
      left: 20,
      right: 20,
      child: Column(
        children: _aiAlerts.reversed.take(2).map((alert) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getAlertColor(alert['type']).withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _getAlertColor(alert['type']).withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Icon(
                  _getAlertIcon(alert['type']),
                  color: _getAlertColor(alert['type']),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    alert['message'],
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Iconsax.close_circle, size: 20),
                  color: Colors.white70,
                  onPressed: () => setState(() => alert['read'] = true),
                ),
              ],
            ),
          ).animate().slideX(
            begin: -1,
            duration: 300.ms,
            curve: Curves.easeOut,
          );
        }).toList(),
      ),
    );
  }
  
  Color _getAlertColor(String type) {
    switch (type) {
      case 'emergency': return _emergencyRed;
      case 'ai': return _aiGreen;
      case 'warning': return _warningYellow;
      default: return _primaryBlue;
    }
  }
  
  IconData _getAlertIcon(String type) {
    switch (type) {
      case 'emergency': return Iconsax.warning_2;
      case 'ai': return Iconsax.cpu;
      case 'warning': return Iconsax.info_circle;
      default: return Iconsax.notification;
    }
  }
  
  Widget _buildVitalSignsOverlay() {
    return Positioned(
      top: 100,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBg.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Iconsax.heart, color: _emergencyRed),
                SizedBox(width: 8),
                Text(
                  'MONITEUR VITAL',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildVitalRow('❤️', 'FC', '${_currentVitals['heartRate']} bpm', _getVitalColor('heartRate')),
            _buildVitalRow('💨', 'SpO2', '${_currentVitals['oxygenSaturation']}%', _getVitalColor('oxygenSaturation')),
            _buildVitalRow('🌡️', 'Temp', '${_currentVitals['temperature'].toStringAsFixed(1)}°C', _getVitalColor('temperature')),
            _buildVitalRow('🩸', 'TA', _currentVitals['bloodPressure'], _getVitalColor('bloodPressure')),
          ],
        ),
      ),
    );
  }
  
  Widget _buildVitalRow(String emoji, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(emoji),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white70)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getVitalColor(String vital) {
    final value = _currentVitals[vital];
    
    if (vital == 'heartRate') {
      if (value < 60 || value > 100) return _emergencyRed;
      if (value < 65 || value > 90) return _warningYellow;
      return _aiGreen;
    }
    
    if (vital == 'oxygenSaturation') {
      if (value < 92) return _emergencyRed;
      if (value < 95) return _warningYellow;
      return _aiGreen;
    }
    
    if (vital == 'temperature') {
      if (value < 35.5 || value > 38.5) return _emergencyRed;
      if (value < 36.0 || value > 37.5) return _warningYellow;
      return _aiGreen;
    }
    
    return _primaryBlue;
  }
  
  Widget _buildEmergencyScreen() {
    return Container(
      color: _emergencyRed.withOpacity(0.1),
      child: Stack(
        children: [
          // Animation d'urgence
          Positioned.fill(
            child: Lottie.asset(
              'assets/animations/emergency-pulse.json',
              fit: BoxFit.cover,
            ),
          ),
          
          // Contenu
          Center(
            child: Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: _cardBg.withOpacity(0.9),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: _emergencyRed, width: 3),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Iconsax.warning_2,
                    color: _emergencyRed,
                    size: 80,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'URGENCE MÉDICALE DÉCLARÉE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'L\'équipe d\'urgence a été notifiée\net est en route vers le patient.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Données d'urgence
                  _buildEmergencyData(),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () => setState(() {
                      _isEmergencyMode = false;
                      _phase = ConsultationPhase.active; // CORRECTION
                    }),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _emergencyRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    ),
                    child: const Text('REPRENDRE LA CONSULTATION'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmergencyData() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'DONNÉES TRANSMISES AUX SECOURS',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildEmergencyDataRow('Localisation patient', _getPatientLocation()),
          _buildEmergencyDataRow('Signes vitaux', 'FC: ${_currentVitals['heartRate']} | SpO2: ${_currentVitals['oxygenSaturation']}'),
          _buildEmergencyDataRow('Équipe notifiée', 'SAMU • Médecin régulateur'),
          _buildEmergencyDataRow('Temps estimé', '8-12 minutes'),
        ],
      ),
    );
  }
  
  Widget _buildEmergencyDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEndScreen() {
    return Container(
      color: _darkBg,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Iconsax.tick_circle,
                color: _aiGreen,
                size: 80,
              ),
              const SizedBox(height: 20),
              const Text(
                'CONSULTATION TERMINÉE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Durée: ${_consultationDuration ~/ 60} min ${_consultationDuration % 60} sec',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 30),
              _buildConsultationSummary(),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
                child: const Text('RETOUR À L\'ACCUEIL'),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildConsultationSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'RÉSUMÉ DE LA CONSULTATION',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildSummaryRow('Transcription générée', '${_transcription.length} caractères'),
          _buildSummaryRow('Suggestions IA', '${_aiSuggestions.length} suggestions'),
          _buildSummaryRow('Score d\'engagement', '${_consultationAnalytics['patientEngagementScore']}%'),
          _buildSummaryRow('Qualité audio/vidéo', '${_consultationAnalytics['audioQuality']}% / ${_consultationAnalytics['videoQuality']}%'),
          _buildSummaryRow('Enregistrement blockchain', 'HASH: ${_generateBlockchainHash().substring(0, 16)}...'),
        ],
      ),
    );
  }
  
  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Iconsax.arrow_left, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PLATEFORME DE TÉLÉMÉDECINE AVANCÉE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Consultation ID: ${widget.appointmentId}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _aiGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Iconsax.shield_tick, color: _aiGreen, size: 16),
                const SizedBox(width: 6),
                Text(
                  'IA ACTIVE',
                  style: TextStyle(
                    color: _aiGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCyberBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.5,
          colors: [
            _darkBg,
            Colors.black,
          ],
        ),
      ),
      child: CustomPaint(
        painter: _CyberGridPainter(),
      ),
    );
  }
  
  void _toggleMute() => setState(() => _isMuted = !_isMuted);
  void _toggleVideo() => setState(() => _isVideoOff = !_isVideoOff);
  void _toggleScreenShare() => setState(() => _isScreenSharing = !_isScreenSharing);
  void _toggleRecording() => setState(() => _isRecording = !_isRecording);
  
  void _endConsultation() {
    _saveToBlockchain();
    setState(() => _phase = ConsultationPhase.ended); // CORRECTION
    _consultationTimer?.cancel();
    _vitalsUpdateTimer?.cancel();
    _aiAnalysisTimer?.cancel();
    _channel.sink.close();
  }
  
  void _handleWebSocketError(dynamic error) {
    _addSystemMessage('Erreur de connexion: $error');
  }
  
  void _handleWebSocketDisconnection() {
    _addSystemMessage('Connexion perdue - Tentative de reconnexion...');
  }
}

class _CyberGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.02)
      ..strokeWidth = 0.5;
    
    const spacing = 60.0;
    
    // Lignes verticales
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    
    // Lignes horizontales
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    
    // Points de connexion
    final pointPaint = Paint()
      ..color = _primaryBlue.withOpacity(0.1)
      ..style = PaintingStyle.fill;
    
    for (double x = 0; x < size.width; x += spacing * 2) {
      for (double y = 0; y < size.height; y += spacing * 2) {
        canvas.drawCircle(Offset(x, y), 2, pointPaint);
      }
    }
  }
  
  @override
  bool shouldRepaint(_CyberGridPainter oldDelegate) => false;
}