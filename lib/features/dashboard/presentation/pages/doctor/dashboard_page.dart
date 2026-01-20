import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sante_afrique/core/providers/auth_provider.dart';
import 'package:sante_afrique/core/providers/locale_provider.dart';
import 'package:sante_afrique/core/widgets/error_view.dart';
import 'package:sante_afrique/core/widgets/nurse_dashboard.dart';
import 'package:sante_afrique/core/widgets/shimmers.dart';
import 'package:sante_afrique/features/auth/presentation/pages/login_page.dart';
import 'package:sante_afrique/features/consultation/Visio-Consultation.dart';
import 'package:sante_afrique/features/consultation/presentation/pages/Pharmacie%20Connecte%CC%81e.dart';
import 'package:sante_afrique/features/dashboard/presentation/pages/doctor/dashboard_provider.dart' as dash;
import 'package:sante_afrique/features/dashboard/presentation/pages/patient/patient_dashboard.dart' 
  as patient_dashboard;
import 'package:sante_afrique/features/dashboard/unauthorized_page.dart';
import 'package:sante_afrique/l10n/app_localizations.dart';
import 'package:sante_afrique/core/models/enums.dart' as enums;


class MediWorldApp extends ConsumerWidget {
  const MediWorldApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    
    return MaterialApp(
      title: 'MediWorld Ultra',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00D9FF),
          secondary: Color(0xFF10B981),
          background: Color(0xFF0B0E11),
        ),
      ),
      locale: locale,
      supportedLocales: L10n.all,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AuthenticationWrapper(),
    );
  }
}

class AuthenticationWrapper extends ConsumerWidget {
  const AuthenticationWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    
    return authState.when(
      data: (user) {
        if (user != null) {
          return const RoleBasedDashboard();
        }
        return const UltraModernLoginPage();
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        body: ErrorView(error: error),
      ),
    );
  }
}

class RoleBasedDashboard extends ConsumerWidget {
  const RoleBasedDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userRole = ref.watch(dash.userRoleProvider);
    
    switch (userRole) {
      case 'doctor':
        return const MediWorldUltraDashboard();
      case 'nurse':
        return const NurseDashboard();
      case 'patient':
        return const patient_dashboard.NeoHealthPatientDashboard();
      default:
        return const UnauthorizedPage();
    }
  }
}

class MediWorldUltraDashboard extends ConsumerStatefulWidget {
  const MediWorldUltraDashboard({super.key});

  @override
  ConsumerState<MediWorldUltraDashboard> createState() => _MediWorldUltraDashboardState();
}

class _MediWorldUltraDashboardState extends ConsumerState<MediWorldUltraDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final ScrollController _scrollController = ScrollController();
  int _selectedNav = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _logDashboardAction(String action) {
    ref.read(dash.dashboardProvider.notifier).logAction(action);
  }

  @override
  Widget build(BuildContext context) {
    // CORRECTION : Récupérer les localisations de manière null-safe
    final l10n = AppLocalizations.of(context);
    
    // Si les localisations ne sont pas disponibles, utiliser des valeurs par défaut
    if (l10n == null) {
      return _buildLoadingDashboard();
    }
    
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E11),
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          
          SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                _logDashboardAction('pull_to_refresh');
                try {
                  ref.invalidate(dash.dashboardProvider);
                } catch (e) {
                  debugPrint('Refresh error: $e');
                }
                await Future.delayed(const Duration(seconds: 1));
              },
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(child: _buildSecureHeader(l10n)),
                  SliverToBoxAdapter(child: _buildUrgentAlerts(l10n)),
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(child: _buildEnhancedStats(l10n)),
                  ),
                  SliverToBoxAdapter(child: _buildUrineAnalysisModule(l10n)),
                  SliverToBoxAdapter(child: _buildExtendedQuickActions(l10n)),
                  SliverToBoxAdapter(child: _buildSmartAppointments(l10n)),
                  SliverToBoxAdapter(child: _buildPatientsWithStatus(l10n)),
                  SliverToBoxAdapter(child: _buildMedicalTraining(l10n)),
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 100,
            right: 20,
            child: _buildEmergencyButton(l10n),
          ),
        ],
      ),
      
      floatingActionButton: _buildMainFAB(l10n),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: _buildEnhancedBottomNav(l10n),
    );
  }

  Widget _buildLoadingDashboard() {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E11),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: Color(0xFF00D9FF),
            ),
            const SizedBox(height: 20),
            Text(
              'Chargement du dashboard...',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(
                sin(_controller.value * 2 * pi) * 0.3,
                cos(_controller.value * 2 * pi) * 0.3,
              ),
              radius: 1.8,
              colors: [
                const Color(0xFF1A2332).withOpacity(0.4),
                const Color(0xFF0B0E11).withOpacity(0.9),
                const Color(0xFF0B0E11),
              ],
              stops: const [0.1, 0.5, 1.0],
            ),
          ),
          child: CustomPaint(
            painter: _ParticlePainter(controller: _controller),
            size: MediaQuery.of(context).size,
          ),
        );
      },
    );
  }

  Widget _buildSecureHeader(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dashboardTitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Consumer(
                  builder: (context, ref, child) {
                    final user = ref.watch(authProvider).valueOrNull;
                    final displayName = user?.displayName ?? '';
                    return Text(
                      '${l10n.welcome}, ${displayName.isNotEmpty ? displayName : l10n.doctor}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 14,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              _logDashboardAction('search');
              _showSearch(l10n);
            },
            icon: const Icon(Iconsax.search_normal, color: Colors.white),
            tooltip: l10n.search,
          ),
          IconButton(
            onPressed: () {
              _logDashboardAction('notifications');
              _showNotifications(l10n);
            },
            icon: const Icon(Iconsax.notification, color: Colors.white),
            tooltip: l10n.notifications,
          ),
          IconButton(
            onPressed: () {
              _logDashboardAction('security_status');
              _showSecurityStatus(l10n);
            },
            icon: const Icon(Iconsax.security, color: Color(0xFF10B981)),
            tooltip: l10n.securityStatus,
          ),
        ],
      ),
    );
  }

  Widget _buildUrgentAlerts(AppLocalizations l10n) {
    final alertsAsync = ref.watch(dash.alertsProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF3D71).withOpacity(0.15),
            const Color(0xFFFF3D71).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFF3D71).withOpacity(0.3)),
      ),
      child: alertsAsync.when(
        data: (alerts) {
          final urgentAlerts = alerts?.where((a) => a.priority == enums.AlertPriority.high).take(2).toList() ?? [];
          
          return Column(
            children: [
              Row(
                children: [
                  const Icon(Iconsax.warning_2, color: Color(0xFFFF3D71)),
                  const SizedBox(width: 12),
                  Text(
                    l10n.urgentAlerts,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      _logDashboardAction('view_all_alerts');
                      _showAllAlerts(l10n);
                    },
                    child: Text(l10n.viewAll),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...urgentAlerts.map((alert) => _buildAlertItem(alert, l10n)),
              if (urgentAlerts.isEmpty) _buildNoAlerts(l10n),
            ],
          );
        },
        loading: () => const AlertShimmer(),
        error: (error, stack) => _buildErrorAlert(error, l10n),
      ),
    );
  }

  Widget _buildAlertItem(dash.Alert alert, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getTimeAgo(alert.timestamp), // Fonction corrigée
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Iconsax.arrow_right_3, color: Colors.white, size: 16),
        ],
      ),
    );
  }

  // Fonction de secours pour timeAgo
  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}j';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}min';
    } else {
      return 'À l\'instant';
    }
  }

  Widget _buildEnhancedStats(AppLocalizations l10n) {
    final statsAsync = ref.watch(dash.dashboardStatsProvider);

    return statsAsync.when(
      data: (stats) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.statistics,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildStatCard(l10n.patients, stats?.patientCount.toString() ?? '0', Iconsax.profile_2user, const Color(0xFF00D9FF))),
              const SizedBox(width: 12),
              Expanded(child: _buildStatCard(l10n.appointments, stats?.appointmentCount.toString() ?? '0', Iconsax.calendar, const Color(0xFF10B981))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildStatCard(l10n.analyses, stats?.analysisCount.toString() ?? '0', Iconsax.health, const Color(0xFFF59E0B))),
              const SizedBox(width: 12),
              Expanded(child: _buildStatCard(l10n.emergencies, stats?.emergencyCount.toString() ?? '0', Iconsax.warning_2, const Color(0xFFFF3D71))),
            ],
          ),
        ],
      ),
      loading: () => const StatsShimmer(),
      error: (error, stack) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Icon(Iconsax.warning_2, color: const Color(0xFFFF3D71).withOpacity(0.5), size: 40),
            const SizedBox(height: 8),
            Text(
              "Erreur de chargement des statistiques",
              style: TextStyle(color: Colors.white.withOpacity(0.5)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.15),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrineAnalysisModule(AppLocalizations l10n) {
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
              const Icon(Iconsax.health, color: Color(0xFF8B5CF6)),
              const SizedBox(width: 12),
              Text(
                "Analyse d'urine",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _showUrineAnalysisDetails(l10n),
                child: Text(l10n.viewAll),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            "Analyse en temps réel des échantillons d'urine",
            style: TextStyle(color: Colors.white.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }

  Widget _buildExtendedQuickActions(AppLocalizations l10n) {
    final quickActions = [
      QuickAction(
        icon: Iconsax.video,
        label: l10n.videoConsultation,
        color: const Color(0xFF00D9FF),
        badge: '3',
        route: '/consultation',
      ),
      QuickAction(
        icon: Iconsax.note,
        label: l10n.ePrescription,
        color: const Color(0xFF10B981),
        route: '/prescription',
      ),
      QuickAction(
        icon: Iconsax.health,
        label: l10n.aiAnalysis,
        color: const Color(0xFF8B5CF6),
        badge: 'Nouveau',
        route: '/analysis',
      ),
      QuickAction(
        icon: Iconsax.shop,
        label: l10n.connectedPharmacy,
        color: const Color(0xFFF59E0B),
        route: '/pharmacy',
      ),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.quickActions,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: quickActions.length,
            itemBuilder: (context, index) => _buildActionCard(quickActions[index], index, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(QuickAction action, int index, AppLocalizations l10n) {
    return GestureDetector(
      onTap: () {
        _logDashboardAction('quick_action_${action.label}');
        _onActionSelected(action);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              action.color.withOpacity(0.15),
              action.color.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: action.color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: action.color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(action.icon, color: action.color, size: 24),
                ),
                if (action.badge != null)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF3D71),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        action.badge!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              action.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ).animate().scale(
        begin: const Offset(0.9, 0.9),
        delay: (index * 50).ms,
        curve: Curves.easeOutBack,
      ),
    );
  }

  Widget _buildSmartAppointments(AppLocalizations l10n) {
    final appointmentsAsync = ref.watch(dash.todaysAppointmentsProvider);

    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.todaysAppointments,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  _logDashboardAction('new_appointment');
                  _scheduleNewAppointment(l10n);
                },
                icon: const Icon(Iconsax.add),
                label: Text('Nouveau'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          appointmentsAsync.when(
            data: (appointments) {
              final appointmentList = appointments ?? [];
              if (appointmentList.isEmpty) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      const Icon(Iconsax.calendar_remove, color: Colors.white, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        "Aucun rendez-vous aujourd'hui",
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Tous les rendez-vous sont terminés",
                        style: TextStyle(color: Colors.white.withOpacity(0.5)),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: appointmentList.take(3).map((appointment) => _buildAppointmentCard(appointment, l10n)).toList(),
              );
            },
            loading: () => const AppointmentShimmer(),
            error: (error, stack) => Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Icon(Iconsax.warning_2, color: const Color(0xFFFF3D71).withOpacity(0.5), size: 40),
                  const SizedBox(height: 8),
                  Text(
                    "Erreur de chargement des rendez-vous",
                    style: TextStyle(color: Colors.white.withOpacity(0.5)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(dash.Appointment? appointment, AppLocalizations l10n) {
    if (appointment == null) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            Icon(Iconsax.warning_2, color: Colors.grey),
            SizedBox(width: 16),
            Text("Rendez-vous non disponible", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    Color statusColor;
    String statusText;
    
    if (appointment.status is enums.AppointmentStatus) {
      final status = appointment.status as enums.AppointmentStatus;
      statusColor = _getAppointmentStatusColor(status);
      statusText = _getAppointmentStatusText(status);
    } else {
      statusColor = Colors.grey;
      statusText = appointment.status?.toString() ?? 'Inconnu';
    }

    final patientName = appointment.patientName ?? '';
    final patientInitial = patientName.isNotEmpty ? patientName[0] : '?';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [statusColor, statusColor.withOpacity(0.7)]),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                patientInitial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patientName.isNotEmpty ? patientName : 'Patient inconnu',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat.jm().format(appointment.scheduledTime),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () {
              _logDashboardAction('join_appointment');
              _joinAppointment(appointment);
            },
            icon: const Icon(Iconsax.video, color: Colors.white),
            tooltip: 'Rejoindre',
          ),
        ],
      ),
    );
  }

  Widget _buildPatientsWithStatus(AppLocalizations l10n) {
    final patientsAsync = ref.watch(dash.activePatientsProvider);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              l10n.activePatients,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          patientsAsync.when(
            data: (patients) {
              final patientList = patients ?? [];
              if (patientList.isEmpty) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                  child: Column(
                    children: [
                      const Icon(Iconsax.profile_2user, color: Colors.white, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        "Aucun patient actif",
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                );
              }
              return SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: patientList.length,
                  itemBuilder: (context, index) => _buildPatientStatusCard(patientList[index], index),
                ),
              );
            },
            loading: () => const PatientsShimmer(),
            error: (error, stack) => Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
              child: Column(
                children: [
                  Icon(Iconsax.warning_2, color: const Color(0xFFFF3D71).withOpacity(0.5), size: 40),
                  const SizedBox(height: 8),
                  Text(
                    "Erreur de chargement des patients",
                    style: TextStyle(color: Colors.white.withOpacity(0.5)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientStatusCard(dash.Patient? patient, int index) {
    if (patient == null) {
      return Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('?', style: TextStyle(color: Colors.white, fontSize: 24)),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Patient non disponible', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      );
    }

    Color statusColor;
    
    if (patient.status is enums.PatientStatus) {
      final status = patient.status as enums.PatientStatus;
      statusColor = _getPatientStatusColor(status);
    } else {
      statusColor = Colors.grey;
    }

    final patientName = patient.name ?? '';
    final patientAge = patient.age ?? 0;
    final patientInitial = patientName.isNotEmpty ? patientName[0] : '?';
    
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [statusColor, statusColor.withOpacity(0.7)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    patientInitial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            patientName.isNotEmpty ? patientName : 'Inconnu',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
          const SizedBox(height: 4),
          Text(
            '$patientAge ans',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              (patient.status?.toString() ?? 'INCONNU').toUpperCase(),
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.3);
  }

  Widget _buildMedicalTraining(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Formation médicale",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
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
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Iconsax.play_circle, color: Color(0xFFF59E0B)),
                  ),
                  title: const Text(
                    "Recherche médicale",
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    "Formation continue pour médecins",
                    style: TextStyle(color: Colors.white.withOpacity(0.5)),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Iconsax.arrow_right_3, color: Color(0xFFF59E0B)),
                    onPressed: () => _openMedicalTraining(l10n),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainFAB(AppLocalizations l10n) {
    return FloatingActionButton.extended(
      onPressed: () {
        _logDashboardAction('new_prescription');
        _createNewPrescription(l10n);
      },
      backgroundColor: const Color(0xFF00D9FF),
      icon: const Icon(Iconsax.note_add, color: Colors.white),
      label: Text(
        l10n.newPrescription,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildEnhancedBottomNav(AppLocalizations l10n) {
    final navItems = [
      BottomNavigationItem(
        icon: Iconsax.home,
        label: l10n.home,
        route: '/home',
      ),
      BottomNavigationItem(
        icon: Iconsax.calendar,
        label: l10n.schedule,
        route: '/schedule',
      ),
      BottomNavigationItem(
        icon: Iconsax.profile_2user,
        label: l10n.patients,
        route: '/patients',
      ),
      BottomNavigationItem(
        icon: Iconsax.setting_2,
        label: l10n.settings,
        route: '/settings',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2E),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedNav,
        onTap: (index) {
          setState(() => _selectedNav = index);
          _logDashboardAction('nav_${navItems[index].label}');
        },
        backgroundColor: Colors.transparent,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF00D9FF),
        unselectedItemColor: Colors.white.withOpacity(0.4),
        elevation: 0,
        items: navItems
            .map((item) => BottomNavigationBarItem(
                  icon: Icon(item.icon),
                  label: item.label,
                ))
            .toList(),
      ),
    );
  }

  Widget _buildEmergencyButton(AppLocalizations l10n) {
    return FloatingActionButton(
      onPressed: () {
        _logDashboardAction('emergency_trigger');
        _triggerEmergency(l10n);
      },
      backgroundColor: const Color(0xFFFF3D71),
      foregroundColor: Colors.white,
      shape: const CircleBorder(),
      child: const Icon(Iconsax.warning_2, size: 24),
      tooltip: l10n.emergencyAlert,
    ).animate().scale(delay: 500.ms).then().shake(duration: 500.ms);
  }

  // Helper methods
  Color _getPatientStatusColor(enums.PatientStatus? status) {
    if (status == null) return Colors.grey;
    
    switch (status) {
      case enums.PatientStatus.critical:
        return const Color(0xFFFF3D71);
      case enums.PatientStatus.stable:
        return const Color(0xFF10B981);
      case enums.PatientStatus.improving:
        return const Color(0xFF00D9FF);
      case enums.PatientStatus.observation:
        return const Color(0xFFF59E0B);
      case enums.PatientStatus.recovered:
        return const Color(0xFF8B5CF6);
      default:
        return Colors.grey;
    }
  }

  Color _getAppointmentStatusColor(enums.AppointmentStatus? status) {
    if (status == null) return Colors.grey;
    
    switch (status) {
      case enums.AppointmentStatus.inProgress:
        return const Color(0xFF00D9FF);
      case enums.AppointmentStatus.upcoming:
        return const Color(0xFF10B981);
      case enums.AppointmentStatus.confirmed:
        return const Color(0xFFF59E0B);
      case enums.AppointmentStatus.cancelled:
        return const Color(0xFFFF3D71);
      case enums.AppointmentStatus.completed:
        return const Color(0xFF8B5CF6);
      case enums.AppointmentStatus.pending:
        return const Color(0xFF9CA3AF);
      default:
        return Colors.grey;
    }
  }

  String _getAppointmentStatusText(enums.AppointmentStatus? status) {
    if (status == null) return "Inconnu";
    
    switch (status) {
      case enums.AppointmentStatus.inProgress:
        return "En cours";
      case enums.AppointmentStatus.upcoming:
        return "À venir";
      case enums.AppointmentStatus.confirmed:
        return "Confirmé";
      case enums.AppointmentStatus.cancelled:
        return "Annulé";
      case enums.AppointmentStatus.completed:
        return "Terminé";
      case enums.AppointmentStatus.pending:
        return "En attente";
      default:
        return "Inconnu";
    }
  }

  // Action methods
  void _showSearch(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Text(l10n.search, style: const TextStyle(color: Colors.white)),
        content: TextField(
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: l10n.searchPatientHint,
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            prefixIcon: const Icon(Iconsax.search_normal, color: Color(0xFF00D9FF)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  void _showNotifications(AppLocalizations l10n) {
    final notificationsAsync = ref.watch(dash.notificationsProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Text(l10n.notifications, style: const TextStyle(color: Colors.white)),
        content: notificationsAsync.when(
          data: (notifications) {
            final notificationList = notifications ?? [];
            if (notificationList.isEmpty) {
              return Text(l10n.noNotifications, style: const TextStyle(color: Colors.white));
            }
            return SizedBox(
              width: double.maxFinite,
              height: 300,
              child: ListView(
                shrinkWrap: true,
                children: notificationList
                    .take(5)
                    .map((notification) => ListTile(
                          leading: const Icon(Iconsax.notification, color: Colors.white),
                          title: Text(
                            notification.title,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            _getTimeAgo(notification.time),
                            style: TextStyle(color: Colors.white.withOpacity(0.5)),
                          ),
                        ))
                    .toList(),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text("Erreur de chargement", style: const TextStyle(color: Colors.white)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  void _onActionSelected(QuickAction action) {
    switch (action.route) {
      case '/consultation':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdvancedVideoConsultationPage(
              patientId: 'default-patient',
              appointmentId: 'default-appointment', 
              doctorId: '',
            ),
          ),
        );
        break;
      case '/prescription':
        // Handle prescription route
        break;
      case '/analysis':
        // Handle analysis route
        break;
      case '/pharmacy':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PharmacyConnectPage(),
          ),
        );
        break;
    }
  }

  Widget _buildNoAlerts(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Text(
        l10n.noAlerts,
        style: TextStyle(color: Colors.white.withOpacity(0.5)),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildErrorAlert(Object error, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(Iconsax.warning_2, color: const Color(0xFFFF3D71).withOpacity(0.5), size: 40),
          const SizedBox(height: 8),
          Text(
            "Erreur de chargement des alertes",
            style: TextStyle(color: Colors.white.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }

  void _showSecurityStatus(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Row(
          children: [
            const Icon(Iconsax.security_safe, color: Color(0xFF10B981)),
            const SizedBox(width: 12),
            Text(l10n.securityStatus, style: const TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          "Système sécurisé",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  void _showAllAlerts(AppLocalizations l10n) {
    final alertsAsync = ref.watch(dash.alertsProvider);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Text("Toutes les alertes", style: const TextStyle(color: Colors.white)),
        content: alertsAsync.when(
          data: (alerts) {
            final alertList = alerts ?? [];
            if (alertList.isEmpty) {
              return Text(l10n.noAlerts, style: const TextStyle(color: Colors.white));
            }
            return SizedBox(
              width: double.maxFinite,
              height: 400,
              child: ListView.builder(
                itemCount: alertList.length,
                itemBuilder: (context, index) => _buildAlertItem(alertList[index], l10n),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text("Erreur de chargement", style: const TextStyle(color: Colors.white)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  void _scheduleNewAppointment(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Text("Nouveau rendez-vous", style: const TextStyle(color: Colors.white)),
        content: const Text(
          "Planifier un nouveau rendez-vous",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Planifier"),
          ),
        ],
      ),
    );
  }

  void _joinAppointment(dash.Appointment appointment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdvancedVideoConsultationPage(
          patientId: appointment.id,
          appointmentId: appointment.id, 
          doctorId: '',
        ),
      ),
    );
  }

  void _createNewPrescription(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Text(l10n.newPrescription, style: const TextStyle(color: Colors.white)),
        content: const Text(
          "Créer une nouvelle ordonnance",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Créer"),
          ),
        ],
      ),
    );
  }

  void _triggerEmergency(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Row(
          children: [
            const Icon(Iconsax.warning_2, color: Color(0xFFFF3D71)),
            const SizedBox(width: 12),
            Text(l10n.emergencyAlert, style: const TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          "Confirmer l'alerte d'urgence?",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Confirmer", style: TextStyle(color: Color(0xFFFF3D71))),
          ),
        ],
      ),
    );
  }

  void _showUrineAnalysisDetails(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Text("Analyse d'urine", style: const TextStyle(color: Colors.white)),
        content: const Text(
          "Détails de l'analyse d'urine",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  void _openMedicalTraining(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Text("Formation médicale", style: const TextStyle(color: Colors.white)),
        content: const Text(
          "Contenu de formation médicale",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }
}

// Models
class QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final String? badge;
  final String route;

  QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    this.badge,
    required this.route,
  });
}

class BottomNavigationItem {
  final IconData icon;
  final String label;
  final String route;

  BottomNavigationItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}

class _ParticlePainter extends CustomPainter {
  final AnimationController controller;

  _ParticlePainter({required this.controller});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.02)
      ..strokeWidth = 1;

    const spacing = 40.0;
    final offset = controller.value * spacing;
    
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    
    for (double y = 0; y < size.height + offset; y += spacing) {
      canvas.drawLine(
        Offset(0, y - (offset % spacing)),
        Offset(size.width, y - (offset % spacing)),
        paint,
      );
    }

    final particlePaint = Paint()
      ..color = const Color(0xFF00D9FF).withOpacity(0.05)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    for (int i = 0; i < 5; i++) {
      final x = size.width * 0.5 + sin(controller.value * 2 * pi + i) * size.width * 0.3;
      final y = size.height * 0.3 + cos(controller.value * 2 * pi + i) * size.height * 0.2;
      
      canvas.drawCircle(
        Offset(x, y),
        30 + sin(controller.value * 2 * pi + i) * 15,
        particlePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter oldDelegate) => true;
}