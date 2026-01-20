import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FuturisticPrescriptionPage extends StatefulWidget {
  final String patientName;
  final String patientAge;
  final String diagnosis;

  const FuturisticPrescriptionPage({
    super.key,
    required this.patientName,
    required this.patientAge,
    required this.diagnosis,
  });

  @override
  State<FuturisticPrescriptionPage> createState() => _FuturisticPrescriptionPageState();
}

class _FuturisticPrescriptionPageState extends State<FuturisticPrescriptionPage> 
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final TextEditingController _medicationController = TextEditingController();
  final TextEditingController _dosageController = TextEditingController();
  final TextEditingController _frequencyController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  final List<Map<String, dynamic>> _medications = [];
  bool _isGenerating = false;
  bool _isSigned = false;
  final Random _random = Random();
  List<Widget> _particles = [];

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    
    // Initialiser les particules
    _initializeParticles();
    
    // Simuler des médicaments existants
    _medications.addAll([
      {
        'name': 'AMOXICILLINE 500mg',
        'dosage': '1 comprimé',
        'frequency': '3 fois/jour',
        'duration': '7 jours',
        'color': const Color(0xFF00E5FF),
      },
      {
        'name': 'PARACÉTAMOL 1g',
        'dosage': '1 comprimé',
        'frequency': 'Si douleur',
        'duration': '5 jours',
        'color': const Color(0xFF76FF03),
      },
    ]);
  }

  void _initializeParticles() {
    for (int i = 0; i < 20; i++) {
      _particles.add(
        Positioned(
          left: _random.nextDouble() * 400,
          top: _random.nextDouble() * 800,
          child: Container(
            width: 2 + _random.nextDouble() * 4,
            height: 2 + _random.nextDouble() * 4,
            decoration: BoxDecoration(
              color: const Color(0xFF00E5FF).withOpacity(0.1 + _random.nextDouble() * 0.2),
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }
  }

  Widget _buildGlassCard({required Widget child, double? height, double? width}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 2,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ColorFilter.mode(
            Colors.white.withOpacity(0.05),
            BlendMode.overlay,
          ),
          child: child,
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).scale(
      begin: const Offset(0.95, 0.95),
      duration: 700.ms,
      curve: Curves.easeOutBack,
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    Color color = const Color(0xFF00E5FF),
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w600,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.08),
                Colors.white.withOpacity(0.04),
              ],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 14,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
            cursorColor: color,
          ),
        ),
      ],
    ).animate().fadeIn().slideY(
      begin: 0.2,
      duration: 500.ms,
    );
  }

  Widget _buildMedicationCard(Map<String, dynamic> medication, int index) {
    return _buildGlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        medication['color'].withOpacity(0.3),
                        medication['color'].withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: medication['color'].withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    'MÉDICAMENT ${index + 1}',
                    style: TextStyle(
                      color: medication['color'],
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: Colors.white.withOpacity(0.5),
                    size: 18,
                  ),
                  onPressed: () {
                    setState(() {
                      _medications.removeAt(index);
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              medication['name'],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildMedicationDetail('💊 Dosage', medication['dosage'], medication['color']),
                _buildMedicationDetail('⏰ Fréquence', medication['frequency'], medication['color']),
                _buildMedicationDetail('📅 Durée', medication['duration'], medication['color']),
                _buildMedicationDetail('🏥 Pharmacie', 'Disponible', medication['color']),
              ],
            ),
          ],
        ),
      ),
    ).animate().slideX(
      begin: 0.3,
      duration: (400 + index * 100).ms,
      curve: Curves.easeOutBack,
    );
  }

  Widget _buildMedicationDetail(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _addMedication() {
    if (_medicationController.text.isEmpty ||
        _dosageController.text.isEmpty ||
        _frequencyController.text.isEmpty) {
      return;
    }

    final colors = [
      const Color(0xFF00E5FF),
      const Color(0xFF76FF03),
      const Color(0xFFFF4081),
      const Color(0xFFFF9100),
      const Color(0xFF7C4DFF),
    ];

    setState(() {
      _medications.add({
        'name': _medicationController.text,
        'dosage': _dosageController.text,
        'frequency': _frequencyController.text,
        'duration': _durationController.text.isNotEmpty
            ? _durationController.text
            : 'À déterminer',
        'color': colors[_medications.length % colors.length],
      });

      // Réinitialiser les champs
      _medicationController.clear();
      _dosageController.clear();
      _frequencyController.clear();
      _durationController.clear();
      _instructionsController.clear();
    });
  }

  void _generatePrescription() async {
    if (_medications.isEmpty) return;

    setState(() {
      _isGenerating = true;
    });

    // Simulation de génération
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isGenerating = false;
      _isSigned = true;
    });

    // Afficher le succès
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ordonnance générée avec succès !'),
          backgroundColor: const Color(0xFF00E676),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  void _sendToPatient() {
    // TODO: Implémenter l'envoi par email/SMS
    showDialog(
      context: context,
      builder: (context) => _buildSendDialog(),
    );
  }

  Widget _buildSendDialog() {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: _buildGlassCard(
        height: 300,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF00E5FF),
                      Color(0xFF2979FF),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'ENVOYER L\'ORDONNANCE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Comment souhaitez-vous envoyer cette ordonnance au patient ?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSendOption(Icons.email, 'Email', const Color(0xFF00E5FF)),
                  _buildSendOption(Icons.sms, 'SMS', const Color(0xFF76FF03)),
                  _buildSendOption(Icons.print, 'Imprimer', const Color(0xFFFF9100)),
                ],
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'ANNULER',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSendOption(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.7)],
            ),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Arrière-plan avec particules
          ..._particles,

          // Contenu principal
          CustomScrollView(
            slivers: [
              // AppBar futuriste
              SliverAppBar(
                expandedHeight: 120,
                collapsedHeight: 80,
                floating: true,
                pinned: true,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  title: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF00E5FF),
                              Color(0xFF2979FF),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.medication,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'ORDONNANCE MÉDICALE',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                          Text(
                            'Éditeur intelligent',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  centerTitle: false,
                  titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                ),
                actions: [
                  if (_isSigned)
                    Container(
                      margin: const EdgeInsets.only(right: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF00E676),
                            Color(0xFF76FF03),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified, color: Colors.white, size: 14),
                          SizedBox(width: 6),
                          Text(
                            'SIGNÉE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              // Informations du patient
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                sliver: SliverToBoxAdapter(
                  child: _buildGlassCard(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF00E5FF),
                                  Color(0xFF2979FF),
                                ],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                widget.patientName.substring(0, 1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.patientName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${widget.patientAge} • ${widget.diagnosis}',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF4081).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFFF4081).withOpacity(0.4),
                              ),
                            ),
                            child: Text(
                              widget.diagnosis,
                              style: const TextStyle(
                                color: Color(0xFFFF4081),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(duration: 500.ms),
                ),
              ),

              // Formulaire d'ajout de médicament
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      'AJOUTER UN MÉDICAMENT',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ).animate().slideX(begin: -0.2, duration: 400.ms),

                    const SizedBox(height: 20),

                    _buildInputField(
                      label: 'NOM DU MÉDICAMENT',
                      hint: 'Ex: Amoxicilline 500mg',
                      icon: Icons.medication,
                      controller: _medicationController,
                      color: const Color(0xFF00E5FF),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            label: 'DOSAGE',
                            hint: 'Ex: 1 comprimé',
                            icon: Icons.medical_information, // ✅ Correction: Icons.dosage n'existe pas
                            controller: _dosageController,
                            color: const Color(0xFF76FF03),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildInputField(
                            label: 'FRÉQUENCE',
                            hint: 'Ex: 3 fois/jour',
                            icon: Icons.schedule,
                            controller: _frequencyController,
                            color: const Color(0xFFFF4081),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            label: 'DURÉE',
                            hint: 'Ex: 7 jours',
                            icon: Icons.calendar_today,
                            controller: _durationController,
                            color: const Color(0xFFFF9100),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            height: 80,
                            alignment: Alignment.bottomCenter,
                            child: ElevatedButton(
                              onPressed: _addMedication,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00E5FF),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text(
                                    'AJOUTER',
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
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Instructions supplémentaires
                    _buildInputField(
                      label: 'INSTRUCTIONS SUPPLÉMENTAIRES',
                      hint: 'Ex: Prendre après les repas...',
                      icon: Icons.note_add,
                      controller: _instructionsController,
                      color: const Color(0xFF7C4DFF),
                      maxLines: 3,
                    ),

                    const SizedBox(height: 40),

                    // Liste des médicaments
                    if (_medications.isNotEmpty) ...[
                      Text(
                        'MÉDICAMENTS PRESCRITS (${_medications.length})',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ).animate().slideX(begin: -0.2, duration: 400.ms),
                      const SizedBox(height: 20),
                      ...List.generate(
                        _medications.length,
                        (index) => Column(
                          children: [
                            _buildMedicationCard(_medications[index], index),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 40),

                    // Boutons d'action
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isGenerating ? null : _generatePrescription,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00E5FF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 20),
                            ),
                            child: _isGenerating
                                ? const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        'GÉNÉRATION...',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  )
                                : const Text(
                                    'GÉNÉRER L\'ORDONNANCE',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        if (_isSigned)
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _sendToPatient,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00E676),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 20),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.send, color: Colors.white, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'ENVOYER',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _medicationController.dispose();
    _dosageController.dispose();
    _frequencyController.dispose();
    _durationController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }
}