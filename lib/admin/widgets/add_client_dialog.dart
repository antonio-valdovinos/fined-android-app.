import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../../../styles/app_styles.dart';

class AddClientDialog extends StatefulWidget {
  const AddClientDialog({super.key});

  @override
  _AddClientDialogState createState() => _AddClientDialogState();
}

class _AddClientDialogState extends State<AddClientDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController motherLastNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FirestoreService _firestoreService = FirestoreService();

  bool isValidEmail(String email) {
    return RegExp(r"^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
  }

  void saveClient() async {
    try {
      if (nameController.text.trim().isEmpty ||
          lastNameController.text.trim().isEmpty ||
          motherLastNameController.text.trim().isEmpty ||
          addressController.text.trim().isEmpty ||
          companyController.text.trim().isEmpty ||
          emailController.text.trim().isEmpty ||
          phoneController.text.trim().isEmpty ||
          usernameController.text.trim().isEmpty ||
          passwordController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Todos los campos son obligatorios")),
        );
        return;
      }

      if (!isValidEmail(emailController.text.trim())) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Correo inválido")),
        );
        return;
      }

      if (!RegExp(r"^[0-9]+$").hasMatch(phoneController.text.trim()) || phoneController.text.trim().length < 8) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Teléfono inválido")),
        );
        return;
      }

      bool exists = await _firestoreService.usernameExists(usernameController.text.trim());
      if (exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ El username ya está en uso")),
        );
        return;
      }

      int nextNumber = await _firestoreService.getNextUserNumber();

      Map<String, dynamic> newUser = {
        'nombre': nameController.text.trim(),
        'apellidoPaterno': lastNameController.text.trim(),
        'apellidoMaterno': motherLastNameController.text.trim(),
        'direccion': addressController.text.trim(),
        'empresa': companyController.text.trim(),
        'correo': emailController.text.trim(),
        'telefono': phoneController.text.trim(),
        'username': usernameController.text.trim(),
        'password': passwordController.text.trim(),
        'folio': "FOLIO-$nextNumber",
        'noDeRegistro': nextNumber.toString(),
      };

      await _firestoreService.addUserWithSubcollections(newUser);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Usuario registrado exitosamente")),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint("⚠️ Error al registrar usuario: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF265DAB), // fondo oscuro
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        "Agregar Usuario",
        style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _inputField(nameController, "Nombre"),
              _inputField(lastNameController, "Apellido Paterno"),
              _inputField(motherLastNameController, "Apellido Materno"),
              _inputField(addressController, "Dirección"),
              _inputField(companyController, "Empresa"),
              _inputField(emailController, "Correo"),
              _inputField(phoneController, "Teléfono"),
              _inputField(usernameController, "Username"),
              _inputField(passwordController, "Contraseña", isPassword: true),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancelar", style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          onPressed: saveClient,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 101, 71, 234),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text("Guardar", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _inputField(TextEditingController controller, String label, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black54),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        ),
      ),
    );
  }
}
