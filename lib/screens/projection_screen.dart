
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../styles/app_styles.dart';
import 'package:flutter_application_1/screens/graficas/avance_credito_chart.dart';


class ProjectionScreen extends StatefulWidget {
  const ProjectionScreen({super.key, required userId});

  @override
  State<ProjectionScreen> createState() => _ProjectionScreenState();
}

class _ProjectionScreenState extends State<ProjectionScreen> {
  double totalExpenses = 0.0;
  double totalEarnings = 0.0;
  double metaFinal = 0.0;
  String? userId;
  bool _isLoading = true;
  List<ChartData> chartData = [];

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    userId = prefs.getString('userId') ?? "";
    if (userId!.isNotEmpty) {
      _calculateTotalMeta();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _calculateTotalMeta() async {
    if (userId == null || userId!.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      double earnings = 0.0;
      double expenses = 0.0;

      var earningsSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Ganancias')
          .get();

      var expensesSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Gastos')
          .get();

      var creditSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Créditos')
          .get();

      for (var doc in earningsSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('total')) {
          earnings += (data['total'] as num).toDouble();
        }
      }

      for (var doc in expensesSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('cantidad')) {
          expenses += (data['cantidad'] as num).toDouble();
        }
      }

      List<ChartData> calculated = [];
      double acumulado = 0.0;

      for (var doc in creditSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('fechaInicio') && data.containsKey('fechaVencimiento') && data.containsKey('PagoFinal')) {
          Timestamp start = data['fechaInicio'];
          Timestamp end = data['fechaVencimiento'];
          double pagoFinal = (data['PagoFinal'] as num).toDouble();
          metaFinal = pagoFinal;

          DateTime startDate = start.toDate();
          DateTime endDate = end.toDate();
          int semanas = (endDate.difference(startDate).inDays / 7).round();
          double pagoSemanal = pagoFinal / semanas;

          for (int i = 0; i <= semanas; i++) {
            acumulado += earnings - expenses;
            acumulado = acumulado.clamp(0, metaFinal);
            calculated.add(ChartData('S${i + 1}', acumulado));
          }
        }
      }

      setState(() {
        totalEarnings = earnings;
        totalExpenses = expenses;
        chartData = calculated;
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.backgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
  'assets/images/image3.jpg',
  height: 40,
  fit: BoxFit.contain,
),
            const SizedBox(width: 10),
            const Text('Proyección', style: TextStyle(color: Colors.black)),
          ],
        ),
        backgroundColor: Colors.white.withOpacity(0.5),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildResumenCard(),
                  const SizedBox(height: 16),
                  _buildProgressGraph(),
                  const SizedBox(height: 16),
                  _buildControlButtons(),
                ],
              ),
            ),
    );
  }

 Widget _buildResumenCard() {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Créditos')
          .where('Estado', isEqualTo: 'pendiente')
          .limit(1)
          .get(),
      builder: (context, snapshot) {
        double montoPrestamo = 0;
        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          final data = snapshot.data!.docs.first.data() as Map<String, dynamic>;
          montoPrestamo = (data['Préstamo'] as num).toDouble();
        }

        return Container(
          decoration: AppStyles.cardDecoration,
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Crédito Total',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('\$${montoPrestamo.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 32)),
                ],
              ),
              Image.asset('assets/images/proyeccion.png', width: 100),
            ],
          ),
        );
      },
    );
  }



  Widget _buildProgressGraph() {
  return Container(
    padding: const EdgeInsets.all(8),
    decoration: AppStyles.cardDecoration,
    height: 510,
    child: AvanceCreditoChart(userId: userId ?? ""),
  );
}


  Widget _buildControlButtons() {
  return Column(
    children: [
      const SizedBox(height: 10), // Más espacio entre gráfica y botones
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildButton('Ingresos', () => Navigator.pushNamed(context, '/graficas/ingresos')),
          _buildButton('Egresos', () => Navigator.pushNamed(context, '/graficas/egresos')),
        ],
      ),
      const SizedBox(height: 10), // ¡Este empuja los botones al fondo!
    ],
  );
}



  Widget _buildButton(String text, VoidCallback onTap) {
  return SizedBox(
    width: 140,
    height: 50,
    child: ElevatedButton(
      onPressed: onTap,
      style: AppStyles.primaryButtonStyle,
      child: Text(
        text,
        style: const TextStyle(color: Colors.white),
      ),
    ),
  );
}

}

class ChartData {
  final String label;
  final double value;

  ChartData(this.label, this.value);
}
