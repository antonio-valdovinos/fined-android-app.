import 'package:flutter/material.dart';
import 'package:flutter_application_1/admin/screens/abonos_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/users_screen.dart';

class AdminRoutes {
  static Map<String, WidgetBuilder> routes = {
    '/login': (context) => const LoginScreen(),
    '/dashboard': (context) => const DashboardScreen(),
    '/reports': (context) => const ReportsScreen(),
    '/users': (context) => const UsersScreen(),
  '/abonos': (context) {
      final userId = ModalRoute.of(context)!.settings.arguments as String;
      return AbonosScreen(userId: userId);
    },
  };
}