import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/styles/app_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime? _selectedDate;
  String? _userDocId;

  @override
  void initState() {
    super.initState();
    _loadUserDocId();
  }

  Future<void> _loadUserDocId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? noDeRegistro = prefs.getString('noDeRegistro');

    if (noDeRegistro == null) {
      print("⚠ No hay número de registro en SharedPreferences");
      return;
    }

    try {
      QuerySnapshot userSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('noDeRegistro', isEqualTo: noDeRegistro)
          .get();

      if (userSnapshot.docs.isNotEmpty) {
        setState(() {
          _userDocId = userSnapshot.docs.first.id;
        });
      } else {
        print("⚠ No se encontró el usuario con noDeRegistro: $noDeRegistro");
      }
    } catch (e) {
      print("❌ Error al obtener el documento del usuario: $e");
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Historial de Inventario y Ventas',
          style: AppStyles.titleStyle,
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          _buildDateFilter(),
          Expanded(
            child: _userDocId == null
                ? const Center(child: CircularProgressIndicator())
                : _buildHistoryList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilter() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.cardDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _selectDate(context),
            child: AbsorbPointer(
              child: TextFormField(
                decoration: InputDecoration(
                  labelText: _selectedDate == null
                      ? 'Seleccionar Fecha'
                      : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                  border: const OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => setState(() {}),
            style: AppStyles.primaryButtonStyle,
            child: const Text(
              'Filtrar',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_userDocId)
          .collection('Historial')
          .orderBy('fecha', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        var registros = snapshot.data!.docs;

        var registrosFiltrados = registros.where((doc) {
          var data = doc.data() as Map<String, dynamic>;
          if (_selectedDate == null) return true;
          var fecha = (data['fecha'] as Timestamp?)?.toDate();
          return fecha != null &&
              fecha.year == _selectedDate!.year &&
              fecha.month == _selectedDate!.month &&
              fecha.day == _selectedDate!.day;
        }).toList();

        if (registrosFiltrados.isEmpty) {
          return const Center(child: Text('No hay registros para esta fecha'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: registrosFiltrados.map((doc) {
            var data = doc.data() as Map<String, dynamic>;

            final String producto = data['producto'] ?? 'Desconocido';
            final int cantidad = data['cantidad'] ?? 0;
            final double precio = (data['precio'] as num?)?.toDouble() ?? 0.0;
            final String? concepto = data['concepto'];
            final DateTime? fecha = (data['fecha'] as Timestamp?)?.toDate();

            return Dismissible(
              key: Key(doc.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: AppStyles.negativeColor,
                  borderRadius: BorderRadius.circular(16), // 🔁 fondo rojo redondeado
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              confirmDismiss: (direction) async {
                return await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Eliminar registro'),
                    content: const Text('¿Deseas eliminar este registro del historial?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
                    ],
                  ),
                );
              },
              onDismissed: (_) async {
                await FirebaseFirestore.instance
                    .collection('usuarios')
                    .doc(_userDocId)
                    .collection('Historial')
                    .doc(doc.id)
                    .delete();
              },
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16), // ✅ tarjeta redondeada
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // ✅ también aquí
                  title: Text(producto, style: AppStyles.subtitleStyle),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cantidad: $cantidad - Precio: \$${precio.toStringAsFixed(0)}'),
                      Text(concepto != null ? '🛒 Venta: $concepto' : '📦 Producto agregado'),
                    ],
                  ),
                  trailing: fecha != null
                      ? Text(
                          '${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
              ),
            );

          }).toList(),
        );

      },
    );
  }
}
