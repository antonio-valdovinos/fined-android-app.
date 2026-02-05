import 'package:flutter/material.dart';
import '../widgets/ganancias_resumen_widget.dart';
import '../widgets/gastos_resumen_widget.dart';
import '../widgets/inventario_resumen_widget.dart';

class UserDetailsScreen extends StatelessWidget {
  const UserDetailsScreen({super.key, required String userId});

  @override
  Widget build(BuildContext context) {
    final String userId = ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen del Usuario'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            GananciasResumenWidget(userId: userId),
            GastosResumenWidget(userId: userId),
            InventarioResumenWidget(userId: userId),
          ],
        ),
      ),
    );
  }
}
