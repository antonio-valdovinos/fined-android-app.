import 'package:flutter/material.dart';
import '../styles/app_styles.dart';

class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({super.key});

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordController2 = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _passwordController2.dispose();
    super.dispose();
  }

  void _handleCreateA() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(''),
        content: const Text('¡Tu cuenta ha sido creada\nexitosamente!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.backgroundColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Stack(
            children: [
              // Imágenes decorativas
              Positioned(
                top: 0,
                right: 0,
                child: Image.asset(
                  'assets/images/image1.jpg',
                  width: 200,
                  height: 200,
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                child: Image.asset(
                  'assets/images/image2.jpg',
                  width: 200,
                  height: 200,
                ),
              ),
              // Contenido principal
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/image3.jpg',
                      width: 160,
                      height: 160,
                    ),
                    const SizedBox(height: 20),

                    // Campo NOMBRE
                    const Padding(
                      padding: EdgeInsets.only(left: 20, right: 20, top: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'NOMBRE',
                          style: TextStyle(color: Colors.black87, fontSize: 15),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 90, vertical: 5),
                      child: SizedBox(
                        width: 260,
                        height: 45,
                        child: TextFormField(
                          controller: _usernameController,
                          decoration: AppStyles.inputDecoration.copyWith(hintText: 'Nombre de usuario'),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingresa tu nombre';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),

                    // Campo CONTRASEÑA
                    const Padding(
                      padding: EdgeInsets.only(left: 20, right: 20, top: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'CONTRASEÑA',
                          style: TextStyle(color: Colors.black87, fontSize: 15),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 90, vertical: 5),
                      child: SizedBox(
                        width: 260,
                        height: 45,
                        child: TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: AppStyles.inputDecoration.copyWith(hintText: 'Contraseña'),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingresa tu contraseña';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),

                    // Campo CONFIRMAR CONTRASEÑA
                    const Padding(
                      padding: EdgeInsets.only(left: 20, right: 20, top: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'CONFIRMAR',
                          style: TextStyle(color: Colors.black87, fontSize: 15),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 90, vertical: 5),
                      child: SizedBox(
                        width: 260,
                        height: 45,
                        child: TextFormField(
                          controller: _passwordController2,
                          obscureText: true,
                          decoration: AppStyles.inputDecoration.copyWith(hintText: 'Confirmar contraseña'),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor confirma tu contraseña';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Botón Crear cuenta
                    SizedBox(
                      width: 260,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState?.validate() ?? false) {
                            _handleCreateA();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Por favor completa los campos')),
                            );
                          }
                        },
                        style: AppStyles.primaryButtonStyle,
                        child: const Text(
                          'Crear cuenta',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/register'),
                      child: const Text(
                        '¿Ya tienes cuenta?',
                        style: TextStyle(fontSize: 12.5, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
