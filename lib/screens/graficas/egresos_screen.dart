import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/styles/app_styles.dart';
import 'dart:math';
import 'colores.dart'; 

class EgresosScreen extends StatefulWidget {
  const EgresosScreen({super.key});

  @override
  State<EgresosScreen> createState() => _EgresosScreenState();
}

class _EgresosScreenState extends State<EgresosScreen> {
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
      Map<String, double> gastoCantidad = {}; // Cambiar a tipo double para manejar montos
    double totalGastos = 0.0;

      QuerySnapshot gastosSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Gastos')
          .get();

      for (var doc in gastosSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('tipo de gasto') && data['tipo de gasto'] is String &&
        data.containsKey('cantidad') && data['cantidad'] is num) {
          String gasto = data['tipo de gasto'];
          double cantidad = (data['cantidad'] as num).toDouble();  
          gastoCantidad[gasto] = (gastoCantidad[gasto] ?? 0.0) + cantidad;
          totalGastos += cantidad;
        }
      }
      List<ChartData> newChartData = gastoCantidad.entries.map((entry) {
      double porcentaje = (entry.value / totalGastos) * 100;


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
            const Text('Egresos', style: TextStyle(color: Colors.black, fontSize: 20)),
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
                  title: ChartTitle(text: 'Distribución de Egresos'),
                  series: <CircularSeries<ChartData, String>>[
                    PieSeries<ChartData, String>(
                      dataSource: chartData,
                      pointColorMapper: (ChartData data, _) => data.color,
                      xValueMapper: (ChartData data, _) => data.x,
                      yValueMapper: (ChartData data, _) => data.y,
                      dataLabelSettings: DataLabelSettings(
                        isVisible: true,
                        labelIntersectAction: LabelIntersectAction.shift,
                        labelPosition: ChartDataLabelPosition.inside,
                        builder: (dynamic data, dynamic point, dynamic series, int pointIndex, int seriesIndex) {
                          return Text(
                            '${point.x}\n${point.y.toStringAsFixed(0)}%', 
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 10,  // Reducir el tamaño del texto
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
