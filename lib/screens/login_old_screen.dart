import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main_navigation.dart';
import '../styles/app_styles.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<QuerySnapshot?> _getUserSnapshot(String username) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('username', isEqualTo: username)
          .get();
      return snapshot.docs.isEmpty ? null : snapshot;
    } catch (e) {
      print("❌ Error al obtener usuario: $e");
      return null;
    }
  }

  Future<void> _login(QuerySnapshot snapshot) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    final userDoc = snapshot.docs.first;
    final userData = userDoc.data() as Map<String, dynamic>;

    if (userData['password'].toString() == password) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userId', userDoc.id);
      await prefs.setString('nombre', userData['nombre']);
      await prefs.setString('apellidoPaterno', userData['apellidoPaterno']);
      await prefs.setString('apellidoMaterno', userData['apellidoMaterno']);
      await prefs.setString('correo', userData['correo']);
      await prefs.setString('telefono', userData['telefono']);
      await prefs.setString('empresa', userData['empresa']);
      await prefs.setString('noDeRegistro', userData['noDeRegistro']);
      await prefs.setString('direccion', userData['direccion']);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const MainNavigation()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contraseña incorrecta')),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/image3.jpg',
                  width: 140,
                  height: 140,
                ),
                const SizedBox(height: 40),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Nombre',
                          style: AppStyles.subtitleStyle.copyWith(fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 5),
                      TextFormField(
                        controller: _usernameController,
                        decoration: AppStyles.inputDecoration,
                        validator: (value) => value == null || value.isEmpty
                            ? 'Por favor ingresa tu nombre'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Contraseña',
                          style: AppStyles.subtitleStyle.copyWith(fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 5),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: AppStyles.inputDecoration,
                        validator: (value) => value == null || value.isEmpty
                            ? 'Por favor ingresa tu contraseña'
                            : null,
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : () async {
                                  final snapshot = await _getUserSnapshot(
                                      _usernameController.text.trim());
                                  if (snapshot != null) {
                                    _login(snapshot);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('Usuario no encontrado')),
                                    );
                                  }
                                },
                          style: AppStyles.primaryButtonStyle,
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2)
                              : const Text(
                                  'Iniciar sesión',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/restore');
                        },
                        child: Text(
                          '¿Has olvidado tu contraseña?',
                          style: AppStyles.normalTextStyle.copyWith(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
