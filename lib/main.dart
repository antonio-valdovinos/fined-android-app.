// lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';


// Importaciones de pantallas principales
import 'screens/login_screen.dart';
import 'screens/main_navigation.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/restore_screen.dart';
import 'screens/confirm_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/home_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/earnings_screen.dart';
import 'screens/expenses_screen.dart';
import 'screens/projection_screen.dart';

// Importaciones de subpantallas de ganancias
import 'screens/earnings/sales_screen.dart';
import 'screens/earnings/inventory_screen.dart';
import 'screens/earnings/history_screen.dart';

// Importaciones de subpantallas de gastos
import 'screens/expenses/personal_screen.dart';
import 'screens/expenses/services_screen.dart';
import 'screens/expenses/investment_screen.dart';

// Importaciones de subpantallas de graficas
import 'screens/graficas/ingresos_screen.dart';
import 'screens/graficas/egresos_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  get currentUserId => null;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'), // Español
      ],
      debugShowCheckedModeBanner: false,
      title: 'Fined',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        cardTheme: CardTheme(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pinkAccent.withOpacity(0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        // Rutas principales
        '/': (context) => const SplashLoginScreen(),
        '/main': (context) => const MainNavigation(),
        '/profile': (context) => const ProfileScreen(),
        '/register': (context) => const RegisterScreen(),
        '/restore': (context) => const RestoreScreen(),
        '/confirm': (context) => const ConfirmScreen(),
        '/chat': (context) => const ChatScreen(),
        
        // Rutas de navegación principal
        '/home': (context) => const HomeScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/earnings': (context) => const EarningsScreen(),
        '/expenses': (context) => const ExpensesScreen(),
        '/projection': (context) => ProjectionScreen(userId: currentUserId),
        
        // Subrutas de ganancias
        '/earnings/sales': (context) => const SalesScreen(),
        '/earnings/inventory': (context) => const InventoryScreen(),
        '/earnings/history': (context) => const HistoryScreen(),

        // Subrutas de gastos
        '/expenses/investment': (context) => const InvestmentScreen(),
        '/expenses/personal': (context) => const PersonalScreen(),
        '/expenses/services': (context) => const ServicesScreen(),

        // Subrutas de graficas
        '/graficas/ingresos': (context) => const IngresosScreen(),
        '/graficas/egresos': (context) => const EgresosScreen(),
      },
    );
  }
}