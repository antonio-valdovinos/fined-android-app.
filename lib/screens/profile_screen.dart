import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../styles/app_styles.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String nombre = "Cargando...";
  String fechaRegistro = "Fecha no disponible";
  File? _imageFile;
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final file = File(pickedFile.path);
      final userId = (await SharedPreferences.getInstance()).getString('userId');
      final storageRef = FirebaseStorage.instance.ref().child('avatars/$userId.jpg');

      await storageRef.putFile(file);
      final url = await storageRef.getDownloadURL();

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('profileImageUrl', url);

      setState(() {
        _imageFile = file;
        _profileImageUrl = url;
      });
    }
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      nombre = prefs.getString('nombre') ?? "Usuario";
      _profileImageUrl = prefs.getString('profileImageUrl');

      final fechaStr = prefs.getString('fechaRegistro');
      if (fechaStr != null) {
        final fecha = DateTime.parse(fechaStr);
        final formato = DateFormat("d 'de' MMMM 'de' y", 'es_ES');
        fechaRegistro = formato.format(fecha);
      } else {
        fechaRegistro = "Fecha no disponible";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.backgroundColor,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/image3.jpg',
              height: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const SizedBox(width: 15),
            const Text(
              'Ajustes',
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white.withOpacity(0.5),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Encabezado con avatar
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _pickAndUploadImage,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: _profileImageUrl != null
                                    ? Image.network(
                                        _profileImageUrl!,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.asset(
                                        'assets/images/default_avatar.png',
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text("Toca la imagen para cambiarla", style: TextStyle(fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 16),
                            Text(
                              nombre, // ✅ Muestra el nombre real del usuario
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Usuario desde: $fechaRegistro', // ✅ Muestra la fecha de creación real
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    // Opciones del menú como contenedores
                    _buildMenuOption(
                      context,
                      Icons.help_outline,
                      'Ayuda',
                      'Respuesta a dudas',
                      () {
                        // TODO: Implementar acción de ayuda
                      },
                    ),
                    _buildMenuOption(
                      context,
                      Icons.person_outline,
                      'Datos personales',
                      'Editar datos',
                      () {
                        // TODO: Implementar edición de datos
                      },
                    ),
                    _buildMenuOption(
                      context,
                      Icons.security,
                      'Seguridad',
                      'Cambio de clave',
                      () {
                        // TODO: Implementar cambio de contraseña
                      },
                    ),
                    _buildMenuOption(
                      context,
                      Icons.brightness_6,
                      'Modo del tema',
                      'Claro/Obscuro',
                      () {
                        // TODO: Implementar cambio de tema
                      },
                    ),
                    _buildMenuOption(
                      context,
                      Icons.exit_to_app,
                      'Cerrar sesión',
                      'Salir de la cuenta',
                      () {
                        // Mostrar diálogo de confirmación
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Cerrar sesión'),
                              content: const Text('¿Estás seguro que deseas cerrar sesión?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    SharedPreferences prefs = await SharedPreferences.getInstance();
                                    await prefs.clear(); // Limpia los datos

                                    if (!mounted) return;
                                    Navigator.of(context).pop(); // Cierra el diálogo

                                    // Vuelve a la pantalla principal eliminando el historial de navegación
                                    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                                  },
                                  child: const Text('Confirmar'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  // Método para construir las opciones del menú
  Widget _buildMenuOption(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      height: 76,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: Colors.black,
                  size: 32,
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
