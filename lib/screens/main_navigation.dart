// lib/screens/main_navigation.dart
import 'package:flutter/material.dart';
import 'home_screen.dart';          // Balance
import 'notifications_screen.dart';  // Notificaciones
import 'earnings_screen.dart';       // Ganancias
import 'expenses_screen.dart';       // Gastos
import 'projection_screen.dart';     // Proyección

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),           // Balance (wallet)
    const NotificationsScreen(),  // Notificaciones (notifications)
    const EarningsScreen(),       // Ganancias (bar_chart)
    const ExpensesScreen(),       // Gastos (account_balance_wallet)
    const ProjectionScreen(userId: null,),     // Proyección (compass_calibration)
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF3F8BE5),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.wallet),
            label: 'Balance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notificaciones',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Ganancias',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Gastos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.compass_calibration),
            label: 'Proyección',
          ),
        ],
      ),
    );
  }
}