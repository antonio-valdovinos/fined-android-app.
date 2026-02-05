import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GastosResumenWidget extends StatelessWidget {
  final String userId;

  const GastosResumenWidget({super.key, required this.userId});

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
              .collection('Gastos')
              .get(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }

            final gastos = snapshot.data!.docs
                .where((doc) => doc.id != 'default')
                .map((doc) => doc.data() as Map<String, dynamic>)
                .where((data) => data.containsKey('cantidad') && data.containsKey('fecha'))
                .toList();

            double total = gastos.fold(0, (sum, item) => sum + (item['cantidad'] ?? 0));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('🧾 Gastos del mes: \$${total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...gastos.take(5).map((data) {
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('- \$${(data['cantidad'] ?? 0).toStringAsFixed(2)}'),
                    subtitle: Text(
                      DateFormat('dd MMM yyyy').format((data['fecha'] as Timestamp).toDate()),
                    ),
                  );
                })
              ],
            );
          },
        ),
      ),
    );
  }
}
