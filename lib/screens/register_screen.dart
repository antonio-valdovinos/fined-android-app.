// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/styles/app_styles.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen ({super.key});

  @override
  State<RegisterScreen > createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Información'),
        content: const Text('Se envió un SMS a tu celular.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); 
              Navigator.pop(context); 
              Navigator.pushNamed(context, '/confirm');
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
      appBar: AppBar(
        title: const Text(''),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Stack(
            children: [
            Positioned(
            top: 285, //posición vertical
            left: 140, //posición horizontal
            child: Text('REGISTRARSE',
             style: TextStyle(
               color: Color(0xFF744880), //color para el texto
               fontSize: 19, //tamaño del texto
               fontFamily: 'Times New Roman', //tipo de texto
               fontWeight: FontWeight.bold, //texto en negritas
           ),
          ),
        ),

              Positioned(
                top: 325,
                left: 80,
                child: Text(
                  'NOMBRE',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 15,
                  ),
                ),
              ),

              Positioned(
                top: 355,
                left: 80,
                child: SizedBox(
                  width: 260,
                  height: 45,
                  child: TextFormField(
                    controller: _usernameController,
                    decoration: AppStyles.inputDecoration.copyWith(hintText: 'Nombre'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa tu nombre';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              
              Positioned(
                top: 425,
                left: 80,
                child: Text(
                  'TELÉFONO',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 15,
                  ),
                ),
              ),
              Positioned(
                top: 455,
                left: 80,
                child: SizedBox(
                  width: 260,
                  height: 45,
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: AppStyles.inputDecoration.copyWith(hintText: 'Teléfono'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa tu teléfono';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              Positioned(
                top: 530,
                left: 80,
                child: SizedBox(
                  width: 260,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {       
                      if (_formKey.currentState?.validate() ?? false) {
                        _handleRegister(); 
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Por favor completa los campos')),
                        );
                      }
                    },
                    style: AppStyles.primaryButtonStyle,
                    child: const Text(
                      'Enviar contraseña',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              
              Positioned(
              top: 115, 
              left: 125,
              child: Image.asset(
                'assets/images/image3.jpg', 
              //Tamaño  
                width: 160, 
                height: 160, 
              ),
            ),

            Positioned(
              top: 10, //borde inferior
              right: 10, //borde derecho
              child: Image.asset('assets/images/image1.jpg', 
                width: 150, 
                height: 110, 
              ),
            ),

            Positioned(
              bottom: 10, //borde inferior
              left: 10, //borde izquierdo
              child: Image.asset(
                'assets/images/image2.jpg', 
                width: 150, 
                height: 110, 
              ),
            ),

            ],
          ),
        ),
      ),
    );
  }
}