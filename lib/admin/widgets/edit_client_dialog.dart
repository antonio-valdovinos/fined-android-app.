import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditClientDialog extends StatefulWidget {
  final String usuarioId;
  final Map<String, dynamic> usuarioData;

  const EditClientDialog({super.key, required this.usuarioId, required this.usuarioData});

  @override
  _EditClientDialogState createState() => _EditClientDialogState();
}

class _EditClientDialogState extends State<EditClientDialog> {
  late TextEditingController nameController;
  late TextEditingController lastNameController;
  late TextEditingController motherLastNameController;
  late TextEditingController addressController;
  late TextEditingController companyController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController usernameController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.usuarioData['nombre']);
    lastNameController = TextEditingController(text: widget.usuarioData['apellidoPaterno']);
    motherLastNameController = TextEditingController(text: widget.usuarioData['apellidoMaterno']);
    addressController = TextEditingController(text: widget.usuarioData['direccion']);
    companyController = TextEditingController(text: widget.usuarioData['empresa']);
    emailController = TextEditingController(text: widget.usuarioData['correo']);
    phoneController = TextEditingController(text: widget.usuarioData['telefono']);
    usernameController = TextEditingController(text: widget.usuarioData['username']);
  }

  void saveChanges() async {
    try {
      await FirebaseFirestore.instance.collection('usuarios').doc(widget.usuarioId).update({
        'nombre': nameController.text.trim(),
        'apellidoPaterno': lastNameController.text.trim(),
        'apellidoMaterno': motherLastNameController.text.trim(),
        'direccion': addressController.text.trim(),
        'empresa': companyController.text.trim(),
        'correo': emailController.text.trim(),
        'telefono': phoneController.text.trim(),
        'username': usernameController.text.trim(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Usuario actualizado correctamente")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error al actualizar usuario: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Editar Usuario"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nombre")),
          TextField(controller: lastNameController, decoration: const InputDecoration(labelText: "Apellido Paterno")),
          TextField(controller: motherLastNameController, decoration: const InputDecoration(labelText: "Apellido Materno")),
          TextField(controller: addressController, decoration: const InputDecoration(labelText: "Dirección")),
          TextField(controller: companyController, decoration: const InputDecoration(labelText: "Empresa")),
          TextField(controller: emailController, decoration: const InputDecoration(labelText: "Correo")),
          TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Teléfono")),
          TextField(controller: usernameController, decoration: const InputDecoration(labelText: "Username")),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
        ElevatedButton(onPressed: saveChanges, child: const Text("Guardar Cambios")),
      ],
    );
  }
}
