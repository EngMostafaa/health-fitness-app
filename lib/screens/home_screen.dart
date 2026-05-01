// lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:medical_app/screens/appointments_screen.dart';
import 'package:medical_app/screens/dashboard_screen.dart';
import 'package:medical_app/screens/medications_screen.dart';
import 'package:medical_app/screens/physio_screen.dart';
import 'package:medical_app/screens/records_screen.dart';
import 'package:medical_app/screens/symptoms_screen.dart';
import 'package:medical_app/screens/vitals_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/health_provider.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const DashboardScreen(),
      const MedicationsScreen(),
      const SymptomsScreen(),
      const AppointmentsScreen(),
      const VitalsScreen(),
      const PhysioScreen(),
      const RecordsScreen(),
    ];

    // Load initial data
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final healthProvider = Provider.of<HealthProvider>(context, listen: false);
    await healthProvider.loadDashboardStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "الرئيسية"),
          BottomNavigationBarItem(
              icon: Icon(Icons.medication), label: "الأدوية"),
          BottomNavigationBarItem(icon: Icon(Icons.healing), label: "الأعراض"),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today), label: "المواعيد"),
          BottomNavigationBarItem(
              icon: Icon(Icons.monitor_heart), label: "القياسات"),
          BottomNavigationBarItem(
              icon: Icon(Icons.fitness_center), label: "علاج طبيعي"),
          BottomNavigationBarItem(icon: Icon(Icons.folder), label: "السجل"),
        ],
      ),
    );
  }
}
