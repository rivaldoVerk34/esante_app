import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Enums et classes auxiliaires
enum HealthStatus { optimal, good, normal, warning, critical }
enum Trend { up, down, stable }
enum AppointmentType { consultation, teleconsultation }
enum AppointmentStatus { confirmed, pending, cancelled }

class HealthMetric {
  final String title;
  final String value;
  final String unit;
  final HealthStatus status;
  final IconData icon;
  final Color color;
  final Trend trend;

  const HealthMetric({
    required this.title,
    required this.value,
    required this.unit,
    required this.status,
    required this.icon,
    required this.color,
    required this.trend,
  });
}

class Appointment {
  final String doctor;
  final String doctorAvatar;
  final String specialty;
  final AppointmentType type;
  final String date;
  final String time;
  final AppointmentStatus status;

  const Appointment({
    required this.doctor,
    required this.doctorAvatar,
    required this.specialty,
    required this.type,
    required this.date,
    required this.time,
    required this.status,
  });
}

// Painter pour l'arrière-plan futuriste
class _FuturisticGridPainter extends CustomPainter {
  final AnimationController controller;

  const _FuturisticGridPainter({required this.controller});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Lignes horizontales
    for (double i = 0; i < size.height; i += 40) {
      final y = i + sin(controller.value * 2 * pi + i * 0.01) * 5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Lignes verticales
    for (double i = 0; i < size.width; i += 40) {
      final x = i + cos(controller.value * 2 * pi + i * 0.01) * 5;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Points de connexion
    final pointPaint = Paint()
      ..color = const Color(0xFF00D9FF).withOpacity(0.3)
      ..style = PaintingStyle.fill;

    for (double i = 0; i < size.width; i += 80) {
      for (double j = 0; j < size.height; j += 80) {
        final x = i + sin(controller.value * 2 * pi + i * 0.01 + j * 0.01) * 20;
        final y = j + cos(controller.value * 2 * pi + i * 0.01 + j * 0.01) * 20;
        canvas.drawCircle(Offset(x, y), 2, pointPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class NeoHealthPatientDashboard extends StatefulWidget {
  const NeoHealthPatientDashboard({super.key});

  @override
  State<NeoHealthPatientDashboard> createState() => _NeoHealthPatientDashboardState();
}

class _NeoHealthPatientDashboardState extends State<NeoHealthPatientDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();
  int _selectedNav = 0;
  double _healthScore = 87.5;
  bool _isDarkMode = true;
  bool _isLoading = true;
  String _selectedLanguage = 'FR';
  String _userName = 'Alexandre';

  final List<String> _languages = ['FR', 'EN', 'ES', 'AR', 'ZH'];
  final Map<String, String> _languageFlags = {
    'FR': '🇫🇷',
    'EN': '🇬🇧',
    'ES': '🇪🇸',
    'AR': '🇸🇦',
    'ZH': '🇨🇳',
  };

  final List<Appointment> _appointments = [
    Appointment(
      doctor: 'Dr. Sophie Martin',
      doctorAvatar: '👩‍⚕️',
      specialty: 'Cardiologie',
      type: AppointmentType.teleconsultation,
      date: 'Aujourd\'hui',
      time: '15:30',
      status: AppointmentStatus.confirmed,
    ),
    Appointment(
      doctor: 'Dr. Jean Dupont',
      doctorAvatar: '👨‍⚕️',
      specialty: 'Dermatologie',
      type: AppointmentType.consultation,
      date: 'Demain',
      time: '10:00',
      status: AppointmentStatus.confirmed,
    ),
    Appointment(
      doctor: 'Dr. Marie Laurent',
      doctorAvatar: '👩‍⚕️',
      specialty: 'Nutrition',
      type: AppointmentType.teleconsultation,
      date: '12 Déc',
      time: '14:00',
      status: AppointmentStatus.pending,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
    
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
      ),
    );
    
    // Simuler le chargement des données
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isDarkMode ? const Color(0xFF0B0E11) : Colors.white,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Arrière-plan futuriste
          _buildDynamicBackground(),
          
          // Contenu principal
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Header avec Glassmorphism
              SliverAppBar(
                expandedHeight: 180,
                floating: false,
                pinned: true,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  title: _buildHeader(),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: _isDarkMode
                            ? [
                                Colors.black.withOpacity(0.8),
                                Colors.transparent,
                              ]
                            : [
                                Colors.white.withOpacity(0.9),
                                Colors.transparent,
                              ],
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withOpacity(0.05),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Score de santé avec AI
              SliverToBoxAdapter(
                child: _buildAIAnalysisCard(),
              ),

              // Métriques de santé temps réel
              SliverToBoxAdapter(
                child: _buildRealTimeHealthMetrics(),
              ),

              // Actions intelligentes
              SliverToBoxAdapter(
                child: _buildSmartQuickActions(),
              ),

              // Rendez-vous avec carte
              SliverToBoxAdapter(
                child: _buildAppointmentsSection(),
              ),

              // Médicaments et rappels
              SliverToBoxAdapter(
                child: _buildMedicationReminders(),
              ),

              // Conseils IA personnalisés
              SliverToBoxAdapter(
                child: _buildPersonalizedHealthTips(),
              ),

              // Dossiers médicaux
              SliverToBoxAdapter(
                child: _buildMedicalRecords(),
              ),

              // Tableau de bord nutrition
              SliverToBoxAdapter(
                child: _buildNutritionDashboard(),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 120),
              ),
            ],
          ),

          // Boutons flottants intelligents
          Positioned(
            bottom: 100,
            right: 20,
            child: Column(
              children: [
                _buildEmergencyFAB(),
                const SizedBox(height: 16),
                _buildVoiceAssistantFAB(),
              ],
            ),
          ),

          // Indicateur de chargement
          if (_isLoading) _buildLoadingOverlay(),
        ],
      ),

      // Navigation bottom futuriste
      bottomNavigationBar: _buildFuturisticNavBar(),
      
      // Drawer avec toutes les options
      endDrawer: _buildSettingsDrawer(),
    );
  }

  Widget _buildDynamicBackground() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(
                sin(_controller.value * 2 * pi) * 0.2,
                cos(_controller.value * 2 * pi) * 0.2,
              ),
              radius: 2.0,
              colors: _isDarkMode
                  ? [
                      const Color(0xFF1A2332).withOpacity(0.8),
                      const Color(0xFF0B0E11).withOpacity(0.9),
                      const Color(0xFF0B0E11),
                    ]
                  : [
                      const Color(0xFFE3F2FD).withOpacity(0.8),
                      const Color(0xFFF3E5F5).withOpacity(0.9),
                      Colors.white,
                    ],
            ),
          ),
          child: CustomPaint(
            painter: _FuturisticGridPainter(controller: _controller),
            size: MediaQuery.of(context).size,
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getGreetingMessage(),
                  style: TextStyle(
                    fontSize: 16,
                    color: _isDarkMode ? Colors.white70 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _userName,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                _buildLocationIndicator(),
              ],
            ),
          ),
          Column(
            children: [
              _buildUserAvatar(),
              const SizedBox(height: 8),
              _buildLanguageSelector(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserAvatar() {
    return GestureDetector(
      onTap: () => Scaffold.of(context).openEndDrawer(),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00D9FF), Color(0xFF0099FF)],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00D9FF).withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Iconsax.profile_circle,
            color: Colors.white,
            size: 30,
          ),
        ),
      ).animate(
        onPlay: (controller) => controller.repeat(reverse: true),
      ).scale(
        begin: const Offset(1, 1),
        end: const Offset(1.05, 1.05),
        duration: 2.seconds,
        curve: Curves.easeInOut,
      ),
    );
  }

  Widget _buildLocationIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Iconsax.location, size: 14, color: Color(0xFF00D9FF)),
          const SizedBox(width: 6),
          Text(
            'Paris, France',
            style: TextStyle(
              fontSize: 12,
              color: _isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return GestureDetector(
      onTap: _showLanguageSelector,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _languageFlags[_selectedLanguage] ?? '🌐',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 6),
            Text(
              _selectedLanguage,
              style: TextStyle(
                fontSize: 12,
                color: _isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIAnalysisCard() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GlassmorphicContainer(
        width: double.infinity,
        height: 180,
        borderRadius: 20,
        blur: 20,
        alignment: Alignment.center,
        border: 2,
        linearGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _isDarkMode
              ? [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                ]
              : [
                  Colors.black.withOpacity(0.05),
                  Colors.black.withOpacity(0.02),
                ],
        ),
        borderGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF00D9FF).withOpacity(0.5),
            const Color(0xFF00D9FF).withOpacity(0.1),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Iconsax.cpu, color: Color(0xFF8B5CF6), size: 24),
                  const SizedBox(width: 12),
                  Text(
                    _t('health_ai_score'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _t('ai_analyzed'),
                      style: const TextStyle(
                        color: Color(0xFF8B5CF6),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: CircularProgressIndicator(
                            value: _healthScore / 100,
                            strokeWidth: 10,
                            backgroundColor: _isDarkMode
                                ? Colors.white.withOpacity(0.1)
                                : Colors.black.withOpacity(0.1),
                            valueColor: AlwaysStoppedAnimation(
                              _healthScore >= 80
                                  ? const Color(0xFF10B981)
                                  : _healthScore >= 60
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFFF3D71),
                            ),
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _pulseAnimation.value,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${_healthScore.toInt()}%',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: _isDarkMode ? Colors.white : Colors.black,
                                    ),
                                  ),
                                  Text(
                                    _getHealthStatus(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _isDarkMode ? Colors.white70 : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAIIndicator('Sleep Quality', 85, const Color(0xFF10B981)),
                          _buildAIIndicator('Stress Level', 45, const Color(0xFFF59E0B)),
                          _buildAIIndicator('Activity', 92, const Color(0xFF00D9FF)),
                          _buildAIIndicator('Nutrition', 78, const Color(0xFF8B5CF6)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAIIndicator(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: _isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
              const Spacer(),
              Text(
                '$value%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: _isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              widthFactor: value / 100,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRealTimeHealthMetrics() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _t('realtime_metrics'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D9FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF00D9FF),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _t('live'),
                      style: const TextStyle(
                        color: Color(0xFF00D9FF),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _pageController,
              itemCount: 2,
              itemBuilder: (context, pageIndex) {
                return _buildMetricsGrid(pageIndex);
              },
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(2, (index) {
                return Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _pageController.hasClients && 
                          ((_pageController.page ?? 0.0).round()) == index
                        ? const Color(0xFF00D9FF)
                        : Colors.grey.withOpacity(0.3),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(int pageIndex) {
    final metrics = [
      HealthMetric(
        title: _t('heart_rate'),
        value: '72',
        unit: 'BPM',
        status: HealthStatus.optimal,
        icon: Iconsax.heart,
        color: const Color(0xFFFF3D71),
        trend: Trend.up,
      ),
      HealthMetric(
        title: _t('blood_pressure'),
        value: '120/80',
        unit: 'mmHg',
        status: HealthStatus.normal,
        icon: Iconsax.activity,
        color: const Color(0xFF00D9FF),
        trend: Trend.stable,
      ),
      HealthMetric(
        title: _t('glucose'),
        value: '95',
        unit: 'mg/dL',
        status: HealthStatus.normal,
        icon: Iconsax.drop,
        color: const Color(0xFF10B981),
        trend: Trend.down,
      ),
      HealthMetric(
        title: _t('oxygen'),
        value: '98',
        unit: '% SpO2',
        status: HealthStatus.optimal,
        icon: Iconsax.wind,
        color: const Color(0xFF8B5CF6),
        trend: Trend.stable,
      ),
    ];

    final start = pageIndex * 2;
    final end = min(start + 2, metrics.length);
    final pageMetrics = metrics.sublist(start, end);

    return Column(
      children: [
        ...pageMetrics.map((metric) => _buildHealthMetricCard(metric)),
      ],
    );
  }

  Widget _buildHealthMetricCard(HealthMetric metric) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            metric.color.withOpacity(0.15),
            metric.color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: metric.color.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: metric.color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: metric.color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(metric.icon, color: metric.color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.title,
                  style: TextStyle(
                    fontSize: 14,
                    color: _isDarkMode ? Colors.white70 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${metric.value} ${metric.unit}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      _getTrendIcon(metric.trend),
                      color: metric.color,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getStatusColor(metric.status).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _getStatusText(metric.status),
              style: TextStyle(
                color: _getStatusColor(metric.status),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('smart_actions'),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.9,
            ),
            itemCount: 8,
            itemBuilder: (context, index) {
              return _buildSmartActionCard(index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSmartActionCard(int index) {
    final actions = [
      {
        'title': _t('video_consultation'),
        'icon': Iconsax.video,
        'color': const Color(0xFF00D9FF),
        'badge': 'AI'
      },
      {
        'title': _t('book_appointment'),
        'icon': Iconsax.calendar_add,
        'color': const Color(0xFF10B981),
        'badge': null
      },
      {
        'title': _t('e_prescription'),
        'icon': Iconsax.note_text,
        'color': const Color(0xFF8B5CF6),
        'badge': 'New'
      },
      {
        'title': _t('pharmacy'),
        'icon': Iconsax.shop,
        'color': const Color(0xFFF59E0B),
        'badge': null
      },
      {
        'title': _t('lab_results'),
        'icon': Iconsax.health,
        'color': const Color(0xFFFF3D71),
        'badge': '3'
      },
      {
        'title': _t('telemedicine'),
        'icon': Iconsax.message,
        'color': const Color(0xFF00D9FF),
        'badge': null
      },
      {
        'title': _t('health_tracker'),
        'icon': Iconsax.activity,
        'color': const Color(0xFF10B981),
        'badge': null
      },
      {
        'title': _t('emergency'),
        'icon': Iconsax.warning_2,
        'color': const Color(0xFFFF3D71),
        'badge': '24/7'
      },
    ];

    final action = actions[index];
    final color = action['color'] as Color;

    return GestureDetector(
      onTap: () => _onSmartActionTap(index),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.2),
              color.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            if (action['badge'] != null)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    action['badge'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.7)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    action['icon'] as IconData,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    action['title'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _isDarkMode ? Colors.white : Colors.black,
                      height: 1.2,
                    ),
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ).animate().slideY(
        begin: 0.3,
        duration: (index * 100 + 300).ms,
        curve: Curves.easeOutBack,
      ),
    );
  }

  Widget _buildAppointmentsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _t('upcoming_appointments'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _scheduleNewAppointment,
                icon: const Icon(Iconsax.add_circle, color: Color(0xFF00D9FF)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._appointments.map((appointment) => _buildAppointmentCard(appointment)),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(Appointment appointment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _isDarkMode
            ? Colors.white.withOpacity(0.05)
            : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: appointment.type == AppointmentType.teleconsultation
                  ? const [Color(0xFF00D9FF), Color(0xFF0099FF)]
                  : const [Color(0xFF10B981), Color(0xFF059669)],
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              appointment.doctorAvatar,
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
        title: Text(
          appointment.doctor,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appointment.specialty,
              style: TextStyle(
                color: _isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  appointment.type == AppointmentType.teleconsultation
                      ? Iconsax.video
                      : Iconsax.hospital,
                  size: 16,
                  color: const Color(0xFF00D9FF),
                ),
                const SizedBox(width: 6),
                Text(
                  '${appointment.date} • ${appointment.time}',
                  style: const TextStyle(
                    color: Color(0xFF00D9FF),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Iconsax.location,
                  size: 14,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  appointment.type == AppointmentType.teleconsultation
                      ? _t('remote')
                      : 'Clinique Paris',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getAppointmentStatusColor(appointment.status).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getAppointmentStatusText(appointment.status),
                style: TextStyle(
                  color: _getAppointmentStatusColor(appointment.status),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (appointment.type == AppointmentType.teleconsultation)
              TextButton(
                onPressed: () => _joinVideoConsultation(appointment),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(
                  _t('join'),
                  style: const TextStyle(
                    color: Color(0xFF00D9FF),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationReminders() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFF59E0B).withOpacity(0.15),
            const Color(0xFFF59E0B).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.medical_services, color: Color(0xFFF59E0B), size: 24),
              const SizedBox(width: 12),
              Text(
                _t('medication_reminders'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _addMedication,
                child: Text(
                  _t('add'),
                  style: const TextStyle(color: Color(0xFFF59E0B)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildMedicationItem('Aspirin', '100mg', '09:00', 'Daily'),
          _buildMedicationItem('Metformin', '500mg', '13:00', 'With meals'),
          _buildMedicationItem('Levothyroxine', '50mcg', '07:00', 'Empty stomach'),
        ],
      ),
    );
  }

  Widget _buildMedicationItem(String name, String dosage, String time, String notes) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.medication, color: Color(0xFFF59E0B), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$dosage • $notes',
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              time,
              style: const TextStyle(
                color: Color(0xFF10B981),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalizedHealthTips() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF10B981).withOpacity(0.15),
            const Color(0xFF10B981).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.health, color: Color(0xFF10B981), size: 24),
              const SizedBox(width: 12),
              Text(
                _t('personalized_advice'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _t('ai_powered'),
                  style: const TextStyle(
                    color: Color(0xFF8B5CF6),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildHealthTipItem(
            '💧',
            _t('tip_hydration'),
            'Based on your activity level',
          ),
          _buildHealthTipItem(
            '🚶',
            _t('tip_exercise'),
            '30min walking recommended today',
          ),
          _buildHealthTipItem(
            '😴',
            _t('tip_sleep'),
            '7-8 hours for optimal recovery',
          ),
          _buildHealthTipItem(
            '🥗',
            _t('tip_nutrition'),
            'Increase fiber intake for better digestion',
          ),
        ],
      ),
    );
  }

  Widget _buildHealthTipItem(String emoji, String text, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalRecords() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('medical_records'),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: 6,
            itemBuilder: (context, index) {
              return _buildRecordItem(index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecordItem(int index) {
    final records = [
      {'icon': Iconsax.document, 'label': _t('lab_results'), 'color': const Color(0xFF00D9FF)},
      {'icon': Iconsax.receipt_item, 'label': _t('prescriptions'), 'color': const Color(0xFF10B981)},
      {'icon': Iconsax.hospital, 'label': _t('vaccinations'), 'color': const Color(0xFF8B5CF6)},
      {'icon': Iconsax.activity, 'label': _t('allergies'), 'color': const Color(0xFFF59E0B)},
      {'icon': Iconsax.heart, 'label': _t('conditions'), 'color': const Color(0xFFFF3D71)},
      {'icon': Iconsax.profile_2user, 'label': _t('family_history'), 'color': const Color(0xFF8B5CF6)},
    ];

    final record = records[index];
    final color = record['color'] as Color;

    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(record['icon'] as IconData, color: color, size: 24),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              record['label'] as String,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _isDarkMode ? Colors.white : Colors.black,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionDashboard() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF10B981).withOpacity(0.15),
            const Color(0xFF10B981).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.restaurant, color: Color(0xFF10B981), size: 24),
              const SizedBox(width: 12),
              Text(
                _t('nutrition_tracker'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _logFood,
                icon: const Icon(Iconsax.add, color: Color(0xFF10B981)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildNutritionProgress('Calories', 1200, 2000, const Color(0xFFFF3D71)),
          _buildNutritionProgress('Protein', 45, 60, const Color(0xFF00D9FF)),
          _buildNutritionProgress('Carbs', 180, 250, const Color(0xFFF59E0B)),
          _buildNutritionProgress('Fiber', 20, 30, const Color(0xFF10B981)),
        ],
      ),
    );
  }

  Widget _buildNutritionProgress(String label, int current, int target, Color color) {
    final percentage = (current / target).clamp(0.0, 1.0);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: _isDarkMode ? Colors.white70 : Colors.black54,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Text(
                '$current / $target',
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: _isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              widthFactor: percentage,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyFAB() {
    return FloatingActionButton(
      onPressed: _triggerEmergency,
      backgroundColor: const Color(0xFFFF3D71),
      foregroundColor: Colors.white,
      shape: const CircleBorder(),
      elevation: 8,
      child: const Icon(Iconsax.warning_2, size: 24),
    ).animate(
      onPlay: (controller) => controller.repeat(reverse: true),
    ).scale(
      duration: 1.seconds,
      curve: Curves.easeInOut,
    ).then().shake(
      duration: 500.ms,
      hz: 4,
    );
  }

  Widget _buildVoiceAssistantFAB() {
    return FloatingActionButton(
      onPressed: _activateVoiceAssistant,
      backgroundColor: const Color(0xFF00D9FF),
      foregroundColor: Colors.white,
      shape: const CircleBorder(),
      elevation: 8,
      child: const Icon(Iconsax.microphone, size: 24),
    ).animate().fadeIn();
  }

  Widget _buildFuturisticNavBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF1A1F2E).withOpacity(0.9) : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Iconsax.home, _t('home'), 0),
          _buildNavItem(Iconsax.calendar, _t('appointments'), 1),
          _buildNavItem(Iconsax.health, _t('health'), 2),
          _buildNavItem(Iconsax.message, _t('messages'), 3),
          _buildNavItem(Iconsax.setting_2, _t('settings'), 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedNav == index;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedNav = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF00D9FF).withOpacity(0.2) : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isSelected ? const Color(0xFF00D9FF) : _isDarkMode ? Colors.white70 : Colors.black54,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isSelected ? const Color(0xFF00D9FF) : _isDarkMode ? Colors.white70 : Colors.black54,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsDrawer() {
    return Drawer(
      backgroundColor: _isDarkMode ? const Color(0xFF1A1F2E) : Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00D9FF),
                  const Color(0xFF0099FF),
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Iconsax.profile_circle,
                    size: 50,
                    color: const Color(0xFF00D9FF),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Premium Member',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Iconsax.profile_circle, color: Color(0xFF00D9FF)),
            title: Text(_t('profile'), style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: () => _navigateToProfile(),
          ),
          ListTile(
            leading: const Icon(Iconsax.setting_2, color: Color(0xFF10B981)),
            title: Text(_t('settings'), style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: () => _navigateToSettings(),
          ),
          ListTile(
            leading: const Icon(Iconsax.shield_tick, color: Color(0xFF8B5CF6)),
            title: Text(_t('privacy_security'), style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: () => _navigateToPrivacy(),
          ),
          ListTile(
            leading: const Icon(Icons.help, color: Color(0xFFF59E0B)),
            title: Text(_t('help_support'), style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: () => _navigateToHelp(),
          ),
          ListTile(
            leading: const Icon(Iconsax.logout, color: Color(0xFFFF3D71)),
            title: Text(_t('logout'), style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: _logout,
          ),
          const Divider(),
          SwitchListTile(
            title: Text(_t('dark_mode'), style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            value: _isDarkMode,
            onChanged: (value) => setState(() => _isDarkMode = value),
            activeColor: const Color(0xFF00D9FF),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: Color(0xFF00D9FF),
              strokeWidth: 4,
            ),
            const SizedBox(height: 20),
            Text(
              _t('loading_data'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Méthodes d'assistance
  String _getGreetingMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) return _t('good_morning');
    if (hour < 18) return _t('good_afternoon');
    return _t('good_evening');
  }

  String _getHealthStatus() {
    if (_healthScore >= 90) return _t('excellent_health');
    if (_healthScore >= 80) return _t('very_good_health');
    if (_healthScore >= 70) return _t('good_health');
    if (_healthScore >= 60) return _t('fair_health');
    return _t('needs_attention');
  }

  IconData _getTrendIcon(Trend trend) {
    switch (trend) {
      case Trend.up:
        return Iconsax.arrow_up_3;
      case Trend.down:
        return Iconsax.arrow_down;
      case Trend.stable:
      return Iconsax.arrow_right_3;
    }
  }

  Color _getStatusColor(HealthStatus status) {
    switch (status) {
      case HealthStatus.optimal:
        return const Color(0xFF10B981);
      case HealthStatus.good:
        return const Color(0xFF10B981);
      case HealthStatus.normal:
        return const Color(0xFF00D9FF);
      case HealthStatus.warning:
        return const Color(0xFFF59E0B);
      case HealthStatus.critical:
        return const Color(0xFFFF3D71);
    }
  }

  String _getStatusText(HealthStatus status) {
    switch (status) {
      case HealthStatus.optimal:
        return 'Optimal';
      case HealthStatus.good:
        return 'Good';
      case HealthStatus.normal:
        return 'Normal';
      case HealthStatus.warning:
        return 'Warning';
      case HealthStatus.critical:
        return 'Critical';
    }
  }

  Color _getAppointmentStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.confirmed:
        return const Color(0xFF10B981);
      case AppointmentStatus.pending:
        return const Color(0xFFF59E0B);
      case AppointmentStatus.cancelled:
        return const Color(0xFFFF3D71);
    }
  }

  String _getAppointmentStatusText(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
    }
  }

  String _t(String key) {
    final translations = {
      'FR': {
        'select_language': 'Sélectionnez la langue',
        'good_morning': 'Bonjour',
        'good_afternoon': 'Bon après-midi',
        'good_evening': 'Bonsoir',
        'health_ai_score': 'Score de Santé IA',
        'ai_analyzed': 'Analysé par IA',
        'excellent_health': 'Excellent',
        'very_good_health': 'Très bon',
        'good_health': 'Bon',
        'fair_health': 'Moyen',
        'needs_attention': 'À surveiller',
        'realtime_metrics': 'Métriques Temps Réel',
        'live': 'EN DIRECT',
        'heart_rate': 'Rythme Cardiaque',
        'blood_pressure': 'Pression Artérielle',
        'glucose': 'Glucose',
        'oxygen': 'Oxygène',
        'smart_actions': 'Actions Intelligentes',
        'video_consultation': 'Visio Consultation',
        'book_appointment': 'Prendre RDV',
        'e_prescription': 'Ordonnance Électronique',
        'pharmacy': 'Pharmacie',
        'lab_results': 'Résultats Labo',
        'telemedicine': 'Télémédecine',
        'health_tracker': 'Suivi Santé',
        'emergency': 'Urgence',
        'upcoming_appointments': 'Rendez-vous à venir',
        'remote': 'À distance',
        'join': 'Rejoindre',
        'medication_reminders': 'Rappels Médicaments',
        'add': 'Ajouter',
        'personalized_advice': 'Conseils Personnalisés',
        'ai_powered': 'Alimenté par IA',
        'tip_hydration': 'Hydratation optimale : Buvez 2L d\'eau',
        'tip_exercise': 'Activité physique quotidienne recommandée',
        'tip_sleep': 'Sommeil réparateur essentiel',
        'tip_nutrition': 'Nutrition équilibrée pour la santé',
        'medical_records': 'Dossiers Médicaux',
        // ignore: equal_keys_in_map
        'lab_results': 'Résultats Labo',
        'prescriptions': 'Ordonnances',
        'vaccinations': 'Vaccinations',
        'allergies': 'Allergies',
        'conditions': 'Conditions',
        'family_history': 'Antécédents Familiaux',
        'nutrition_tracker': 'Suivi Nutrition',
        'home': 'Accueil',
        'appointments': 'Rendez-vous',
        'health': 'Santé',
        'messages': 'Messages',
        'settings': 'Paramètres',
        'profile': 'Profil',
        'privacy_security': 'Confidentialité & Sécurité',
        'help_support': 'Aide & Support',
        'logout': 'Déconnexion',
        'dark_mode': 'Mode Sombre',
        'loading_data': 'Chargement de vos données...',
      },
      'EN': {
        'select_language': 'Select Language',
        'good_morning': 'Good morning',
        'good_afternoon': 'Good afternoon',
        'good_evening': 'Good evening',
        'health_ai_score': 'AI Health Score',
        'ai_analyzed': 'AI Analyzed',
        'excellent_health': 'Excellent',
        'very_good_health': 'Very Good',
        'good_health': 'Good',
        'fair_health': 'Fair',
        'needs_attention': 'Needs Attention',
        'realtime_metrics': 'Real-time Metrics',
        'live': 'LIVE',
        'heart_rate': 'Heart Rate',
        'blood_pressure': 'Blood Pressure',
        'glucose': 'Glucose',
        'oxygen': 'Oxygen',
        'smart_actions': 'Smart Actions',
        'video_consultation': 'Video Consultation',
        'book_appointment': 'Book Appointment',
        'e_prescription': 'E-Prescription',
        'pharmacy': 'Pharmacy',
        'lab_results': 'Lab Results',
        'telemedicine': 'Telemedicine',
        'health_tracker': 'Health Tracker',
        'emergency': 'Emergency',
        'upcoming_appointments': 'Upcoming Appointments',
        'remote': 'Remote',
        'join': 'Join',
        'medication_reminders': 'Medication Reminders',
        'add': 'Add',
        'personalized_advice': 'Personalized Advice',
        'ai_powered': 'AI Powered',
        'tip_hydration': 'Optimal hydration: Drink 2L water',
        'tip_exercise': 'Daily physical activity recommended',
        'tip_sleep': 'Restorative sleep essential',
        'tip_nutrition': 'Balanced nutrition for health',
        'medical_records': 'Medical Records',
        // ignore: equal_keys_in_map
        'lab_results': 'Lab Results',
        'prescriptions': 'Prescriptions',
        'vaccinations': 'Vaccinations',
        'allergies': 'Allergies',
        'conditions': 'Conditions',
        'family_history': 'Family History',
        'nutrition_tracker': 'Nutrition Tracker',
        'home': 'Home',
        'appointments': 'Appointments',
        'health': 'Health',
        'messages': 'Messages',
        'settings': 'Settings',
        'profile': 'Profile',
        'privacy_security': 'Privacy & Security',
        'help_support': 'Help & Support',
        'logout': 'Logout',
        'dark_mode': 'Dark Mode',
        'loading_data': 'Loading your data...',
      },
      'ES': {
        'select_language': 'Seleccionar idioma',
        'good_morning': 'Buenos días',
        'good_afternoon': 'Buenas tardes',
        'good_evening': 'Buenas noches',
        'health_ai_score': 'Puntuación de Salud IA',
        'ai_analyzed': 'Analizado por IA',
        'excellent_health': 'Excelente',
        'very_good_health': 'Muy bueno',
        'good_health': 'Bueno',
        'fair_health': 'Regular',
        'needs_attention': 'Necesita atención',
        'realtime_metrics': 'Métricas en Tiempo Real',
        'live': 'EN VIVO',
        'heart_rate': 'Frecuencia Cardíaca',
        'blood_pressure': 'Presión Arterial',
        'glucose': 'Glucosa',
        'oxygen': 'Oxígeno',
        'smart_actions': 'Acciones Inteligentes',
        'video_consultation': 'Consulta por Video',
        'book_appointment': 'Reservar Cita',
        'e_prescription': 'Receta Electrónica',
        'pharmacy': 'Farmacia',
        'lab_results': 'Resultados de Laboratorio',
        'telemedicine': 'Telemedicina',
        'health_tracker': 'Seguimiento de Salud',
        'emergency': 'Emergencia',
        'upcoming_appointments': 'Próximas Citas',
        'remote': 'Remoto',
        'join': 'Unirse',
        'medication_reminders': 'Recordatorios de Medicación',
        'add': 'Agregar',
        'personalized_advice': 'Consejos Personalizados',
        'ai_powered': 'Con IA',
        'tip_hydration': 'Hidratación óptima: Bebe 2L de agua',
        'tip_exercise': 'Actividad física diaria recomendada',
        'tip_sleep': 'Sueño reparador esencial',
        'tip_nutrition': 'Nutrición equilibrada para la salud',
        'medical_records': 'Registros Médicos',
        // ignore: equal_keys_in_map
        'lab_results': 'Resultados Lab',
        'prescriptions': 'Recetas',
        'vaccinations': 'Vacunas',
        'allergies': 'Alergias',
        'conditions': 'Condiciones',
        'family_history': 'Historial Familiar',
        'nutrition_tracker': 'Seguimiento Nutrición',
        'home': 'Inicio',
        'appointments': 'Citas',
        'health': 'Salud',
        'messages': 'Mensajes',
        'settings': 'Configuración',
        'profile': 'Perfil',
        'privacy_security': 'Privacidad & Seguridad',
        'help_support': 'Ayuda & Soporte',
        'logout': 'Cerrar Sesión',
        'dark_mode': 'Modo Oscuro',
        'loading_data': 'Cargando sus datos...',
      },
    };

    final langTranslations = translations[_selectedLanguage];
    if (langTranslations == null || !langTranslations.containsKey(key)) {
      return key; // Retourner la clé comme fallback
    }
    return langTranslations[key]!;
  }

  String _getLanguageName(String code) {
    final names = {
      'FR': 'Français',
      'EN': 'English',
      'ES': 'Español',
      'AR': 'العربية',
      'ZH': '中文',
    };
    return names[code] ?? code;
  }

  // Actions
  void _showLanguageSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _isDarkMode ? const Color(0xFF1A1F2E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Language',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              ..._languages.map((lang) => ListTile(
                leading: Text(_languageFlags[lang] ?? '🌐', style: const TextStyle(fontSize: 24)),
                title: Text(
                  _getLanguageName(lang),
                  style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black),
                ),
                trailing: _selectedLanguage == lang
                    ? const Icon(Icons.check, color: Color(0xFF00D9FF))
                    : null,
                onTap: () {
                  setState(() => _selectedLanguage = lang);
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        );
      },
    );
  }

  void _onSmartActionTap(int index) {
    // Implémentez les actions ici
    print('Action tapped: $index');
  }

  void _scheduleNewAppointment() {
    // Navigation pour prendre rendez-vous
  }

  void _joinVideoConsultation(Appointment appointment) {
    // Rejoindre une consultation vidéo
  }

  void _addMedication() {
    // Ajouter un médicament
  }

  void _logFood() {
    // Enregistrer un repas
  }

  void _triggerEmergency() {
    // Gestion d'urgence
  }

  void _activateVoiceAssistant() {
    // Assistant vocal
  }

  void _navigateToProfile() {
    // Navigation profil
  }

  void _navigateToSettings() {
    // Navigation paramètres
  }

  void _navigateToPrivacy() {
    // Navigation confidentialité
  }

  void _navigateToHelp() {
    // Navigation aide
  }

  void _logout() {
    // Déconnexion
  }
}