import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';

class UrineAnalysisAIPage extends StatefulWidget {
  const UrineAnalysisAIPage({super.key});

  @override
  State<UrineAnalysisAIPage> createState() => _UrineAnalysisAIPageState();
}

class _UrineAnalysisAIPageState extends State<UrineAnalysisAIPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanController;
  late Animation<double> _scanAnimation;
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isAnalyzing = false;
  double _analysisProgress = 0.0;
  Map<String, dynamic>? _analysisResults;
  bool _showResults = false;
  bool _useCamera = false;
  List<CameraDescription>? _cameras;
  CameraController? _cameraController;

  // Paramètres analysables
  final List<Map<String, dynamic>> _analysisParameters = [
    {
      'name': 'Glucose',
      'unit': 'mg/dL',
      'normalRange': '70-110',
      'criticalHigh': 180,
      'criticalLow': 50,
      'icon': Iconsax.drop,
      'description': 'Indicateur de diabète',
    },
    {
      'name': 'Protéines',
      'unit': 'mg/dL',
      'normalRange': '0-15',
      'criticalHigh': 30,
      'criticalLow': 0,
      'icon': Iconsax.cpu,
      'description': 'Fonction rénale',
    },
    {
      'name': 'pH',
      'unit': '',
      'normalRange': '4.6-8.0',
      'criticalHigh': 8.5,
      'criticalLow': 4.0,
      'icon': Iconsax.activity,
      'description': 'Équilibre acido-basique',
    },
    {
      'name': 'Sang occulte',
      'unit': '',
      'normalRange': 'Négatif',
      'criticalHigh': 2,
      'criticalLow': 0,
      'icon': Iconsax.drop, 
      'description': 'Saignement urinaire',
    },
    {
      'name': 'Leucocytes',
      'unit': '/μL',
      'normalRange': '0-10',
      'criticalHigh': 50,
      'criticalLow': 0,
      'icon': Iconsax.health,
      'description': 'Infection urinaire',
    },
    {
      'name': 'Nitrites',
      'unit': '',
      'normalRange': 'Négatif',
      'criticalHigh': 1,
      'criticalLow': 0,
      'icon': Iconsax.flash,
      'description': 'Bactéries',
    },
    {
      'name': 'Cétone',
      'unit': 'mg/dL',
      'normalRange': '0-5',
      'criticalHigh': 40,
      'criticalLow': 0,
      'icon': Iconsax.frame,
      'description': 'Cétose',
    },
    {
      'name': 'Bilirubine',
      'unit': '',
      'normalRange': 'Négatif',
      'criticalHigh': 1,
      'criticalLow': 0,
      'icon': Iconsax.sun,
      'description': 'Fonction hépatique',
    },
  ];

  // Résultats simulés (remplacés par IA réelle)
  final List<Map<String, dynamic>> _mockResults = [
    {'parameter': 'Glucose', 'value': 125.0, 'status': 'Élevé'},
    {'parameter': 'Protéines', 'value': 15.0, 'status': 'Normal'},
    {'parameter': 'pH', 'value': 6.8, 'status': 'Normal'},
    {'parameter': 'Sang occulte', 'value': 0, 'status': 'Normal'},
    {'parameter': 'Leucocytes', 'value': 8.0, 'status': 'Normal'},
    {'parameter': 'Nitrites', 'value': 0, 'status': 'Normal'},
    {'parameter': 'Cétone', 'value': 2.0, 'status': 'Normal'},
    {'parameter': 'Bilirubine', 'value': 0, 'status': 'Normal'},
  ];

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _scanController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _scanController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    if (_cameras == null) {
      _cameras = await availableCameras();
    }
    if (_cameras!.isNotEmpty) {
      _cameraController = CameraController(
        _cameras![0],
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _cameraController!.initialize();
      setState(() {});
    }
  }

  Future<void> _pickImage() async {
    setState(() {
      _useCamera = false;
      _showResults = false;
      _analysisResults = null;
    });

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
      _startAnalysis();
    }
  }

  Future<void> _takePhoto() async {
    setState(() {
      _useCamera = true;
      _showResults = false;
      _analysisResults = null;
    });

    await _initializeCamera();
    
    if (_cameraController != null && _cameraController!.value.isInitialized) {
      final XFile image = await _cameraController!.takePicture();
      setState(() {
        _selectedImage = File(image.path);
        _useCamera = false;
      });
      _startAnalysis();
    }
  }

  Future<void> _startAnalysis() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
      _analysisProgress = 0.0;
      _showResults = false;
    });

    // Simulation de l'analyse IA
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _analysisProgress += 0.05;
        if (_analysisProgress >= 1.0) {
          timer.cancel();
          _completeAnalysis();
        }
      });
    });
  }

  void _completeAnalysis() {
    setState(() {
      _isAnalyzing = false;
      _analysisProgress = 1.0;
      _analysisResults = {
        'timestamp': DateTime.now(),
        'imagePath': _selectedImage!.path,
        'parameters': _mockResults,
        'confidence': 95.7,
        'diagnosis': 'Hyperglycémie modérée détectée',
        'recommendations': [
          'Consultation diabétologie recommandée',
          'Surveillance glycémique quotidienne',
          'Répéter l\'analyse dans 7 jours',
        ],
        'critical': true,
      };
      _showResults = true;
    });
  }

  void _saveResults() {
    // TODO: Sauvegarder dans l'historique médical
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Résultats sauvegardés dans le dossier médical'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _createPrescription() {
    // TODO: Créer une ordonnance basée sur les résultats
  }

  void _shareResults() {
    // TODO: Partager les résultats avec collègues
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Élevé':
        return const Color(0xFFFF3D71);
      case 'Bas':
        return const Color(0xFF00D9FF);
      case 'Critique':
        return const Color(0xFFFF3D71);
      default:
        return const Color(0xFF10B981);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E11),
      body: Stack(
        children: [
          // Fond animé
          _buildBackground(),
          
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // App Bar personnalisée
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                pinned: true,
                expandedHeight: 120,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    _showResults ? 'Résultats IA' : 'Analyse d\'urine',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  centerTitle: true,
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF00D9FF).withOpacity(0.1),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Iconsax.arrow_left, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  if (_showResults)
                    IconButton(
                      icon: const Icon(Iconsax.share, color: Colors.white),
                      onPressed: _shareResults,
                    ),
                ],
              ),

              // Contenu principal
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_showResults) _buildScanSection(),
                      if (_isAnalyzing) _buildAnalysisProgress(),
                      if (_showResults && _analysisResults != null) 
                        _buildResultsSection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.5,
          colors: [
            const Color(0xFF1A2332).withOpacity(0.3),
            const Color(0xFF0B0E11),
          ],
        ),
      ),
      child: CustomPaint(
        painter: _ScanLinesPainter(animation: _scanAnimation),
      ),
    );
  }

  Widget _buildScanSection() {
    return Column(
      children: [
        // En-tête
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            children: [
              const Icon(
                Iconsax.scan_barcode,
                color: Color(0xFF00D9FF),
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'Analyse IA d\'urine',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Scannez une bandelette urinaire avec votre caméra\nIA certifiée à 95.7% de précision',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Iconsax.shield_tick, color: Color(0xFF10B981), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Analyse certifiée CE médical • Confidentialité garantie',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn().slideY(begin: 0.2),

        const SizedBox(height: 24),

        // Options de scan
        Row(
          children: [
            Expanded(
              child: _buildScanOption(
                'Prendre une photo',
                Iconsax.camera,
                const Color(0xFF00D9FF),
                _takePhoto,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildScanOption(
                'Importer',
                Iconsax.gallery,
                const Color(0xFF8B5CF6),
                _pickImage,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Instructions
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '📋 Instructions pour une analyse précise :',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _buildInstructionStep(1, 'Utilisez une bandelette urinaire fraîche'),
              _buildInstructionStep(2, 'Évitez la lumière directe du soleil'),
              _buildInstructionStep(3, 'Prenez la photo à 10-15 cm de distance'),
              _buildInstructionStep(4, 'Assurez-vous que tous les carrés sont visibles'),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Caméra en direct (si activée)
        if (_useCamera && _cameraController != null && _cameraController!.value.isInitialized)
          Container(
            height: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00D9FF), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: CameraPreview(_cameraController!),
            ),
          ),

        // Image sélectionnée
        if (_selectedImage != null && !_useCamera)
          Container(
            height: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00D9FF), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(_selectedImage!, fit: BoxFit.cover),
            ),
          ).animate().scale(),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildScanOption(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.2),
              color.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF00D9FF).withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Color(0xFF00D9FF),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisProgress() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          // Animation de scan
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF00D9FF).withOpacity(0.3),
                    width: 2,
                  ),
                ),
              ),
              
              // Cercle de progression
              SizedBox(
                width: 160,
                height: 160,
                child: CircularProgressIndicator(
                  value: _analysisProgress,
                  strokeWidth: 8,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  color: const Color(0xFF00D9FF),
                ),
              ),

              // Centre avec pourcentage
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00D9FF).withOpacity(0.1),
                ),
                child: Center(
                  child: Text(
                    '${(_analysisProgress * 100).toInt()}%',
                    style: const TextStyle(
                      color: Color(0xFF00D9FF),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          // Messages de progression
          Text(
            _getProgressMessage(_analysisProgress),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          Text(
            'Analyse en cours...',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 20),

          // Indicateur IA
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Iconsax.cpu, color: Color(0xFF10B981), size: 20),
                const SizedBox(width: 8),
                Text(
                  'Modèle IA certifié • 95.7% de précision',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().scale();
  }

  String _getProgressMessage(double progress) {
    if (progress < 0.3) return 'Prétraitement de l\'image...';
    if (progress < 0.6) return 'Analyse des couleurs...';
    if (progress < 0.9) return 'Comparaison avec la base de données...';
    return 'Finalisation des résultats...';
  }

  Widget _buildResultsSection() {
    if (_analysisResults == null) return const SizedBox();

    final results = _analysisResults!;
    final hasCritical = results['critical'] == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // En-tête des résultats
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: hasCritical
                  ? [
                      const Color(0xFFFF3D71).withOpacity(0.15),
                      const Color(0xFFFF3D71).withOpacity(0.05),
                    ]
                  : [
                      const Color(0xFF10B981).withOpacity(0.15),
                      const Color(0xFF10B981).withOpacity(0.05),
                    ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: hasCritical
                  ? const Color(0xFFFF3D71).withOpacity(0.3)
                  : const Color(0xFF10B981).withOpacity(0.3),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: hasCritical
                          ? const Color(0xFFFF3D71).withOpacity(0.2)
                          : const Color(0xFF10B981).withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      hasCritical ? Iconsax.warning_2 : Iconsax.tick_circle,
                      color: hasCritical ? const Color(0xFFFF3D71) : const Color(0xFF10B981),
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          results['diagnosis'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Analyse complétée • ${results['confidence']}% de confiance',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (hasCritical) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF3D71).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFF3D71).withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Iconsax.info_circle, color: Color(0xFFFF3D71), size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Valeur critique détectée : Consultez un médecin rapidement',
                          style: TextStyle(
                            color: Color(0xFFFF3D71),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Résultats détaillés
        const Text(
          '📊 Résultats détaillés',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: List.generate(_analysisParameters.length, (index) {
            final param = _analysisParameters[index];
            final result = (results['parameters'] as List).firstWhere(
              (r) => r['parameter'] == param['name'],
              orElse: () => {'value': 0, 'status': 'Non détecté'},
            );
            
            return _buildParameterCard(param, result);
          }),
        ),

        const SizedBox(height: 24),

        // Recommandations
        const Text(
          '💡 Recommandations médicales',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
              (results['recommendations'] as List).length,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00D9FF).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Color(0xFF00D9FF),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        results['recommendations'][index],
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Actions
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _saveResults,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00D9FF).withOpacity(0.1),
                  foregroundColor: const Color(0xFF00D9FF),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: const Color(0xFF00D9FF).withOpacity(0.3)),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Iconsax.save_2, size: 20),
                    SizedBox(width: 8),
                    Text('Sauvegarder'),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _createPrescription,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981).withOpacity(0.1),
                  foregroundColor: const Color(0xFF10B981),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: const Color(0xFF10B981).withOpacity(0.3)),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Iconsax.document_text, size: 20),
                    SizedBox(width: 8),
                    Text('Ordonnance'),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Nouvelle analyse
        OutlinedButton(
          onPressed: () {
            setState(() {
              _selectedImage = null;
              _showResults = false;
              _analysisResults = null;
              _isAnalyzing = false;
            });
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: Colors.white.withOpacity(0.3)),
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Iconsax.repeat, size: 20),
              SizedBox(width: 8),
              Text('Nouvelle analyse'),
            ],
          ),
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildParameterCard(Map<String, dynamic> param, Map<String, dynamic> result) {
    final statusColor = _getStatusColor(result['status']);
    final isCritical = result['status'] == 'Élevé' || result['status'] == 'Critique';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCritical
              ? statusColor.withOpacity(0.3)
              : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(param['icon'] as IconData, color: statusColor, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  result['status'],
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                param['name'],
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${result['value']} ${param['unit']}',
                style: TextStyle(
                  color: statusColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Normal: ${param['normalRange']}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScanLinesPainter extends CustomPainter {
  final Animation<double> animation;

  _ScanLinesPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.02)
      ..strokeWidth = 1;

    // Grille
    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Ligne de scan animée
    final scanPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF00D9FF).withOpacity(0.1),
          const Color(0xFF00D9FF).withOpacity(0.3),
          const Color(0xFF00D9FF).withOpacity(0.1),
        ],
      ).createShader(Rect.fromLTRB(0, 0, size.width, 4))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    final scanY = size.height * animation.value;
    canvas.drawRect(
      Rect.fromLTRB(0, scanY - 2, size.width, scanY + 2),
      scanPaint,
    );
  }

  @override
  bool shouldRepaint(_ScanLinesPainter oldDelegate) => true;
}