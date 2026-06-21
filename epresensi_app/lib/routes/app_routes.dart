import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/admin/admin_dashboard.dart';
import '../screens/admin/set_location_screen.dart';
import '../screens/user/main_screen.dart';
import '../screens/user/history_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';

class AppRoutes {
  // Definisi nama rute sebagai variabel statis agar terhindar dari typo
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  
  // Rute Khusus Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String setLocation = '/admin/set-location';
  
  // Rute Khusus User
  static const String userHome = '/user/home';
  static const String history = '/user/history';
  
  // Rute Bersama (Profil)
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';

  // Fungsi untuk mengumpulkan semua rute
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      onboarding: (context) => const OnboardingScreen(),
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      
      adminDashboard: (context) => const AdminDashboard(),
      setLocation: (context) => const SetLocationScreen(),
      
      userHome: (context) => const MainScreen(),
      history: (context) => const HistoryScreen(),
      
      profile: (context) => const ProfileScreen(),
      editProfile: (context) => const EditProfileScreen(),
    };
  }
}