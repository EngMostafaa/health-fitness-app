// lib/main.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:medical_app/core/constants/api_constants.dart';
import 'package:medical_app/providers/auth_provider.dart';
import 'package:medical_app/providers/health_provider.dart';
import 'package:medical_app/screens/appointments_screen.dart'
    show AppointmentsScreen;
import 'package:medical_app/screens/exercises/add_exercise_screen.dart';
import 'package:medical_app/screens/exercises/exercisesScreen.dart';
import 'package:medical_app/screens/home_screen.dart';
import 'package:medical_app/screens/medications_screen.dart';
import 'package:medical_app/screens/physio_screen.dart';
import 'package:medical_app/screens/profile/edit_profile_screen.dart';
import 'package:medical_app/screens/profile/profile_screen.dart';
import 'package:medical_app/screens/records_screen.dart';
import 'package:medical_app/screens/symptoms_screen.dart';
import 'package:medical_app/screens/vitals_screen.dart';
import 'package:provider/provider.dart';
import 'services/storage_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  // await initializeDateFormatting('ar', null); // علقتها لأنها تسبب مشكلة في الويب
  // Test connection
  try {
    final response = await Dio().get('${ApiConstants.baseUrl}/health');
    print('✅ Backend connected: ${response.data}');
  } catch (e) {
    print('❌ Backend connection failed: $e');
    print('❌ URL: ${ApiConstants.baseUrl}/health');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HealthProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Medical App',
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(builder: (_) => const AuthWrapper());
            case '/login':
              return MaterialPageRoute(builder: (_) => const LoginScreen());
            case '/register':
              return MaterialPageRoute(builder: (_) => const RegisterScreen());
            case '/forgot-password':
              return MaterialPageRoute(
                  builder: (_) => const ForgotPasswordScreen());
            case '/reset-password':
              final token = settings.arguments as String;
              return MaterialPageRoute(
                builder: (_) => ResetPasswordScreen(token: token),
              );
            case '/home':
              return MaterialPageRoute(builder: (_) => const HomeScreen());
            case '/exercises':
              return MaterialPageRoute(builder: (_) => const ExercisesScreen());
            case '/add-exercise':
              return MaterialPageRoute(
                  builder: (_) => const AddExerciseScreen());
            case '/medications':
              return MaterialPageRoute(
                  builder: (_) => const MedicationsScreen());
            case '/appointments':
              return MaterialPageRoute(
                  builder: (_) => const AppointmentsScreen());
            case '/symptoms':
              return MaterialPageRoute(builder: (_) => const SymptomsScreen());
            case '/vitals':
              return MaterialPageRoute(builder: (_) => const VitalsScreen());
            case '/physio':
              return MaterialPageRoute(builder: (_) => const PhysioScreen());
            case '/records':
              return MaterialPageRoute(builder: (_) => const RecordsScreen());
            case '/profile':
              return MaterialPageRoute(builder: (_) => const ProfileScreen());
            case '/edit-profile':
              return MaterialPageRoute(
                  builder: (_) => const EditProfileScreen());
            default:
              return MaterialPageRoute(builder: (_) => const AuthWrapper());
          }
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isLoggedIn) {
      // Load user data and go to home
      WidgetsBinding.instance.addPostFrameCallback((_) {
        authProvider.loadUser();
      });
      return const HomeScreen();
    } else {
      return const LoginScreen();
    }
  }
}
