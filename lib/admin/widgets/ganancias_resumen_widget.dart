import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GananciasResumenWidget extends StatelessWidget {
  final String userId;

  const GananciasResumenWidget({super.key, required this.userId});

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
              .collection('Ganancias')
              .get(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }

            final ganancias = snapshot.data!.docs
                .where((doc) => doc.id != 'default')
                .map((doc) => doc.data() as Map<String, dynamic>)
                .where((data) => data.containsKey('precio') && data.containsKey('fecha'))
                .toList();

            double total = ganancias.fold(0, (sum, item) => sum + (item['precio'] ?? 0));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('💰 Ganancias del mes: \$${total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...ganancias.take(5).map((data) {
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('- \$${(data['precio'] ?? 0).toStringAsFixed(2)}'),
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
