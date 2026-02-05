import 'package:flutter/material.dart';
import 'admin_routes.dart';

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Panel Admin',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/dashboard', // Verificar que esta ruta existe
      routes: AdminRoutes.routes,
    );
  }
}
