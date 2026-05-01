// lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:medical_app/widgets/_MedTodayCard.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/health_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/health_stat_card.dart';
import '../widgets/section_header.dart';
import '../widgets/appointment_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final healthProvider = Provider.of<HealthProvider>(context, listen: false);
    await healthProvider.loadAllDashboardData();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير 🌅';
    if (hour < 18) return 'مساء الخير ☀️';
    return 'مساء الخير 🌙';
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd');
    return formatter.format(now);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HealthProvider>(
      builder: (context, provider, _) {
        final user = Provider.of<AuthProvider>(context).user;
        final userName = user?['full_name']?.split(' ').first ?? 'مستخدم';

        // Safe access to latestVitals
        final vitalSigns = provider.latestVitals;
        final upcomingAppointments = provider.upcomingAppointments;
        final todayMedications = provider.todayMedications;

        return RefreshIndicator(
          onRefresh: _loadDashboardData,
          child: CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGreetingCard(userName),
                      const SizedBox(height: 24),

                      // Stats Section
                      const SectionHeader(
                        title: 'إحصائيات سريعة',
                        icon: Icons.bar_chart_rounded,
                      ),
                      const SizedBox(height: 12),
                      _buildStatsGrid(provider),
                      const SizedBox(height: 24),

                      // Vital Signs Section
                      const SectionHeader(
                        title: 'آخر القياسات',
                        icon: Icons.monitor_heart_rounded,
                      ),
                      const SizedBox(height: 12),
                      if (provider.isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (vitalSigns != null &&
                          _hasValidVitals(vitalSigns))
                        _buildVitalsGrid(vitalSigns)
                      else
                        _buildNoData(
                            'لا توجد قياسات مسجلة', Icons.monitor_heart),
                      const SizedBox(height: 24),

                      // Today's Medications
                      const SectionHeader(
                        title: 'أدوية اليوم',
                        icon: Icons.medication_rounded,
                      ),
                      const SizedBox(height: 12),
                      if (provider.isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (todayMedications.isNotEmpty)
                        ...todayMedications
                            .take(3)
                            .map((med) => MedTodayCard(med: med))
                      else
                        _buildNoData(
                            'لا توجد أدوية مجدولة اليوم', Icons.medication),
                      const SizedBox(height: 24),

                      // Upcoming Appointments
                      const SectionHeader(
                        title: 'المواعيد القادمة',
                        icon: Icons.calendar_today_rounded,
                      ),
                      const SizedBox(height: 12),

                      if (upcomingAppointments.isNotEmpty)
                        ...upcomingAppointments.take(2).map(
                            (apt) => AppointmentCard(
                                apt: apt) // apt الآن من نوع AppointmentModel
                            )
                      else
                        _buildNoData(
                            'لا توجد مواعيد قادمة', Icons.calendar_today),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _hasValidVitals(Map<String, dynamic> vitals) {
    return (vitals['blood_pressure_systolic'] != null &&
            vitals['blood_pressure_diastolic'] != null) ||
        vitals['heart_rate'] != null ||
        vitals['weight'] != null ||
        vitals['height'] != null;
  }

  Widget _buildStatsGrid(HealthProvider provider) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        HealthStatCard(
          title: 'التمارين',
          value:
              provider.isLoading ? '...' : provider.exercisesCount.toString(),
          unit: 'تمرين',
          icon: Icons.fitness_center,
          color: Colors.blue,
        ),
        HealthStatCard(
          title: 'الأدوية',
          value:
              provider.isLoading ? '...' : provider.medicationsCount.toString(),
          unit: 'دواء',
          icon: Icons.medication,
          color: Colors.green,
        ),
        HealthStatCard(
          title: 'المواعيد',
          value: provider.isLoading
              ? '...'
              : provider.appointmentsCount.toString(),
          unit: 'موعد',
          icon: Icons.calendar_today,
          color: Colors.orange,
        ),
        HealthStatCard(
          title: 'السعرات',
          value: provider.isLoading ? '...' : provider.totalCalories.toString(),
          unit: 'سعرة',
          icon: Icons.local_fire_department,
          color: Colors.red,
        ),
      ],
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: const [
          Icon(Icons.health_and_safety_rounded, color: Colors.green),
          SizedBox(width: 8),
          Text('صحتي', style: TextStyle(color: Colors.black)),
        ],
      ),
    );
  }

  Widget _buildGreetingCard(String userName) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getGreeting(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'مرحباً، $userName',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getFormattedDate(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVitalsGrid(Map<String, dynamic> vitals) {
    List<Widget> cards = [];

    // Blood Pressure
    int systolic = vitals['blood_pressure_systolic'] ?? 0;
    int diastolic = vitals['blood_pressure_diastolic'] ?? 0;
    if (systolic > 0 && diastolic > 0) {
      cards.add(
        HealthStatCard(
          title: 'ضغط الدم',
          value: '$systolic/$diastolic',
          unit: 'mmHg',
          icon: Icons.favorite,
          color: Colors.red,
        ),
      );
    }

    // Heart Rate
    int heartRate = vitals['heart_rate'] ?? 0;
    if (heartRate > 0) {
      cards.add(
        HealthStatCard(
          title: 'معدل القلب',
          value: heartRate.toString(),
          unit: 'bpm',
          icon: Icons.monitor_heart,
          color: Colors.pink,
        ),
      );
    }

    // Weight
    double weight = vitals['weight']?.toDouble() ?? 0;
    if (weight > 0) {
      cards.add(
        HealthStatCard(
          title: 'الوزن',
          value: weight.toStringAsFixed(1),
          unit: 'kg',
          icon: Icons.monitor_weight,
          color: Colors.orange,
        ),
      );
    }

    // Height
    double height = vitals['height']?.toDouble() ?? 0;
    if (height > 0) {
      cards.add(
        HealthStatCard(
          title: 'الطول',
          value: height.toStringAsFixed(0),
          unit: 'cm',
          icon: Icons.height,
          color: Colors.teal,
        ),
      );
    }

    if (cards.isEmpty) {
      return _buildNoData('لا توجد قياسات مسجلة', Icons.monitor_heart);
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: cards,
    );
  }

  Widget _buildNoData(String msg, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            msg,
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
