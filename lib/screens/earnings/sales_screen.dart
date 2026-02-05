import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/styles/app_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController();
  final _conceptoController = TextEditingController();
  final _precioController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _selectedProduct;
  String? _selectedProductId;
  int _maxCantidad = 0;
  bool _isLoading = false;
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getString('userId') ?? "";
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _registerSale() async {
    if (!_formKey.currentState!.validate() || _selectedProduct == null || _selectedProductId == null) return;
    if (userId == null || userId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Usuario no identificado.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    int cantidadVendida = int.tryParse(_cantidadController.text) ?? 0;
    double precio = double.tryParse(_precioController.text) ?? 0.0;
    double total = cantidadVendida * precio;

    try {
      DocumentReference productRef = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Inventario')
          .doc(_selectedProductId);

      DocumentSnapshot productSnapshot = await productRef.get();

      if (productSnapshot.exists) {
        int stockActual = productSnapshot['cantidad'];
        int nuevoStock = stockActual - cantidadVendida;

        if (nuevoStock < 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No hay suficiente stock disponible.')),
          );
          setState(() => _isLoading = false);
          return;
        }

        await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(userId)
            .collection('Ganancias')
            .add({
          'producto': _selectedProduct,
          'cantidad': cantidadVendida,
          'precio': precio,
          'total': total,
          'concepto': _conceptoController.text,
          'fecha': Timestamp.fromDate(_selectedDate),
        });

        await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Historial')
          .add({
            'producto': _selectedProduct ?? '',
            'cantidad': int.tryParse(_cantidadController.text) ?? 0,
            'precio': double.tryParse(_precioController.text) ?? 0.0,
            'fecha': Timestamp.fromDate(_selectedDate),
            'concepto': _conceptoController.text,
            'origen': 'Ganancias',
            'fechaEliminado': FieldValue.serverTimestamp(),
          });

        await productRef.update({'cantidad': nuevoStock});
      }

      _cantidadController.clear();
      _conceptoController.clear();
      _precioController.clear();
      setState(() {
        _selectedProduct = null;
        _selectedProductId = null;
        _maxCantidad = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Venta registrada con éxito.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al registrar la venta: $e')),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.backgroundColor,
      appBar: AppBar(
        title: const Text('Registrar Venta', style: AppStyles.titleStyle),
        backgroundColor: Colors.white.withOpacity(0.5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: AppStyles.cardDecoration,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: AbsorbPointer(
                    child: TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Fecha: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        border: const OutlineInputBorder(),
                        suffixIcon: const Icon(Icons.calendar_today),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('usuarios')
                      .doc(userId)
                      .collection('Inventario')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const CircularProgressIndicator();
                    var products = snapshot.data!.docs;
                    return DropdownButtonFormField<String>(
                      value: _selectedProduct,
                      items: products.map((doc) {
                        var data = doc.data() as Map<String, dynamic>? ?? {};
                        return DropdownMenuItem<String>(
                          value: data['producto'] ?? '',
                          child: Text(data['producto'] ?? 'Producto desconocido'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        var selectedDoc = products.firstWhere(
                          (doc) => (doc.data() as Map<String, dynamic>?)?['producto'] == value,
                          orElse: () => throw Exception('Producto no encontrado'),
                        );
                        var selectedData = selectedDoc.data() as Map<String, dynamic>? ?? {};
                        setState(() {
                          _selectedProduct = value;
                          _selectedProductId = selectedDoc.id;
                          _precioController.text = selectedData['precio']?.toString() ?? '0.0';
                          _maxCantidad = selectedData['cantidad'] ?? 0;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Producto o Servicio',
                        border: OutlineInputBorder(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cantidadController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _conceptoController,
                  decoration: const InputDecoration(
                    labelText: 'Concepto (Opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _registerSale,
                    style: AppStyles.primaryButtonStyle,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Aceptar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
