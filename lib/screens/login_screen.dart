import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../styles/app_styles.dart';
import 'main_navigation.dart';

class SplashLoginScreen extends StatefulWidget {
  const SplashLoginScreen({super.key});

  @override
  State<SplashLoginScreen> createState() => _SplashLoginScreenState();
}

class _SplashLoginScreenState extends State<SplashLoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _showLoginSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 30,
            left: 30,
            right: 30,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Inicia sesión",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Usuario',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Color(0xFFE9F1FF),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Color(0xFFE9F1FF),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppStyles.primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Entrar", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);

    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('username', isEqualTo: username)
          .get();

      if (snapshot.docs.isEmpty) {
        if (!mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Usuario no encontrado")),
        );
        setState(() => _isLoading = false);
        return;
      }

      final userDoc = snapshot.docs.first;
      final userData = userDoc.data();

      if (userData['password'] == password) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', userDoc.id);
        await prefs.setString('nombre', userData['nombre'] ?? '');
        await prefs.setString('empresa', userData['empresa'] ?? '');
        await prefs.setString('telefono', userData['telefono'] ?? '');
        await prefs.setString('noDeRegistro', userData['noDeRegistro']);
        await prefs.setString('fechaRegistro', (userData['fechaRegistro'] as Timestamp).toDate().toIso8601String());


        if (!mounted) return;
        Navigator.pop(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainNavigation()),
        );
      } else {
        if (!mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Contraseña incorrecta")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error de conexión: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // 3. TEXTO CENTRAL SOBRE FONDO BLANCO
          Align(
            alignment: Alignment.center,
            child: Container(
              width: double.infinity,
              height: size.height,
              color: Colors.white,
              
              padding: EdgeInsets.only(top: screenHeight * 0.70, bottom: screenHeight * 0.10),
              child: const Text(
                "Inteligencia al Gastar,\nLibertad al Avanzar",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2A4365),
                ),
              ),
            ),
          ),
          // 1. CLIPPATH (FONDO AZUL)
          ClipPath(
            clipper: DiagonalClipper(),
            child: Container(
              height: size.height * 0.76,
              color: const Color.fromARGB(255, 43, 74, 112),
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 80),
                child: Image.asset(
                  'assets/images/logo_blanco.png',
                  width: 200,
                ),
              ),
            ),
          ),

          // 2. GRAFICAS (BARRAS Y PASTEL)
          Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.55, // Usa el % solo como base
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double ancho = constraints.maxWidth.clamp(140, 220); // 🔧 mínimo y máximo
                  final double alto = constraints.maxHeight.clamp(170, 340); // 🔧 mínimo y máximo
                  return Image.asset(
                    'assets/images/grafica_2.png',
                    width: ancho,
                    height: alto,
                    fit: BoxFit.contain,
                  );
                },
              ),
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.55,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double ancho = constraints.maxWidth.clamp(140, 220); // Mismo límite
                  final double alto = constraints.maxHeight.clamp(170, 340);
                  return Image.asset(
                    'assets/images/grafica_1.png',
                    width: ancho,
                    height: alto,
                    fit: BoxFit.contain,
                  );
                },
              ),
            ),
          ),

          // 4. BOTÓN INFERIOR
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
              child: ElevatedButton(
                onPressed: _showLoginSheet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppStyles.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 140, vertical: 16),
                ),
                child: const Text(
                  "Comenzar",
                  style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


}

// Diagonal personalizada para fondo azul
class DiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 0);
    path.lineTo(0, size.height * 0.74);
    path.lineTo(size.width, size.height - 80);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
