import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';


// Enums et modèles
enum NurseTaskStatus { pending, inProgress, completed, urgent }
enum PatientStatus { stable, monitoring, critical, discharged }
enum ShiftType { morning, afternoon, night }

class NurseTask {
  final String id;
  final String title;
  final String patientName;
  final String patientRoom;
  final DateTime scheduledTime;
  final NurseTaskStatus status;
  final IconData icon;
  final Color color;

  NurseTask({
    required this.id,
    required this.title,
    required this.patientName,
    required this.patientRoom,
    required this.scheduledTime,
    required this.status,
    required this.icon,
    required this.color,
  });
}

class PatientAssignment {
  final String id;
  final String name;
  final String room;
  final int age;
  final String diagnosis;
  final PatientStatus status;
  final List<String> medications;
  final DateTime lastCheck;

  PatientAssignment({
    required this.id,
    required this.name,
    required this.room,
    required this.age,
    required this.diagnosis,
    required this.status,
    required this.medications,
    required this.lastCheck,
  });
}

class ShiftMetric {
  final String label;
  final int value;
  final int target;
  final Color color;
  final IconData icon;

  ShiftMetric({
    required this.label,
    required this.value,
    required this.target,
    required this.color,
    required this.icon,
  });
}

// Effets visuels futuristes
class _NeonGridPainter extends CustomPainter {
  final AnimationController controller;
  

  const _NeonGridPainter({required this.controller});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00D9FF).withOpacity(0.1)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    // Grille néon animée
    for (double i = 0; i < size.width; i += 40) {
      final x = i + sin(controller.value * 2 * pi + i * 0.01) * 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 40) {
      final y = i + cos(controller.value * 2 * pi + i * 0.01) * 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Points lumineux
    final pointPaint = Paint()
      ..color = const Color(0xFF00D9FF).withOpacity(0.3)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 8; i++) {
      final x = size.width * 0.5 + 
                sin(controller.value * 2 * pi + i * 0.5) * size.width * 0.4;
      final y = size.height * 0.3 + 
                cos(controller.value * 2 * pi + i * 0.5) * size.height * 0.2;
      canvas.drawCircle(Offset(x, y), 2, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class UltraModernNurseDashboard extends StatefulWidget {
  const UltraModernNurseDashboard({super.key});

  @override
  State<UltraModernNurseDashboard> createState() => _UltraModernNurseDashboardState();
}

class _UltraModernNurseDashboardState extends State<UltraModernNurseDashboard>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _controller;
  final ScrollController _scrollController = ScrollController();
  int _selectedNavIndex = 0;
  String _selectedLanguage = 'FR';
  bool _isDarkMode = true;
  bool _isLoading = false;
  ShiftType _currentShift = ShiftType.morning;
  String _nurseName = 'Sophie Martin';
  String _hospitalName = 'Hôpital International';
  String _nurseId = 'NRS-7482';

  // Données simulées
  final List<NurseTask> _tasks = [
    NurseTask(
      id: '1',
      title: 'Administration Médicaments',
      patientName: 'Jean Dupont',
      patientRoom: 'Ch. 302',
      scheduledTime: DateTime.now().add(const Duration(minutes: 30)),
      status: NurseTaskStatus.pending,
      icon: Iconsax.health,
      color: const Color(0xFF00D9FF),
    ),
    NurseTask(
      id: '2',
      title: 'Contrôle Tension Artérielle',
      patientName: 'Marie Laurent',
      patientRoom: 'Ch. 415',
      scheduledTime: DateTime.now().add(const Duration(minutes: 45)),
      status: NurseTaskStatus.inProgress,
      icon: Iconsax.activity,
      color: const Color(0xFF10B981),
    ),
    NurseTask(
      id: '3',
      title: 'Changement Pansement',
      patientName: 'Robert Chen',
      patientRoom: 'Ch. 218',
      scheduledTime: DateTime.now().add(const Duration(minutes: 15)),
      status: NurseTaskStatus.urgent,
      icon: Iconsax.health,
      color: const Color(0xFFFF3D71),
    ),
    NurseTask(
      id: '4',
      title: 'Prélèvement Sanguin',
      patientName: 'Alice Bernard',
      patientRoom: 'Ch. 509',
      scheduledTime: DateTime.now().add(const Duration(hours: 1)),
      status: NurseTaskStatus.pending,
      icon: Iconsax.drop,
      color: const Color(0xFF8B5CF6),
    ),
  ];

  final List<PatientAssignment> _patients = [
    PatientAssignment(
      id: 'P-1001',
      name: 'Jean Dupont',
      room: '302',
      age: 68,
      diagnosis: 'Hypertension',
      status: PatientStatus.stable,
      medications: ['Lisinopril', 'Amlodipine'],
      lastCheck: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
    PatientAssignment(
      id: 'P-1002',
      name: 'Marie Laurent',
      room: '415',
      age: 72,
      diagnosis: 'Diabète Type 2',
      status: PatientStatus.monitoring,
      medications: ['Metformin', 'Insulin'],
      lastCheck: DateTime.now().subtract(const Duration(minutes: 45)),
    ),
    PatientAssignment(
      id: 'P-1003',
      name: 'Robert Chen',
      room: '218',
      age: 55,
      diagnosis: 'Post-op Chirurgie',
      status: PatientStatus.critical,
      medications: ['Morphine', 'Antibiotiques'],
      lastCheck: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
  ];

  final List<ShiftMetric> _metrics = [
    ShiftMetric(
      label: 'Patients',
      value: 12,
      target: 15,
      color: const Color(0xFF00D9FF),
      icon: Iconsax.profile_2user,
    ),
    ShiftMetric(
      label: 'Tâches',
      value: 8,
      target: 10,
      color: const Color(0xFF10B981),
      icon: Iconsax.task,
    ),
    ShiftMetric(
      label: 'Médicaments',
      value: 24,
      target: 30,
      color: const Color(0xFF8B5CF6),
      icon: Iconsax.health,
    ),
    ShiftMetric(
      label: 'Alertes',
      value: 3,
      target: 0,
      color: const Color(0xFFFF3D71),
      icon: Iconsax.warning_2,
    ),
  ];

  final Map<String, String> _languageFlags = {
    'FR': '🇫🇷',
    'EN': '🇬🇧',
    'ES': '🇪🇸',
    'AR': '🇸🇦',
    'ZH': '🇨🇳',
    'DE': '🇩🇪',
    'JP': '🇯🇵',
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    WidgetsBinding.instance.addObserver(this);
    
    // Simuler le chargement
    _simulateDataLoad();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _simulateDataLoad() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final timeNow = TimeOfDay.now();
    final isMorning = timeNow.hour >= 6 && timeNow.hour < 14;
    final isAfternoon = timeNow.hour >= 14 && timeNow.hour < 22;
    _currentShift = isMorning ? ShiftType.morning : 
                   isAfternoon ? ShiftType.afternoon : ShiftType.night;

    return Scaffold(
      backgroundColor: _isDarkMode ? const Color(0xFF0A0B0D) : Colors.white,
      body: Stack(
        children: [
          // Arrière-plan futuriste
          _buildNeonBackground(),
          
          // Contenu principal
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Header holographique
              SliverAppBar(
                expandedHeight: 220,
                floating: false,
                pinned: true,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: _buildHolographicHeader(),
                  title: _buildAppBarTitle(),
                ),
                actions: [
                  _buildLanguageSelector(),
                  const SizedBox(width: 12),
                  _buildThemeToggle(),
                  const SizedBox(width: 20),
                ],
              ),

              // Métriques en temps réel
              SliverToBoxAdapter(child: _buildLiveMetrics()),

              // Tâches urgentes
              SliverToBoxAdapter(child: _buildUrgentTasks()),

              // Patients assignés
              SliverToBoxAdapter(child: _buildPatientAssignments()),

              // Quick Actions
              SliverToBoxAdapter(child: _buildQuickActions()),

              // Médicaments à administrer
              SliverToBoxAdapter(child: _buildMedicationSchedule()),

              // Communication équipe
              SliverToBoxAdapter(child: _buildTeamCommunication()),

              // Dernières alertes
              SliverToBoxAdapter(child: _buildRecentAlerts()),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // Boutons flottants
          Positioned(
            bottom: 120,
            right: 20,
            child: Column(
              children: [
                _buildEmergencyButton(),
                const SizedBox(height: 16),
                _buildVoiceNotesButton(),
                const SizedBox(height: 16),
                _buildQuickScanButton(),
              ],
            ),
          ),

          // Overlay de chargement
          if (_isLoading) _buildLoadingOverlay(),
        ],
      ),

      // Navigation bar
      bottomNavigationBar: _buildFuturisticNavBar(),
      
      // Drawer de paramètres
      endDrawer: _buildSettingsDrawer(),
    );
  }

  Widget _buildNeonBackground() {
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
                      const Color(0xFF1A1F2E).withOpacity(0.8),
                      const Color(0xFF0A0B0D).withOpacity(0.95),
                      const Color(0xFF0A0B0D),
                    ]
                  : [
                      const Color(0xFFE3F2FD).withOpacity(0.9),
                      const Color(0xFFF3E5F5).withOpacity(0.95),
                      Colors.white,
                    ],
            ),
          ),
          child: CustomPaint(
            painter: _NeonGridPainter(controller: _controller),
            size: MediaQuery.of(context).size,
          ),
        );
      },
    );
  }

  Widget _buildHolographicHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF00D9FF).withOpacity(0.15),
            Colors.transparent,
          ],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.03),
              Colors.transparent,
            ],
          ),
        ),
        padding: const EdgeInsets.only(top: 100, left: 20, right: 20, bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getShiftGreeting(),
                        style: TextStyle(
                          fontSize: 16,
                          color: _isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _nurseName,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          foreground: Paint()
                            ..shader = LinearGradient(
                              colors: [
                                const Color(0xFF00D9FF),
                                const Color(0xFF8B5CF6),
                              ],
                            ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _hospitalName,
                        style: TextStyle(
                          fontSize: 14,
                          color: _isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildNurseBadge(),
              ],
            ),
            const SizedBox(height: 20),
            _buildShiftIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBarTitle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF00D9FF).withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00D9FF).withOpacity(0.3)),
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
                const SizedBox(width: 8),
                Text(
                  _getLocalizedText('live_tracking'),
                  style: const TextStyle(
                    color: Color(0xFF00D9FF),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Scaffold.of(context).openEndDrawer(),
            icon: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00D9FF), Color(0xFF8B5CF6)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D9FF).withOpacity(0.4),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Iconsax.setting_2, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNurseBadge() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00D9FF).withOpacity(0.2),
            const Color(0xFF8B5CF6).withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          const Icon(Iconsax.health, color: Color(0xFF00D9FF), size: 32),
          const SizedBox(height: 8),
          Text(
            _nurseId,
            style: const TextStyle(
              color: Color(0xFF00D9FF),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            _getLocalizedText('nurse'),
            style: TextStyle(
              color: _isDarkMode ? Colors.white70 : Colors.black54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftIndicator() {
    final shiftColors = {
      ShiftType.morning: const Color(0xFFF59E0B),
      ShiftType.afternoon: const Color(0xFF00D9FF),
      ShiftType.night: const Color(0xFF8B5CF6),
    };
    
    final shiftNames = {
      ShiftType.morning: _getLocalizedText('morning_shift'),
      ShiftType.afternoon: _getLocalizedText('afternoon_shift'),
      ShiftType.night: _getLocalizedText('night_shift'),
    };

    final color = shiftColors[_currentShift]!;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.15),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _currentShift == ShiftType.night ? Iconsax.moon : Iconsax.sun_1,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shiftNames[_currentShift]!,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white : Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_getLocalizedText('shift_ends_at')} ${_getShiftEndTime()}',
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
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_getLocalizedText('remaining')}: 4h 30m',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveMetrics() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _getLocalizedText('live_metrics'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _refreshMetrics,
                icon: const Icon(Iconsax.refresh, color: Color(0xFF00D9FF)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
            itemCount: _metrics.length,
            itemBuilder: (context, index) => _buildMetricCard(_metrics[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(ShiftMetric metric) {
    final percentage = (metric.value / metric.target).clamp(0.0, 1.0);
    
    return Container(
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
        border: Border.all(color: metric.color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: metric.color.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: metric.color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(metric.icon, color: metric.color, size: 20),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: metric.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${metric.value}/${metric.target}',
                    style: TextStyle(
                      color: metric.color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              metric.label,
              style: TextStyle(
                color: _isDarkMode ? Colors.white70 : Colors.black54,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Stack(
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: _isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [metric.color, metric.color.withOpacity(0.7)],
                      ),
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: [
                        BoxShadow(
                          color: metric.color.withOpacity(0.5),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUrgentTasks() {
    final urgentTasks = _tasks.where((t) => t.status == NurseTaskStatus.urgent).toList();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _getLocalizedText('urgent_tasks'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const Spacer(),
              if (urgentTasks.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF3D71).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${urgentTasks.length} ${_getLocalizedText('urgent')}',
                    style: const TextStyle(
                      color: Color(0xFFFF3D71),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (urgentTasks.isEmpty)
            _buildEmptyState(
              Iconsax.task,
              _getLocalizedText('no_urgent_tasks'),
              _getLocalizedText('all_tasks_completed'),
            ),
          if (urgentTasks.isNotEmpty)
            ...urgentTasks.map((task) => _buildTaskCard(task)),
        ],
      ),
    );
  }

  Widget _buildTaskCard(NurseTask task) {
    final statusColors = {
      NurseTaskStatus.pending: const Color(0xFFF59E0B),
      NurseTaskStatus.inProgress: const Color(0xFF00D9FF),
      NurseTaskStatus.completed: const Color(0xFF10B981),
      NurseTaskStatus.urgent: const Color(0xFFFF3D71),
    };
    
    final statusTexts = {
      NurseTaskStatus.pending: _getLocalizedText('pending'),
      NurseTaskStatus.inProgress: _getLocalizedText('in_progress'),
      NurseTaskStatus.completed: _getLocalizedText('completed'),
      NurseTaskStatus.urgent: _getLocalizedText('urgent'),
    };

    final color = statusColors[task.status]!;
    final timeDiff = task.scheduledTime.difference(DateTime.now());
    final timeText = timeDiff.inMinutes < 60 
        ? '${timeDiff.inMinutes} min'
        : '${timeDiff.inHours} h';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(task.icon, color: color, size: 24),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            color: _isDarkMode ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${task.patientName} • ${task.patientRoom}',
              style: TextStyle(
                color: _isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Iconsax.clock, size: 14, color: color),
                const SizedBox(width: 6),
                Text(
                  '${_getLocalizedText('in')} $timeText',
                  style: TextStyle(color: color, fontSize: 12),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusTexts[task.status]!,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          onPressed: () => _completeTask(task),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              task.status == NurseTaskStatus.completed 
                  ? Iconsax.tick_circle 
                  : Iconsax.play_circle,
              color: color,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientAssignments() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _getLocalizedText('patient_assignments'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _viewAllPatients,
                icon: const Icon(Iconsax.eye, color: Color(0xFF00D9FF)),
                label: Text(
                  _getLocalizedText('view_all'),
                  style: const TextStyle(color: Color(0xFF00D9FF)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _patients.length,
              itemBuilder: (context, index) => _buildPatientCard(_patients[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientCard(PatientAssignment patient) {
    final statusColors = {
      PatientStatus.stable: const Color(0xFF10B981),
      PatientStatus.monitoring: const Color(0xFF00D9FF),
      PatientStatus.critical: const Color(0xFFFF3D71),
      PatientStatus.discharged: const Color(0xFF8B5CF6),
    };
    
    final statusIcons = {
      PatientStatus.stable: Iconsax.heart,
      PatientStatus.monitoring: Iconsax.activity,
      PatientStatus.critical: Iconsax.warning_2,
      PatientStatus.discharged: Iconsax.logout,
    };

    final color = statusColors[patient.status]!;
    final timeAgo = _formatTimeAgo(patient.lastCheck);

    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.15),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(statusIcons[patient.status]!, color: color, size: 20),
                ),
                const Spacer(),
                Text(
                  patient.room,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              patient.name,
              style: TextStyle(
                color: _isDarkMode ? Colors.white : Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '${patient.age} ${_getLocalizedText('years')}',
              style: TextStyle(
                color: _isDarkMode ? Colors.white70 : Colors.black54,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                patient.diagnosis,
                style: TextStyle(
                  color: _isDarkMode ? Colors.white70 : Colors.black54,
                  fontSize: 11,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Iconsax.clock, size: 12, color: color),
                const SizedBox(width: 4),
                Text(
                  timeAgo,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (200 * _patients.indexOf(patient)).ms);
  }

  Widget _buildQuickActions() {
    final actions = [
      {
        'icon': Iconsax.health,
        'label': _getLocalizedText('medication'),
        'color': const Color(0xFF00D9FF),
        'badge': '5'
      },
      {
        'icon': Iconsax.receipt_text,
        'label': _getLocalizedText('vital_signs'),
        'color': const Color(0xFF10B981),
        'badge': null
      },
      {
        'icon': Iconsax.document,
        'label': _getLocalizedText('reports'),
        'color': const Color(0xFF8B5CF6),
        'badge': 'New'
      },
      {
        'icon': Iconsax.message,
        'label': _getLocalizedText('team_chat'),
        'color': const Color(0xFFF59E0B),
        'badge': '3'
      },
      {
        'icon': Iconsax.scan_barcode,
        'label': _getLocalizedText('scan_meds'),
        'color': const Color(0xFFFF3D71),
        'badge': null
      },
      {
        'icon': Iconsax.call,
        'label': _getLocalizedText('emergency_call'),
        'color': const Color(0xFF00D9FF),
        'badge': '24/7'
      },
    ];

    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getLocalizedText('quick_actions'),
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
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.9,
            ),
            itemCount: actions.length,
            itemBuilder: (context, index) => _buildActionCard(actions[index], index),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(Map<String, dynamic> action, int index) {
    final color = action['color'] as Color;
    
    return GestureDetector(
      onTap: () => _onActionTap(action['label'] as String),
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
                    action['label'] as String,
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

  Widget _buildMedicationSchedule() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8B5CF6).withOpacity(0.15),
            const Color(0xFF8B5CF6).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.health, color: Color(0xFF8B5CF6), size: 24),
              const SizedBox(width: 12),
              Text(
                _getLocalizedText('medication_schedule'),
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
                  color: const Color(0xFF00D9FF).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_getLocalizedText('next')}: 15 min',
                  style: const TextStyle(
                    color: Color(0xFF00D9FF),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildMedicationItem('Lisinopril', '10mg', '09:00 AM', 'Jean Dupont', 'Ch. 302'),
          _buildMedicationItem('Metformin', '500mg', '10:30 AM', 'Marie Laurent', 'Ch. 415'),
          _buildMedicationItem('Morphine', '5mg', 'ASAP', 'Robert Chen', 'Ch. 218'),
        ],
      ),
    );
  }

  Widget _buildMedicationItem(String med, String dose, String time, String patient, String room) {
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
              color: const Color(0xFF8B5CF6).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Iconsax.health, color: Color(0xFF8B5CF6), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$med • $dose',
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$patient ($room)',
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

  Widget _buildTeamCommunication() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00D9FF).withOpacity(0.15),
            const Color(0xFF00D9FF).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00D9FF).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.message, color: Color(0xFF00D9FF), size: 24),
              const SizedBox(width: 12),
              Text(
                _getLocalizedText('team_communication'),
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
                  color: const Color(0xFFFF3D71).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF3D71),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '3 ${_getLocalizedText('new')}',
                      style: const TextStyle(
                        color: Color(0xFFFF3D71),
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
          _buildMessageItem('Dr. Laurent', 'Nouveau protocole disponible', '2 min'),
          _buildMessageItem('Inf. Bernard', 'Besoin d\'aide en 218', '5 min'),
          _buildMessageItem('Dr. Chen', 'Résultats labo prêts', '15 min'),
        ],
      ),
    );
  }

  Widget _buildMessageItem(String sender, String message, String time) {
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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00D9FF), Color(0xFF8B5CF6)],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                sender[0],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sender,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  message,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: _isDarkMode ? Colors.white70 : Colors.black54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentAlerts() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _getLocalizedText('recent_alerts'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _viewAllAlerts,
                icon: const Icon(Iconsax.notification, color: Color(0xFFFF3D71)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAlertItem('Tension élevée', 'Ch. 218 - Robert Chen', '5 min', true),
          _buildAlertItem('Niveau glucose bas', 'Ch. 415 - Marie Laurent', '12 min', false),
          _buildAlertItem('Pouls irrégulier', 'Ch. 302 - Jean Dupont', '25 min', true),
        ],
      ),
    );
  }

  Widget _buildAlertItem(String title, String location, String time, bool isCritical) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            (isCritical ? const Color(0xFFFF3D71) : const Color(0xFFF59E0B)).withOpacity(0.15),
            (isCritical ? const Color(0xFFFF3D71) : const Color(0xFFF59E0B)).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isCritical ? const Color(0xFFFF3D71) : const Color(0xFFF59E0B)).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isCritical ? const Color(0xFFFF3D71) : const Color(0xFFF59E0B)).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCritical ? Iconsax.warning_2 : Iconsax.info_circle,
              color: isCritical ? const Color(0xFFFF3D71) : const Color(0xFFF59E0B),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  location,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                time,
                style: TextStyle(
                  color: _isDarkMode ? Colors.white70 : Colors.black54,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (isCritical ? const Color(0xFFFF3D71) : const Color(0xFFF59E0B)).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isCritical ? _getLocalizedText('critical') : _getLocalizedText('warning'),
                  style: TextStyle(
                    color: isCritical ? const Color(0xFFFF3D71) : const Color(0xFFF59E0B),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyButton() {
    return FloatingActionButton(
      onPressed: _triggerEmergency,
      backgroundColor: const Color(0xFFFF3D71),
      foregroundColor: Colors.white,
      shape: const CircleBorder(),
      elevation: 12,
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

  Widget _buildVoiceNotesButton() {
    return FloatingActionButton(
      onPressed: _recordVoiceNote,
      backgroundColor: const Color(0xFF00D9FF),
      foregroundColor: Colors.white,
      shape: const CircleBorder(),
      elevation: 8,
      child: const Icon(Iconsax.microphone, size: 24),
    );
  }

  Widget _buildQuickScanButton() {
    return FloatingActionButton(
      onPressed: _quickScan,
      backgroundColor: const Color(0xFF10B981),
      foregroundColor: Colors.white,
      shape: const CircleBorder(),
      elevation: 8,
      child: const Icon(Iconsax.scan_barcode, size: 24),
    );
  }

  Widget _buildFuturisticNavBar() {
    final navItems = [
      {
        'icon': Iconsax.home,
        'label': _getLocalizedText('dashboard'),
        'index': 0,
      },
      {
        'icon': Iconsax.task,
        'label': _getLocalizedText('tasks'),
        'index': 1,
      },
      {
        'icon': Iconsax.profile_2user,
        'label': _getLocalizedText('patients'),
        'index': 2,
      },
      {
        'icon': Iconsax.message,
        'label': _getLocalizedText('messages'),
        'index': 3,
      },
      {
        'icon': Iconsax.export,
        'label': _getLocalizedText('reports'),
        'index': 4,
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF1A1F2E).withOpacity(0.9) : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: navItems.map((item) => _buildNavItem(item)).toList(),
      ),
    );
  }

  Widget _buildNavItem(Map<String, dynamic> item) {
    final isSelected = _selectedNavIndex == item['index'];
    
    return GestureDetector(
      onTap: () => setState(() => _selectedNavIndex = item['index'] as int),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: 300.ms,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: isSelected 
                  ? const LinearGradient(
                      colors: [Color(0xFF00D9FF), Color(0xFF8B5CF6)],
                    )
                  : null,
              shape: BoxShape.circle,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF00D9FF).withOpacity(0.4),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              item['icon'] as IconData,
              color: isSelected ? Colors.white : _isDarkMode ? Colors.white70 : Colors.black54,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item['label'] as String,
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

  Widget _buildLanguageSelector() {
    return GestureDetector(
      onTap: _showLanguageSelector,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isDarkMode ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.1),
          ),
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

  Widget _buildThemeToggle() {
    return GestureDetector(
      onTap: () => setState(() => _isDarkMode = !_isDarkMode),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
          shape: BoxShape.circle,
        ),
        child: Icon(
          _isDarkMode ? Iconsax.sun_1 : Iconsax.moon,
          color: _isDarkMode ? const Color(0xFFF59E0B) : const Color(0xFF8B5CF6),
          size: 22,
        ),
      ),
    );
  }

  Widget _buildSettingsDrawer() {
    return Drawer(
      backgroundColor: _isDarkMode ? const Color(0xFF1A1F2E) : Colors.white,
      width: 300,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00D9FF),
                  const Color(0xFF8B5CF6),
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Iconsax.profile_circle,
                    size: 50,
                    color: Color(0xFF00D9FF),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _nurseName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _hospitalName,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _nurseId,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Iconsax.profile_circle, color: Color(0xFF00D9FF)),
            title: Text(_getLocalizedText('profile'), 
                style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: _navigateToProfile,
          ),
          ListTile(
            leading: const Icon(Iconsax.shield_tick, color: Color(0xFF10B981)),
            title: Text(_getLocalizedText('security'), 
                style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: _navigateToSecurity,
          ),
          ListTile(
            leading: const Icon(Iconsax.notification, color: Color(0xFFF59E0B)),
            title: Text(_getLocalizedText('notifications'), 
                style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            trailing: Switch(
              value: true,
              onChanged: (value) {},
              activeColor: const Color(0xFF00D9FF),
            ),
          ),
          ListTile(
            leading: const Icon(Iconsax.health, color: Color(0xFF8B5CF6)),
            title: Text(_getLocalizedText('medical_protocols'), 
                style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: _navigateToProtocols,
          ),
          ListTile(
            leading: const Icon(Iconsax.information, color: Color(0xFF00D9FF)),
            title: Text(_getLocalizedText('help_support'), 
                style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: _navigateToHelp,
          ),
          const Divider(),
          SwitchListTile(
            title: Text(_getLocalizedText('dark_mode'), 
                style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            value: _isDarkMode,
            onChanged: (value) => setState(() => _isDarkMode = value),
            activeColor: const Color(0xFF00D9FF),
          ),
          ListTile(
            leading: const Icon(Iconsax.logout, color: Color(0xFFFF3D71)),
            title: Text(_getLocalizedText('logout'), 
                style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black)),
            onTap: _logout,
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
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                color: const Color(0xFF00D9FF),
                backgroundColor: const Color(0xFF00D9FF).withOpacity(0.2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _getLocalizedText('loading'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getLocalizedText('sync_data'),
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: const Color(0xFF00D9FF)),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // Méthodes d'assistance
  String _getShiftGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return _getLocalizedText('good_morning');
    if (hour < 18) return _getLocalizedText('good_afternoon');
    return _getLocalizedText('good_evening');
  }

  String _getShiftEndTime() {
    switch (_currentShift) {
      case ShiftType.morning:
        return '14:00';
      case ShiftType.afternoon:
        return '22:00';
      case ShiftType.night:
        return '06:00';
    }
  }

  String _formatTimeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return _getLocalizedText('just_now');
    if (diff.inMinutes < 60) return '${diff.inMinutes} ${_getLocalizedText('min_ago')}';
    if (diff.inHours < 24) return '${diff.inHours} ${_getLocalizedText('hours_ago')}';
    return '${diff.inDays} ${_getLocalizedText('days_ago')}';
  }

  String _getLocalizedText(String key) {
    final translations = {
      'FR': {
        'dashboard': 'Tableau de bord',
        'tasks': 'Tâches',
        'patients': 'Patients',
        'messages': 'Messages',
        'reports': 'Rapports',
        'good_morning': 'Bonjour',
        'good_afternoon': 'Bon après-midi',
        'good_evening': 'Bonsoir',
        'nurse': 'Infirmier(ère)',
        'morning_shift': 'Shift Matin',
        'afternoon_shift': 'Shift Après-midi',
        'night_shift': 'Shift Nuit',
        'shift_ends_at': 'Fin à',
        'remaining': 'Restant',
        'live_tracking': 'Suivi en direct',
        'live_metrics': 'Métriques en direct',
        'urgent_tasks': 'Tâches urgentes',
        'urgent': 'Urgent',
        'no_urgent_tasks': 'Aucune tâche urgente',
        'all_tasks_completed': 'Toutes les tâches sont à jour',
        'pending': 'En attente',
        'in_progress': 'En cours',
        'completed': 'Terminé',
        'in': 'Dans',
        'patient_assignments': 'Patients assignés',
        'view_all': 'Voir tout',
        'years': 'ans',
        'quick_actions': 'Actions rapides',
        'medication': 'Médicaments',
        'vital_signs': 'Signes vitaux',
        'team_chat': 'Chat équipe',
        'scan_meds': 'Scanner médocs',
        'emergency_call': 'Appel urgence',
        'medication_schedule': 'Planification médicamenteuse',
        'next': 'Prochain',
        'team_communication': 'Communication équipe',
        'new': 'Nouveau',
        'recent_alerts': 'Alertes récentes',
        'critical': 'Critique',
        'warning': 'Avertissement',
        'profile': 'Profil',
        'security': 'Sécurité',
        'notifications': 'Notifications',
        'medical_protocols': 'Protocoles médicaux',
        'help_support': 'Aide & Support',
        'dark_mode': 'Mode sombre',
        'logout': 'Déconnexion',
        'loading': 'Chargement...',
        'sync_data': 'Synchronisation des données',
        'just_now': 'À l\'instant',
        'min_ago': 'min',
        'hours_ago': 'h',
        'days_ago': 'j',
      },
      'EN': {
        'dashboard': 'Dashboard',
        'tasks': 'Tasks',
        'patients': 'Patients',
        'messages': 'Messages',
        'reports': 'Reports',
        'good_morning': 'Good morning',
        'good_afternoon': 'Good afternoon',
        'good_evening': 'Good evening',
        'nurse': 'Nurse',
        'morning_shift': 'Morning Shift',
        'afternoon_shift': 'Afternoon Shift',
        'night_shift': 'Night Shift',
        'shift_ends_at': 'Ends at',
        'remaining': 'Remaining',
        'live_tracking': 'Live Tracking',
        'live_metrics': 'Live Metrics',
        'urgent_tasks': 'Urgent Tasks',
        'urgent': 'Urgent',
        'no_urgent_tasks': 'No urgent tasks',
        'all_tasks_completed': 'All tasks are up to date',
        'pending': 'Pending',
        'in_progress': 'In Progress',
        'completed': 'Completed',
        'in': 'In',
        'patient_assignments': 'Patient Assignments',
        'view_all': 'View All',
        'years': 'years',
        'quick_actions': 'Quick Actions',
        'medication': 'Medication',
        'vital_signs': 'Vital Signs',
        'team_chat': 'Team Chat',
        'scan_meds': 'Scan Meds',
        'emergency_call': 'Emergency Call',
        'medication_schedule': 'Medication Schedule',
        'next': 'Next',
        'team_communication': 'Team Communication',
        'new': 'New',
        'recent_alerts': 'Recent Alerts',
        'critical': 'Critical',
        'warning': 'Warning',
        'profile': 'Profile',
        'security': 'Security',
        'notifications': 'Notifications',
        'medical_protocols': 'Medical Protocols',
        'help_support': 'Help & Support',
        'dark_mode': 'Dark Mode',
        'logout': 'Logout',
        'loading': 'Loading...',
        'sync_data': 'Syncing data',
        'just_now': 'Just now',
        'min_ago': 'min ago',
        'hours_ago': 'hours ago',
        'days_ago': 'days ago',
      },
      'ES': {
        'dashboard': 'Panel',
        'tasks': 'Tareas',
        'patients': 'Pacientes',
        'messages': 'Mensajes',
        'reports': 'Informes',
        'good_morning': 'Buenos días',
        'good_afternoon': 'Buenas tardes',
        'good_evening': 'Buenas noches',
        'nurse': 'Enfermero/a',
        'morning_shift': 'Turno Mañana',
        'afternoon_shift': 'Turno Tarde',
        'night_shift': 'Turno Noche',
        'shift_ends_at': 'Termina a',
        'remaining': 'Restante',
        'live_tracking': 'Seguimiento en vivo',
        'live_metrics': 'Métricas en vivo',
        'urgent_tasks': 'Tareas urgentes',
        'urgent': 'Urgente',
        'no_urgent_tasks': 'Sin tareas urgentes',
        'all_tasks_completed': 'Todas las tareas actualizadas',
        'pending': 'Pendiente',
        'in_progress': 'En progreso',
        'completed': 'Completado',
        'in': 'En',
        'patient_assignments': 'Asignaciones de pacientes',
        'view_all': 'Ver todos',
        'years': 'años',
        'quick_actions': 'Acciones rápidas',
        'medication': 'Medicación',
        'vital_signs': 'Signos vitales',
        'team_chat': 'Chat equipo',
        'scan_meds': 'Escanear meds',
        'emergency_call': 'Llamada emergencia',
        'medication_schedule': 'Programa medicación',
        'next': 'Siguiente',
        'team_communication': 'Comunicación equipo',
        'new': 'Nuevo',
        'recent_alerts': 'Alertas recientes',
        'critical': 'Crítico',
        'warning': 'Advertencia',
        'profile': 'Perfil',
        'security': 'Seguridad',
        'notifications': 'Notificaciones',
        'medical_protocols': 'Protocolos médicos',
        'help_support': 'Ayuda & Soporte',
        'dark_mode': 'Modo oscuro',
        'logout': 'Cerrar sesión',
        'loading': 'Cargando...',
        'sync_data': 'Sincronizando datos',
        'just_now': 'Ahora mismo',
        'min_ago': 'min',
        'hours_ago': 'h',
        'days_ago': 'días',
      },
    };

    final langTranslations = translations[_selectedLanguage] ?? translations['EN']!;
    return langTranslations[key] ?? key;
  }

  // Actions
  void _refreshMetrics() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  void _completeTask(NurseTask task) {
    // Implémenter la logique de complétion
  }

  void _viewAllPatients() {
    // Navigation vers la liste complète des patients
  }

  void _onActionTap(String action) {
    // Gérer les actions rapides
  }

  void _triggerEmergency() {
    // Gestion d'urgence
  }

  void _recordVoiceNote() {
    // Enregistrement de note vocale
  }

  void _quickScan() {
    // Scan rapide
  }

  void _viewAllAlerts() {
    // Voir toutes les alertes
  }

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
                _getLocalizedText('select_language'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              ..._languageFlags.keys.map((lang) => ListTile(
                leading: Text(_languageFlags[lang]!, style: const TextStyle(fontSize: 24)),
                title: Text(
                  _getLocalizedText('language_$lang'),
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

  void _navigateToProfile() {}
  void _navigateToSecurity() {}
  void _navigateToProtocols() {}
  void _navigateToHelp() {}
  void _logout() {}
}

// Ajoutez ces méthodes de localisation
extension Localization on String {
  String get language_FR => 'Français';
  String get language_EN => 'English';
  String get language_ES => 'Español';
  String get language_AR => 'العربية';
  String get language_ZH => '中文';
  String get language_DE => 'Deutsch';
  String get language_JP => '日本語';
}