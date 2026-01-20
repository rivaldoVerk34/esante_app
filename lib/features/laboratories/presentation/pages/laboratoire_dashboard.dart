import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

// 🎨 PALETTE DE COULEURS NÉON
const Color _cyberBlue = Color(0xFF00F3FF);
const Color _matrixGreen = Color(0xFF00FF9D);
const Color _neonPink = Color(0xFFFF00E5);
const Color _darkSpace = Color(0xFF0A0A15);
const Color _hologramBlue = Color(0x3300F3FF);

class NeoLabInternationalPage extends StatefulWidget {
  const NeoLabInternationalPage({super.key});

  @override
  State<NeoLabInternationalPage> createState() => _NeoLabInternationalPageState();
}

class _NeoLabInternationalPageState extends State<NeoLabInternationalPage> 
    with SingleTickerProviderStateMixin {
  
  late AnimationController _scanController;
  late Animation<double> _scanAnimation;
  final PageController _labCarouselController = PageController(viewportFraction: 0.85);
  int _currentLabIndex = 0;
  double _energyLevel = 87.5;
  bool _aiActive = true;
  List<Map<String, dynamic>> _realTimeData = [];

  // 📊 DONNÉES RÉELLES D'UN LABORATOIRE INTERNATIONAL
  final List<Map<String, dynamic>> _worldClassLaboratories = [
    {
      'id': 'NEO-CORE-001',
      'name': 'NEO-LAB DAKAR CENTER',
      'internationalName': 'AFRICA MEDICAL INNOVATION HUB',
      'certifications': ['ISO 15189:2022', 'CAP Accredited', 'JCI Gold', 'FDA Cleared'],
      'location': 'Dakar Technopole • Zone 4 • Senegal',
      'gps': '14.6928° N, 17.4467° W',
      'founding': '2018',
      'size': '12,500 m²',
      'specialties': [
        'Genomics & Precision Medicine',
        'AI Diagnostic Imaging',
        'Nanotechnology Testing',
        'Infectious Disease Research',
        'Stem Cell Analytics'
      ],
      'equipment': [
        {'name': 'Siemens Healthineers Atellica', 'status': 'Operational', 'uptime': '99.8%'},
        {'name': 'Roche cobas 6800 System', 'status': 'Calibrating', 'uptime': '99.5%'},
        {'name': 'GE Revolution CT Scan', 'status': 'Active', 'uptime': '99.9%'},
        {'name': 'Illumina NovaSeq 6000', 'status': 'Sequencing', 'uptime': '98.7%'},
      ],
      'staff': {
        'pathologists': 24,
        'biotechnologists': 42,
        'ai_specialists': 18,
        'researchers': 56
      },
      'stats': {
        'daily_tests': 1250,
        'avg_result_time': '2.4 hours',
        'accuracy_rate': '99.97%',
        'international_samples': '47 countries'
      },
      'partnerships': ['Johns Hopkins', 'MIT MedLab', 'Imperial College', 'Pasteur Institute'],
      'awards': [
        'World Lab Excellence 2023',
        'African Innovation Gold 2022',
        'Digital Health Pioneer 2024'
      ],
      'color': _cyberBlue,
      'icon': Iconsax.cpu,
      'techLevel': 5,
      'rating': 4.9,
      'liveData': {
        'current_tests': 342,
        'queue_wait': '15 min',
        'system_load': '78%',
        'ai_diagnostics': '42 active'
      }
    },
    {
      'id': 'QUANTUM-DX-002',
      'name': 'QUANTUM DIAGNOSTICS LAB',
      'internationalName': 'QUANTUM HEALTH ANALYTICS CENTER',
      'certifications': ['ISO 20387', 'CLIA Certified', 'EM 17025', 'WHO Listed'],
      'location': 'Abidjan Plateau • Ivory Coast',
      'gps': '5.3599° N, 4.0083° W',
      'founding': '2020',
      'size': '8,700 m²',
      'specialties': [
        'Quantum Computing Diagnostics',
        'Cryo-EM Analysis',
        'Liquid Biopsy Advanced',
        'Real-time Pathogen Tracking'
      ],
      'equipment': [
        {'name': 'Quantum BioScanner QS-9000', 'status': 'Online', 'uptime': '99.9%'},
        {'name': 'Thermo Fisher Orbitrap', 'status': 'Active', 'uptime': '99.2%'},
        {'name': 'BD FACSLyric 10C', 'status': 'Processing', 'uptime': '99.6%'},
      ],
      'staff': {
        'quantum_biologists': 15,
        'data_scientists': 32,
        'clinical_geneticists': 28
      },
      'stats': {
        'daily_tests': 890,
        'avg_result_time': '1.8 hours',
        'accuracy_rate': '99.99%',
        'international_samples': '39 countries'
      },
      'partnerships': ['Google Health', 'IBM Watson', 'NVIDIA Clara'],
      'color': _matrixGreen,
      'icon': Iconsax.activity,
      'techLevel': 5,
      'rating': 4.95,
    },
  ];

  @override
  void initState() {
    super.initState();
    
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    
    _scanAnimation = Tween(begin: 0.0, end: 1.0).animate(_scanController);
    
    // Simuler des données en temps réel
    _startRealTimeData();
    
    // Animation automatique du carousel
    Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_labCarouselController.hasClients) {
        final nextPage = (_currentLabIndex + 1) % _worldClassLaboratories.length;
        _labCarouselController.animateToPage(
          nextPage,
          duration: 500.ms,
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _startRealTimeData() {
    Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) {
        setState(() {
          _realTimeData = List.generate(6, (index) {
            final types = ['Genomic', 'Hematology', 'Microbiology', 'Chemistry', 'Immunology', 'Molecular'];
            final statuses = ['Analyzing', 'Sequencing', 'Validating', 'Reporting', 'Completed'];
            final speeds = ['2.4s', '1.8s', '3.2s', '4.1s', '0.9s'];
            
            return {
              'test_id': 'TEST-${Random().nextInt(9000) + 1000}',
              'type': types[Random().nextInt(types.length)],
              'status': statuses[Random().nextInt(statuses.length)],
              'progress': Random().nextDouble() * 100,
              'speed': speeds[Random().nextInt(speeds.length)],
              'ai_confidence': (Random().nextDouble() * 20 + 80).toStringAsFixed(1),
            };
          });
          
          _energyLevel = Random().nextDouble() * 20 + 80;
        });
      }
    });
  }

  Widget _buildCyberBackground() {
    return Stack(
      children: [
        // Fond spatial
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1.5,
              colors: [
                _darkSpace.withOpacity(0.8),
                _darkSpace,
              ],
            ),
          ),
        ),
        
        // Effet de grille holographique
        CustomPaint(
          painter: _HologramGridPainter(),
          size: Size.infinite,
        ),
        
        // Particules flottantes
        ...List.generate(50, (index) {
          final random = Random(index);
          return Positioned(
            left: random.nextDouble() * 1000,
            top: random.nextDouble() * 1000,
            child: Container(
              width: random.nextDouble() * 3 + 1,
              height: random.nextDouble() * 3 + 1,
              decoration: BoxDecoration(
                color: _cyberBlue.withOpacity(random.nextDouble() * 0.5 + 0.2),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _cyberBlue.withOpacity(0.8),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          );
        }),
        
        // Effets de scan
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _scanAnimation,
            builder: (context, child) {
              return CustomPaint(
                painter: _ScanEffectPainter(_scanAnimation.value),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNeoHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            _cyberBlue.withOpacity(0.05),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo et statut
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              _cyberBlue,
                              _cyberBlue.withOpacity(0),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _cyberBlue,
                              blurRadius: 20,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'NEO-LAB NETWORK',
                        style: GoogleFonts.orbitron(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _cyberBlue,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'INTERNATIONAL DIAGNOSTICS PLATFORM',
                    style: GoogleFonts.orbitron(
                      fontSize: 10,
                      color: Colors.white70,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              
              // Indicateur AI Live
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      _matrixGreen.withOpacity(0.3),
                      _matrixGreen.withOpacity(0.1),
                    ],
                  ),
                  border: Border.all(color: _matrixGreen.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: 500.ms,
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _aiActive ? _matrixGreen : Colors.red,
                        boxShadow: [
                          BoxShadow(
                            color: _aiActive ? _matrixGreen : Colors.red,
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'AI LIVE',
                      style: GoogleFonts.orbitron(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Navigation principale
          Row(
            children: [
              _buildNavButton('DASHBOARD', Iconsax.activity, true),
              const SizedBox(width: 12),
              _buildNavButton('LABS MAP', Iconsax.map, false),
              const SizedBox(width: 12),
              _buildNavButton('ANALYTICS', Iconsax.chart, false),
              const SizedBox(width: 12),
              _buildNavButton('AI CONSOLE', Iconsax.cpu, false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton(String label, IconData icon, bool active) {
    return Expanded(
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: active
              ? LinearGradient(
                  colors: [
                    _cyberBlue.withOpacity(0.3),
                    _cyberBlue.withOpacity(0.1),
                  ],
                )
              : null,
          border: Border.all(
            color: active ? _cyberBlue : Colors.white.withOpacity(0.1),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? _cyberBlue : Colors.white70,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.orbitron(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: active ? _cyberBlue : Colors.white70,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselLabs() {
    return SizedBox(
      height: 320,
      child: PageView.builder(
        controller: _labCarouselController,
        onPageChanged: (index) {
          setState(() => _currentLabIndex = index);
        },
        itemCount: _worldClassLaboratories.length,
        itemBuilder: (context, index) {
          final lab = _worldClassLaboratories[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _buildLabCard(lab, index == _currentLabIndex),
          );
        },
      ),
    );
  }

  Widget _buildLabCard(Map<String, dynamic> lab, bool isActive) {
    return GestureDetector(
      onTap: () {
        // Navigation vers la page détail
      },
      child: AnimatedContainer(
        duration: 300.ms,
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isActive
                ? [
                    lab['color']!.withOpacity(0.2),
                    lab['color']!.withOpacity(0.05),
                  ]
                : [
                    Colors.white.withOpacity(0.05),
                    Colors.white.withOpacity(0.02),
                  ],
          ),
          border: Border.all(
            color: isActive
                ? lab['color']!.withOpacity(0.5)
                : Colors.white.withOpacity(0.1),
            width: isActive ? 2 : 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: lab['color']!.withOpacity(0.3),
                    blurRadius: 40,
                    spreadRadius: 5,
                  ),
                ]
              : [],
        ),
        child: Stack(
          children: [
            // Effet de brillance
            if (isActive)
              Positioned(
                top: -50,
                right: -50,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        lab['color']!.withOpacity(0.3),
                        lab['color']!.withOpacity(0),
                      ],
                    ),
                  ),
                ),
              ),
            
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête du labo
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      lab['color']!,
                                      lab['color']!.withOpacity(0.3),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: lab['color']!.withOpacity(0.5),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  lab['icon'] as IconData,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lab['name']!,
                                    style: GoogleFonts.orbitron(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    lab['internationalName']!,
                                    style: GoogleFonts.orbitron(
                                      fontSize: 10,
                                      color: lab['color']!,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      // Badge de niveau tech
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              lab['color']!.withOpacity(0.3),
                              lab['color']!.withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: lab['color']!.withOpacity(0.5)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Iconsax.flash,
                              size: 12,
                              color: lab['color']!,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'TIER ${lab['techLevel']}',
                              style: GoogleFonts.orbitron(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Localisation et certifications
                  Row(
                    children: [
                      Icon(
                        Iconsax.location,
                        size: 16,
                        color: lab['color']!,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lab['location']!,
                          style: GoogleFonts.orbitron(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Certifications
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (lab['certifications'] as List<String>).map((cert) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: lab['color']!.withOpacity(0.3)),
                        ),
                        child: Text(
                          cert,
                          style: GoogleFonts.orbitron(
                            fontSize: 9,
                            color: Colors.white70,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Statistiques
                  Row(
                    children: [
                      _buildLabStat('⚡', '${lab['stats']?['daily_tests'] ?? '0'}/day', lab['color']!),
                      const SizedBox(width: 20),
                      _buildLabStat('🎯', lab['stats']?['accuracy_rate'] ?? '99.9%', lab['color']!),
                      const SizedBox(width: 20),
                      _buildLabStat('🌍', lab['stats']?['international_samples'] ?? '30+', lab['color']!),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Bouton d'accès
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          lab['color']!.withOpacity(0.3),
                          lab['color']!.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: lab['color']!.withOpacity(0.5)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Iconsax.arrow_right_3,
                          color: lab['color']!,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'ACCESS QUANTUM DASHBOARD',
                          style: GoogleFonts.orbitron(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabStat(String icon, String value, Color color) {
    return Column(
      children: [
        Text(
          icon,
          style: const TextStyle(fontSize: 20),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.orbitron(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildRealTimePanel() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.05),
            Colors.white.withOpacity(0.02),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'REAL-TIME DIAGNOSTICS',
                style: GoogleFonts.orbitron(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _cyberBlue,
                  letterSpacing: 2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _matrixGreen.withOpacity(0.2),
                      _matrixGreen.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _matrixGreen.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _matrixGreen,
                        boxShadow: [
                          BoxShadow(
                            color: _matrixGreen,
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'LIVE',
                      style: GoogleFonts.orbitron(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Jauge d'énergie système
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SYSTEM ENERGY',
                    style: GoogleFonts.orbitron(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '${_energyLevel.toStringAsFixed(1)}%',
                    style: GoogleFonts.orbitron(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _matrixGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: Colors.white.withOpacity(0.1),
                ),
                child: AnimatedFractionallySizedBox(
                  duration: 500.ms,
                  alignment: Alignment.centerLeft,
                  widthFactor: _energyLevel / 100,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: LinearGradient(
                        colors: [
                          _matrixGreen,
                          _cyberBlue,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _matrixGreen.withOpacity(0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Liste des tests en cours
          Column(
            children: _realTimeData.map((test) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Row(
                  children: [
                    // ID du test
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            _cyberBlue.withOpacity(0.3),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Text(
                        test['test_id']!.toString().substring(5),
                        style: GoogleFonts.orbitron(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _cyberBlue,
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Détails du test
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            test['type']!,
                            style: GoogleFonts.orbitron(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            test['status']!,
                            style: GoogleFonts.orbitron(
                              fontSize: 10,
                              color: _neonPink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Progression
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${test['progress']!.toStringAsFixed(0)}%',
                          style: GoogleFonts.orbitron(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _matrixGreen,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'AI: ${test['ai_confidence']}%',
                          style: GoogleFonts.orbitron(
                            fontSize: 9,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.05),
            Colors.white.withOpacity(0.02),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Text(
            'GLOBAL NETWORK STATISTICS',
            style: GoogleFonts.orbitron(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _cyberBlue,
              letterSpacing: 2,
            ),
          ),
          
          const SizedBox(height: 20),
          
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.8,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildStatCard('🌍', 'COUNTRIES SERVED', '47', '+3.2%'),
              _buildStatCard('⚡', 'DAILY TESTS', '8,450', '+12.4%'),
              _buildStatCard('🎯', 'ACCURACY RATE', '99.97%', '±0.01%'),
              _buildStatCard('🤖', 'AI DIAGNOSTICS', '2,150', '+24.7%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String emoji, String title, String value, String change) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.05),
            Colors.white.withOpacity(0.02),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 24),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.orbitron(
                  fontSize: 10,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    value,
                    style: GoogleFonts.orbitron(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    change,
                    style: GoogleFonts.orbitron(
                      fontSize: 10,
                      color: change.contains('+') ? _matrixGreen : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkSpace,
      body: Stack(
        children: [
          // Arrière-plan cybernétique
          _buildCyberBackground(),
          
          // Contenu principal
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                collapsedHeight: 120,
                floating: true,
                pinned: true,
                backgroundColor: Colors.transparent,
                flexibleSpace: _buildNeoHeader(),
                elevation: 0,
              ),
              
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    // Carousel des laboratoires
                    _buildCarouselLabs(),
                    
                    // Indicateurs de carousel
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _worldClassLaboratories.length,
                        (index) => Container(
                          width: _currentLabIndex == index ? 24 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: _currentLabIndex == index
                                ? _cyberBlue
                                : Colors.white.withOpacity(0.3),
                            boxShadow: _currentLabIndex == index
                                ? [
                                    BoxShadow(
                                      color: _cyberBlue.withOpacity(0.5),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : [],
                          ),
                        ),
                      ),
                    ),
                    
                    // Panel temps réel
                    _buildRealTimePanel(),
                    
                    // Statistiques globales
                    _buildGlobalStats(),
                    
                    // Footer
                    Container(
                      margin: const EdgeInsets.all(24),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            'NEO-LAB INTERNATIONAL NETWORK',
                            style: GoogleFonts.orbitron(
                              fontSize: 12,
                              color: Colors.white70,
                              letterSpacing: 3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '© 2024 Quantum Diagnostics Platform v4.2.1',
                            style: GoogleFonts.orbitron(
                              fontSize: 10,
                              color: Colors.white30,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          // Bouton d'action principal
          Positioned(
            bottom: 24,
            right: 24,
            child: FloatingActionButton.extended(
              onPressed: () {},
              backgroundColor: Colors.transparent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: _cyberBlue, width: 2),
              ),
              icon: Icon(
                Iconsax.scan_barcode,
                color: _cyberBlue,
              ),
              label: Text(
                'SCAN PATIENT',
                style: GoogleFonts.orbitron(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _cyberBlue,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    _scanController.dispose();
    _labCarouselController.dispose();
    super.dispose();
  }
}

// ============================================
// CUSTOM PAINTERS POUR EFFETS VISUELS
// ============================================

class _HologramGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _hologramBlue
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;
    
    // Grille horizontale
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }
    
    // Grille verticale
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScanEffectPainter extends CustomPainter {
  final double scanPosition;
  
  _ScanEffectPainter(this.scanPosition);
  
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      colors: [
        _cyberBlue.withOpacity(0.05),
        _cyberBlue.withOpacity(0.2),
        _cyberBlue.withOpacity(0.05),
      ],
    );
    
    final scanLine = Rect.fromLTRB(
      0,
      size.height * scanPosition - 50,
      size.width,
      size.height * scanPosition + 50,
    );
    
    final scanPaint = Paint()
      ..shader = gradient.createShader(scanLine)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    
    canvas.drawRect(scanLine, scanPaint);
  }

  @override
  bool shouldRepaint(covariant _ScanEffectPainter oldDelegate) {
    return scanPosition != oldDelegate.scanPosition;
  }
}