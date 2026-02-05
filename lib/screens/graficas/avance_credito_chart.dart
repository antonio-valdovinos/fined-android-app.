import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class AvanceCreditoChart extends StatefulWidget {
  final String userId;
  const AvanceCreditoChart({super.key, required this.userId});

  @override
  State<AvanceCreditoChart> createState() => _AvanceCreditoChartState();
}

class _AvanceCreditoChartState extends State<AvanceCreditoChart> {
  List<SplineData> chartData = [];
  double creditoInicial = 0;
  double creditoRestanteActual = 0;
  double pagoFinal = 0; // ✅ Se agregó para mostrar el valor exacto en la gráfica
  TooltipBehavior _tooltipBehavior = TooltipBehavior(enable: true);
  ZoomPanBehavior _zoomPanBehavior = ZoomPanBehavior(enablePinching: true);

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final creditosSnap = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.userId)
        .collection('Créditos')
        .where('Estado', isEqualTo: 'pendiente')
        .limit(1)
        .get();

    if (creditosSnap.docs.isEmpty) return;

    final credito = creditosSnap.docs.first;
    final data = credito.data();
    final fechaInicio = (data['fechaInicio'] as Timestamp).toDate();
    final fechaVencimiento = (data['fechaVencimiento'] as Timestamp).toDate();
    creditoInicial = (data['Préstamo'] as num).toDouble();
    pagoFinal = (data['PagoFinal'] as num).toDouble(); // ✅ Tomamos PagoFinal

    final totalSemanas = fechaVencimiento.difference(fechaInicio).inDays ~/ 7;

    List<double> creditoRestante = List.filled(totalSemanas + 1, creditoInicial);
    List<double> gananciasNetas = List.filled(totalSemanas + 1, 0);

    // 🔸 Abonos
    final abonosSnap = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.userId)
        .collection('Créditos')
        .doc(credito.id)
        .collection('Abonos')
        .get();

    for (var doc in abonosSnap.docs) {
      final abono = doc.data();
      final fecha = (abono['fecha'] as Timestamp).toDate();
      final cantidad = (abono['cantidad'] as num).toDouble();
      final semana = fecha.difference(fechaInicio).inDays ~/ 7;
      for (int i = semana; i < creditoRestante.length; i++) {
        creditoRestante[i] -= cantidad;
      }
    }

    creditoRestanteActual = creditoRestante[
        (DateTime.now().difference(fechaInicio).inDays ~/ 7)
            .clamp(0, totalSemanas)];

    // 📅 Ganancias
    final gananciasSnap = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.userId)
        .collection('Ganancias')
        .where('fecha',
            isGreaterThanOrEqualTo: Timestamp.fromDate(fechaInicio))
        .where('fecha',
            isLessThanOrEqualTo: Timestamp.fromDate(fechaVencimiento))
        .get();

    Map<int, double> gananciasPorSemana = {};
    for (var doc in gananciasSnap.docs) {
      final g = doc.data();
      final fecha = (g['fecha'] as Timestamp).toDate();
      final cantidad = (g['total'] as num).toDouble();
      final semana = fecha.difference(fechaInicio).inDays ~/ 7;
      gananciasPorSemana[semana] =
          (gananciasPorSemana[semana] ?? 0) + cantidad;
    }

    // 💸 Gastos
    final gastosSnap = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.userId)
        .collection('Gastos')
        .where('fecha',
            isGreaterThanOrEqualTo: Timestamp.fromDate(fechaInicio))
        .where('fecha',
            isLessThanOrEqualTo: Timestamp.fromDate(fechaVencimiento))
        .get();

    Map<int, double> gastosPorSemana = {};
    for (var doc in gastosSnap.docs) {
      final g = doc.data();
      final fecha = (g['fecha'] as Timestamp).toDate();
      final cantidad = (g['total'] ?? g['Cantidad'] ?? 0).toDouble();
      final semana = fecha.difference(fechaInicio).inDays ~/ 7;
      gastosPorSemana[semana] = (gastosPorSemana[semana] ?? 0) + cantidad;
    }

    // ✅ Cálculo de ganancias netas acumuladas
    double acumulada = 0;
    for (int i = 0; i <= totalSemanas; i++) {
      final ganancia = gananciasPorSemana[i] ?? 0;
      final gasto = gastosPorSemana[i] ?? 0;
      acumulada += ganancia - gasto;
      gananciasNetas[i] = acumulada;
    }

    // 📊 Construcción de datos para la gráfica
    for (int i = 0; i <= totalSemanas; i++) {
      chartData.add(SplineData(i, creditoRestante[i], gananciasNetas[i]));
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return chartData.isEmpty
        ? const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No hay datos para mostrar'),
          )
        : Column(
            children: [
              const SizedBox(height: 10),
              Text("Crédito pendiente",
                  style: Theme.of(context).textTheme.titleMedium),
              Text("\$${pagoFinal.toStringAsFixed(0)}", // ✅ Aquí se muestra el valor real de PagoFinal
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 10),
              Expanded(
                child: SfCartesianChart(
                  tooltipBehavior: _tooltipBehavior,
                  zoomPanBehavior: _zoomPanBehavior,
                  legend: const Legend(
                    isVisible: true,
                    position: LegendPosition.bottom,
                    overflowMode: LegendItemOverflowMode.wrap,
                  ),
                  primaryXAxis: CategoryAxis(
                    title: AxisTitle(text: 'Semana'),
                  ),
                  primaryYAxis: NumericAxis(
                    title: AxisTitle(text: 'Dinero (\$)'),
                    minimum: 0,
                    maximum: creditoInicial + (creditoInicial * 0.2),
                    numberFormat: NumberFormat.compact(),
                  ),
                  series: <CartesianSeries<SplineData, String>>[
                    SplineAreaSeries<SplineData, String>(
                      name: 'Crédito pendiente',
                      animationDuration: 1500,
                      dataSource: chartData,
                      xValueMapper: (data, _) => 'S${data.semana + 1}',
                      yValueMapper: (data, _) => data.credito,
                      color: Colors.pink.shade100.withOpacity(0.5),
                      borderColor: Colors.pink,
                      borderWidth: 2,
                      markerSettings: const MarkerSettings(
                        isVisible: true,
                        shape: DataMarkerType.circle,
                        borderColor: Colors.pink,
                        borderWidth: 1.5,
                      ),
                    ),
                    SplineAreaSeries<SplineData, String>(
                      name: 'Ventas',
                      animationDuration: 1500,
                      dataSource: chartData,
                      xValueMapper: (data, _) => 'S${data.semana + 1}',
                      yValueMapper: (data, _) => data.ganancia,
                      color: Colors.teal.shade100.withOpacity(0.5),
                      borderColor: Colors.teal,
                      borderWidth: 2,
                      markerSettings: const MarkerSettings(
                        isVisible: true,
                        shape: DataMarkerType.diamond,
                        borderColor: Colors.teal,
                        borderWidth: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
  }
}

class SplineData {
  final int semana;
  final double credito;
  final double ganancia;

  SplineData(this.semana, this.credito, this.ganancia);
}
