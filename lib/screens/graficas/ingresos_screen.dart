import 'dart:math'; // Necesario para usar Random
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/styles/app_styles.dart';
import 'colores.dart'; 

class IngresosScreen extends StatefulWidget {
  const IngresosScreen({super.key});

  @override
  State<IngresosScreen> createState() => _IngresosScreenState();
}

class _IngresosScreenState extends State<IngresosScreen> {
  String? userId;
  bool _isLoading = true;
  List<ChartData> chartData = [];
  List<int> coloresUsados = []; 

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

    if (userId!.isNotEmpty) {
      _calculateFinancialData();
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _calculateFinancialData() async {
    if (userId == null || userId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se encontró el usuario. Por favor, inicia sesión.'))
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      Map<String, int> productoFrecuencia = {};

      QuerySnapshot gananciasSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Ganancias')
          .get();

      for (var doc in gananciasSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('producto') && data['producto'] is String) {
          String producto = data['producto'];
          productoFrecuencia[producto] = (productoFrecuencia[producto] ?? 0) + 1;
        }
      }

      int totalVentas = productoFrecuencia.values.fold(0, (a, b) => a + b);

      List<ChartData> newChartData = productoFrecuencia.entries.map((entry) {
        double porcentaje = (entry.value / totalVentas) * 100;

        // Seleccionar un color aleatorio de la lista de colores pastel
        Random random = Random();
        Color color;

        if (coloresUsados.length < Colores.pastelColors.length) {
          int randomIndex;
          do {
            randomIndex = random.nextInt(Colores.pastelColors.length);
          } while (coloresUsados.contains(randomIndex)); // Asegura que no se repita el color

          color = Colores.pastelColors[randomIndex];
          coloresUsados.add(randomIndex); // Registrar el color utilizado
        } else {
          //Reiniciar la lista de colores usados
          coloresUsados.clear();
          int randomIndex = random.nextInt(Colores.pastelColors.length);
          color = Colores.pastelColors[randomIndex];
          coloresUsados.add(randomIndex); // Registrar el color utilizado
        }

        return ChartData(entry.key, porcentaje, color);
      }).toList();

      setState(() {
        chartData = newChartData;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hubo un error al calcular los datos financieros.')) 
      );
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
            Image.asset('assets/images/image3.jpg', height: 50),
            const SizedBox(width: 10),
            const SizedBox(width: 50),
            const Text('Ingresos', style: TextStyle(color: Colors.black, fontSize: 20)),
          ],
        ),
        backgroundColor: Colors.white.withOpacity(0.5),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: _isLoading
            ? CircularProgressIndicator()
            : Container(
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
                  title: ChartTitle(text: 'Distribución de Ventas'),
                  series: <CircularSeries<ChartData, String>>[
                    PieSeries<ChartData, String>(
                      dataSource: chartData,
                      pointColorMapper: (ChartData data, _) => data.color,
                      xValueMapper: (ChartData data, _) => data.x,
                      yValueMapper: (ChartData data, _) => data.y,
                      dataLabelSettings: DataLabelSettings(
                        isVisible: true,
                        labelIntersectAction: LabelIntersectAction.none,
                        labelPosition: ChartDataLabelPosition.inside,
                        builder: (dynamic data, dynamic point, dynamic series, int pointIndex, int seriesIndex) {
                          return Text(
                            '${point.x}\n${point.y.toStringAsFixed(0)}%', // Nombre del producto y porcentaje
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          );
                        },
                      ),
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
