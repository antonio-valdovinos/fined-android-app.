import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UserCard extends StatelessWidget {
  final Map<String, dynamic> usuario;
  final VoidCallback onVer;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;
  final VoidCallback onAsignarCredito;

  const UserCard({
    super.key,
    required this.usuario,
    required this.onVer,
    required this.onEditar,
    required this.onEliminar,
    required this.onAsignarCredito,
  });

  @override
  Widget build(BuildContext context) {
    final DateFormat formato = DateFormat('dd MMM yyyy, hh:mm a');
    final fechaRegistro = usuario['fechaRegistro'];
    String fecha = fechaRegistro != null && fechaRegistro is Timestamp
        ? formato.format(fechaRegistro.toDate())
        : 'No disponible';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 3,
      child: ExpansionTile(
        leading: const Icon(Icons.person, size: 40, color: Colors.blueAccent),
        title: Text(usuario['nombre'] ?? 'Sin nombre', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Empresa: ${usuario['empresa'] ?? 'Sin empresa'}'),
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("📧 Correo: ${usuario['correo'] ?? 'No disponible'}"),
                Text("📍 Dirección: ${usuario['direccion'] ?? 'No disponible'}"),
                Text("📞 Teléfono: ${usuario['telefono'] ?? 'No disponible'}"),
                Text("🆔 Username: ${usuario['username'] ?? 'No disponible'}"),
                if (usuario['folio'] != null) Text("🧾 Folio: ${usuario['folio']}"),
                if (usuario['noDeRegistro'] != null) Text("🔢 Registro: ${usuario['noDeRegistro']}"),
                Text("📅 Registro: $fecha"),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(icon: const Icon(Icons.visibility, color: Colors.green), onPressed: onVer),
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: onEditar),
                    IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: onEliminar),
                    IconButton(
                      icon: const Icon(Icons.monetization_on, color: Colors.purple),
                      tooltip: 'Asignar Crédito',
                      onPressed: onAsignarCredito,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
