import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/styles/app_styles.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productoController = TextEditingController();
  final _cantidadController = TextEditingController();
  final _precioController = TextEditingController();
  bool _isLoading = false;
  String? _userDocId;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? noDeRegistro = prefs.getString('noDeRegistro');

    if (noDeRegistro == null) return;

    try {
      QuerySnapshot userSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('noDeRegistro', isEqualTo: noDeRegistro)
          .get();

      if (userSnapshot.docs.isNotEmpty) {
        setState(() {
          _userDocId = userSnapshot.docs.first.id;
        });
      }
    } catch (e) {
      print("❌ Error al obtener el documento del usuario: $e");
    }
  }

  Future<void> _registerProduct() async {
    if (!_formKey.currentState!.validate() || _userDocId == null) return;

    setState(() => _isLoading = true);

    try {
      final inventarioRef = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_userDocId)
          .collection('Inventario');

      final query = await inventarioRef
          .where('producto', isEqualTo: _productoController.text.trim())
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        // 🔁 Ya existe → suma cantidad
        final doc = query.docs.first;
        final data = doc.data();
        final cantidadActual = (data['cantidad'] as num?)?.toInt() ?? 0;

        await inventarioRef.doc(doc.id).update({
          'cantidad': cantidadActual + int.parse(_cantidadController.text),
          'fecha': DateTime.now(),
        });
      } else {
        // ➕ Nuevo producto
        await inventarioRef.add({
          'producto': _productoController.text.trim(),
          'cantidad': int.parse(_cantidadController.text),
          'precio': double.parse(_precioController.text),
          'fecha': DateTime.now(),
        });
      }


      await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(_userDocId)
        .collection('Historial')
        .add({
          'producto': _productoController.text.trim(),
          'cantidad': int.tryParse(_cantidadController.text) ?? 0,
          'precio': double.tryParse(_precioController.text) ?? 0.0,
          'fecha': Timestamp.fromDate(DateTime.now()),
          'origen': 'Inventario',
          'fechaEliminado': FieldValue.serverTimestamp(),
        });


      _productoController.clear();
      _cantidadController.clear();
      _precioController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al registrar el producto: $e')),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.backgroundColor,
      appBar: AppBar(
        title: const Text('Inventario', style: AppStyles.titleStyle),
        backgroundColor: Colors.white.withOpacity(0.5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _userDocId == null
                ? const Center(child: CircularProgressIndicator())
                : StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('usuarios')
                        .doc(_userDocId)
                        .collection('Inventario')
                        .orderBy('fecha', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(child: Text('No hay productos en el inventario'));
                      }

                      return ListView(
                        padding: const EdgeInsets.all(16),
                        children: snapshot.data!.docs.map((doc) {
                          var data = doc.data() as Map<String, dynamic>;

                          return Slidable(
                            key: Key(doc.id),
                            endActionPane: ActionPane(
                              motion: const DrawerMotion(),
                              extentRatio: 0.35,
                              children: [
                                SlidableAction(
                                  onPressed: (_) => _editarProducto(doc.id, data),
                                  backgroundColor: AppStyles.primaryColor,
                                  
                                  icon: Icons.edit,
                                  foregroundColor: Colors.white,
                                  label: 'Editar',
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                SlidableAction(
                                  onPressed: (_) => _eliminarProducto(doc.id),
                                  backgroundColor: AppStyles.negativeColor,
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete,
                                  label: 'Eliminar',
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ],
                            ),
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              decoration: AppStyles.cardDecoration,
                              child: ListTile(
                                title: Text(
                                  data['producto'] ?? 'Producto desconocido',
                                  style: AppStyles.subtitleStyle,
                                ),
                                subtitle: Text(
                                  'Cantidad: ${data['cantidad'] ?? 'N/A'} - Precio: \$${data['precio'] ?? 'N/A'}',
                                  style: AppStyles.normalTextStyle,
                                ),
                                trailing: data['fecha'] != null
                                    ? Text(
                                        '${(data['fecha'] as Timestamp).toDate().hour}:${(data['fecha'] as Timestamp).toDate().minute.toString().padLeft(2, '0')}',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                      )
                                    : null,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _showAddProductDialog,
              style: AppStyles.primaryButtonStyle,
              child: const Text('Agregar Producto o Servicio'),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddProductDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar Producto o Servicio', style: AppStyles.subtitleStyle),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _productoController,
                  decoration: const InputDecoration(
                    labelText: 'Producto o Servicio',
                    border: OutlineInputBorder(),
                  ),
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
                  controller: _precioController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Precio',
                    border: OutlineInputBorder(),
                    prefixText: '\$ ',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                _registerProduct();
                Navigator.pop(context);
              },
              style: AppStyles.primaryButtonStyle,
              child: const Text('Agregar'),
            ),
          ],
        );
      },
    );
  }

  void _editarProducto(String docId, Map<String, dynamic> data) {
    final productoCtrl = TextEditingController(text: data['producto']);
    final cantidadCtrl = TextEditingController(text: data['cantidad'].toString());
    final precioCtrl = TextEditingController(text: data['precio'].toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar producto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: productoCtrl, decoration: const InputDecoration(labelText: 'Producto')),
            TextField(controller: cantidadCtrl, decoration: const InputDecoration(labelText: 'Cantidad'), keyboardType: TextInputType.number),
            TextField(controller: precioCtrl, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('usuarios')
                  .doc(_userDocId)
                  .collection('Inventario')
                  .doc(docId)
                  .update({
                'producto': productoCtrl.text.trim(),
                'cantidad': int.tryParse(cantidadCtrl.text) ?? 0,
                'precio': double.tryParse(precioCtrl.text) ?? 0.0,
                'fecha': DateTime.now(),
              });
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _eliminarProducto(String docId) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: const Text('¿Seguro que quieres eliminar este producto del inventario?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_userDocId)
          .collection('Inventario')
          .doc(docId)
          .delete();
    }
  }

  Widget _buildRoundedActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required BorderRadius borderRadius,
    required void Function(BuildContext) onPressed,
  }) {
    return CustomSlidableAction(
      onPressed: onPressed,
      backgroundColor: Colors.transparent,
      child: Container(
        height: double.infinity,
        width: 60,
        decoration: BoxDecoration(
          color: color,
          borderRadius: borderRadius,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.white)),
          ],
        ),
      ),
    );
  }


}
