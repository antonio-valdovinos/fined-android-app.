import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AbonosScreen extends StatefulWidget {
  final String userId;

  const AbonosScreen({super.key, required this.userId});

  @override
  State<AbonosScreen> createState() => _AbonosScreenState();
}

class _AbonosScreenState extends State<AbonosScreen> {
  String? selectedCreditoId;
  final dateFormat = DateFormat('dd/MM/yyyy');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Abonos del Usuario")),
      body: Column(
        children: [
          FutureBuilder<QuerySnapshot>(
            future: FirebaseFirestore.instance
                .collection('usuarios')
                .doc(widget.userId)
                .collection('Créditos')
                .orderBy('fechaInicio', descending: true)
                .get(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final creditos = snapshot.data!.docs;
              if (creditos.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text("Este usuario no tiene créditos registrados."),
                );
              }

              // Seleccionar automáticamente el primer crédito
              if (selectedCreditoId == null && creditos.isNotEmpty) {
                selectedCreditoId = creditos.first.id;
              }

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: DropdownButtonFormField<String>(
                  value: selectedCreditoId,
                  items: creditos.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final fecha = (data['fechaInicio'] as Timestamp?)?.toDate();
                    final monto = data['Préstamo'] ?? 0;
                    final label = "\$${monto.toString()} - ${fecha != null ? dateFormat.format(fecha) : 'sin fecha'}";
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text(label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCreditoId = value;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: "Seleccionar Crédito",
                    border: OutlineInputBorder(),
                  ),
                ),
              );
            },
          ),
          const Divider(),
          if (selectedCreditoId != null)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('usuarios')
                    .doc(widget.userId)
                    .collection('Créditos')
                    .doc(selectedCreditoId)
                    .collection('Abonos')
                    .orderBy('fecha', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final abonos = snapshot.data!.docs;

                  print("📦 Total abonos encontrados: ${abonos.length}");
                  for (var ab in abonos) {
                    print(ab.data());
                  }

                  if (abonos.isEmpty) {
                    return const Center(child: Text("No hay abonos para este crédito."));
                  }

                  return ListView.builder(
                    itemCount: abonos.length,
                    itemBuilder: (context, index) {
                      final abono = abonos[index].data() as Map<String, dynamic>;
                      final cantidad = (abono['cantidad'] as num).toDouble();
                      final fecha = (abono['fecha'] as Timestamp).toDate();
                      return ListTile(
                        leading: const Icon(Icons.payments_outlined, color: Colors.green),
                        title: Text("Abono de \$${cantidad.toStringAsFixed(2)}"),
                        subtitle: Text("Fecha: ${dateFormat.format(fecha)}"),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}