import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/styles/app_styles.dart';

class TotalScreen extends StatefulWidget {
  const TotalScreen({super.key});

  @override
  State<TotalScreen> createState() => _TotalScreenState();
}

class _TotalScreenState extends State<TotalScreen> {
  double totalExpenses = 0.0;
  String? userId;
  bool _isLoading = true;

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

  print("Usuario cargado desde SharedPreferences: $userId"); 

  if (userId!.isNotEmpty) {
    _calculateTotalGastos();
  } else {
    setState(() {
      _isLoading = false; 
    });
  }
}

  Future<void> _calculateTotalGastos() async {
    if (userId == null || userId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se encontró el usuario. Por favor, inicia sesión.'))
      );
      return;
    }
    
    setState(() => _isLoading = true);

    
    try {
    QuerySnapshot gananciasSnapshot = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userId)
        .collection('Gastos')
        .get();

    double total = 0.0;

    for (var doc in gananciasSnapshot.docs) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('cantidad') && data['cantidad'] is num) {
          total += (data['cantidad'] as num).toDouble(); 
        }
      }
    }

    setState(() {
      totalExpenses = total;
    });

  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Hubo un error al calcular los gastos.'))
    );
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}

  @override
  Widget build(BuildContext context) {
    final List<ChartData> chartData = [
      ChartData('David', 25, Colors.blue),
      ChartData('Steve', 38, Colors.red),
      ChartData('Jack', 34, Colors.green),
      ChartData('Otros', 52, Colors.orange),
    ];

    return Scaffold(
      backgroundColor: AppStyles.backgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/image3.jpg', height: 50),
            const SizedBox(width: 10),
            const SizedBox(width: 50),
            const Text('Credito', style: TextStyle(color: Colors.black, fontSize: 20)),
          ],
        ),
        backgroundColor: Colors.white.withOpacity(0.5),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: SfCircularChart(
            title: ChartTitle(text: 'Distribución Total'),
            series: <CircularSeries<ChartData, String>>[
              PieSeries<ChartData, String>(
                dataSource: chartData,
                pointColorMapper: (ChartData data, _) => data.color,
                xValueMapper: (ChartData data, _) => data.x,
                yValueMapper: (ChartData data, _) => data.y,
                dataLabelSettings: const DataLabelSettings(isVisible: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChartData {
  ChartData(this.x, this.y, [this.color]);
  final String x;
  final double y;
  final Color? color;
}