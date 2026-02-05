import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/add_client_dialog.dart';
import '../widgets/edit_client_dialog.dart';
import '../widgets/credit_dialog.dart';
import '../screens/user_details_screen.dart';
import '../../../styles/app_styles.dart'; // ✅ Importación correcta
import 'package:intl/intl.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  _UsersScreenState createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  String searchQuery = "";
  final DateFormat formatter = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppStyles.primaryColor,
        title: const Text('Usuarios', style: AppStyles.titleStyle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: "Buscar por nombre, empresa o username...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: AppStyles.inputBackground, // ✅ fondo input
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('usuarios').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
  return const Center(child: Text('❌ Error al cargar usuarios', style: TextStyle(color: Colors.white)));
}

if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
  return const Center(
    child: Text('No hay usuarios registrados.', style: TextStyle(color: Colors.white)),
  );
}


          var usuarios = snapshot.data!.docs;

          var usuariosFiltrados = usuarios.where((doc) {
            var usuario = doc.data() as Map<String, dynamic>;
            return usuario['nombre'].toLowerCase().contains(searchQuery) ||
                   usuario['empresa'].toLowerCase().contains(searchQuery) ||
                   usuario['username'].toLowerCase().contains(searchQuery);
          }).toList();

          return ListView.builder(
            itemCount: usuariosFiltrados.length,
            itemBuilder: (context, index) {
              var usuarioDoc = usuariosFiltrados[index];
              var usuario = usuarioDoc.data() as Map<String, dynamic>;
              final userId = usuarioDoc.id;

              return FutureBuilder<QuerySnapshot>(
                future: FirebaseFirestore.instance
                    .collection('usuarios')
                    .doc(userId)
                    .collection('Créditos')
                    .where('Estado', whereIn: ['pendiente', 'aprobado'])
                    .limit(1)
                    .get(),
                builder: (context, creditSnapshot) {
  if (creditSnapshot.hasError) {
    return const SizedBox.shrink(); // para evitar que rompa
  }

                  String? resumenCredito;

                  if (creditSnapshot.hasData && creditSnapshot.data!.docs.isNotEmpty) {
                    var credito = creditSnapshot.data!.docs.first.data() as Map<String, dynamic>;
                    double monto = (credito['Préstamo'] ?? 0).toDouble();
                    Timestamp? fecha = credito['fechaVencimiento'];
                    String vencimiento = fecha != null ? formatter.format(fecha.toDate()) : 'Fecha no disponible';
                    resumenCredito = '💰 Crédito activo: \$${monto.toStringAsFixed(0)} hasta $vencimiento';
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 3,
                    child: ExpansionTile(
                      leading: Icon(Icons.person, size: 40, color: AppStyles.primaryColor), // ✅ color ícono
                      title: Text(usuario['nombre'] ?? 'Sin nombre', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Empresa: ${usuario['empresa'] ?? 'Sin empresa'}'),
                          if (resumenCredito != null) Text(resumenCredito, style: const TextStyle(color: Colors.deepPurple)),
                        ],
                      ),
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
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.visibility, color: Colors.green),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const UserDetailsScreen(userId: '',),
                                          settings: RouteSettings(arguments: userId),
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.edit, color: AppStyles.primaryColor),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => EditClientDialog(
                                          usuarioId: userId,
                                          usuarioData: usuario,
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.payments_outlined, color: Colors.purple),
                                    tooltip: "Ver Abonos",
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/abonos',
                                        arguments: userId,
                                      );
                                    },
                                  ),                                  
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () async {
                                      bool confirmDelete = await showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text("Eliminar Usuario"),
                                          content: const Text("¿Estás seguro de eliminar este usuario y todos sus datos? Esta acción no se puede deshacer."),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text("Cancelar"),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text("Eliminar"),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (!confirmDelete) return;

                                      try {
                                        final userRef = FirebaseFirestore.instance.collection('usuarios').doc(userId);

                                        final subcollections = ['Ganancias', 'Gastos', 'Créditos', 'Inventario', 'Chat', 'Notificaciones'];

                                        for (String sub in subcollections) {
                                          final subSnapshot = await userRef.collection(sub).get();

                                          for (final doc in subSnapshot.docs) {
                                            if (sub == 'Créditos') {
                                              final abonosSnapshot = await doc.reference.collection('Abonos').get();
                                              for (final abono in abonosSnapshot.docs) {
                                                await abono.reference.delete();
                                              }
                                            }

                                            await doc.reference.delete();
                                          }
                                        }

                                        await userRef.delete();

                                        if (mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text("✅ Usuario y todos sus datos fueron eliminados")),
                                          );
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text("❌ Error al eliminar: $e")),
                                          );
                                        }
                                      }
                                    },

                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_card, color: Colors.pink),
                                    tooltip: "Asignar Crédito",
                                    onPressed: () async {
                                      final query = await FirebaseFirestore.instance
                                          .collection('usuarios')
                                          .doc(userId)
                                          .collection('Créditos')
                                          .where('Estado', whereIn: ['pendiente', 'aprobado'])
                                          .limit(1)
                                          .get();

                                      if (query.docs.isNotEmpty) {
                                        final doc = query.docs.first;
                                        showDialog(
                                          context: context,
                                          builder: (context) => CreditDialog(
                                            userId: userId,
                                            docId: doc.id,
                                            existingData: doc.data(),
                                          ),
                                        );
                                      } else {
                                        showDialog(
                                          context: context,
                                          builder: (context) => CreditDialog(userId: userId),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppStyles.primaryColor, // ✅ botón agregar usuario
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const AddClientDialog(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
