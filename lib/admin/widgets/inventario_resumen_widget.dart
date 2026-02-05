import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class InventarioResumenWidget extends StatelessWidget {
  final String userId;

  const InventarioResumenWidget({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FutureBuilder<QuerySnapshot>(
          future: FirebaseFirestore.instance
              .collection('usuarios')
              .doc(userId)
              .collection('Inventario')
              .get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text('📦 Este usuario no tiene productos en su inventario.');
            }

            final inventario = snapshot.data!.docs.where((doc) => doc.id != 'default').toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📦 Inventario actual: ${inventario.length} productos',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...inventario.take(5).map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(data['producto'] ?? 'Producto sin nombre'),
                    subtitle: Text('Cantidad: ${data['cantidad'] ?? 'N/A'}'),
                  );
                }).toList()
              ],
            );
          },
        ),
      ),
    );
  }
}
