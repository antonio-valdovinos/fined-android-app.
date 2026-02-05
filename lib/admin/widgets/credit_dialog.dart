import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class CreditDialog extends StatefulWidget {
  final String userId;
  final String? docId;
  final Map<String, dynamic>? existingData;

  const CreditDialog({
    super.key,
    required this.userId,
    this.docId,
    this.existingData,
  });

  @override
  State<CreditDialog> createState() => _CreditDialogState();
}

class _CreditDialogState extends State<CreditDialog> {
  final TextEditingController abonoManualController = TextEditingController();
  final TextEditingController prestamoController = TextEditingController();
  final TextEditingController interesController = TextEditingController();
  final TextEditingController pagoFinalController = TextEditingController();

  final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
  DateTime? fechaInicio;
  DateTime? fechaVencimiento;
  DateTime fechaAbono = DateTime.now(); // nueva fecha de abono
  late bool isEditMode;

  @override
  void initState() {
    super.initState();
    isEditMode = widget.docId == null;

    if (widget.existingData != null) {
      prestamoController.text = widget.existingData!['Préstamo']?.toString() ?? '';
      interesController.text = widget.existingData!['Interés']?.toString() ?? '';
      pagoFinalController.text = widget.existingData!['PagoFinal']?.toString() ?? '';
      fechaInicio = (widget.existingData!['fechaInicio'] as Timestamp?)?.toDate();
      fechaVencimiento = (widget.existingData!['fechaVencimiento'] as Timestamp?)?.toDate();
    }
  }

  Future<void> registrarAbonoManual() async {
    if (widget.docId == null || widget.existingData == null) return;

    final double abono = double.tryParse(abonoManualController.text.trim()) ?? 0;
    final double pagoActual = (widget.existingData!['PagoFinal'] ?? 0).toDouble();

    if (abono <= 0 || abono > pagoActual) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Monto inválido para abono.')),
      );
      return;
    }

    final nuevoPago = pagoActual - abono;

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.userId)
        .collection('Créditos')
        .doc(widget.docId!)
        .update({
      'PagoFinal': nuevoPago,
      if (nuevoPago <= 0) 'Estado': 'Terminado',
    });

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.userId)
        .collection('Créditos')
        .doc(widget.docId!)
        .collection('Abonos')
        .add({
          'cantidad': abono,
          'fecha': Timestamp.fromDate(fechaAbono), // se usa la fecha elegida
        });

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('✅ Abono registrado: \$${abono.toStringAsFixed(2)}')),
    );
  }

  Future<void> finalizarCreditoManual() async {
    if (widget.docId == null) return;

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.userId)
        .collection('Créditos')
        .doc(widget.docId!)
        .update({'Estado': 'Terminado'});

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Crédito finalizado manualmente.')),
    );
  }

  Future<void> guardarEdicion() async {
    final double prestamo = double.tryParse(prestamoController.text.trim()) ?? 0;
    final double interes = double.tryParse(interesController.text.trim()) ?? 0;
    final double pagoFinal = double.tryParse(pagoFinalController.text.trim()) ?? 0;

    if (prestamo <= 0 || pagoFinal <= 0 || fechaInicio == null || fechaVencimiento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Completa todos los campos correctamente.')),
      );
      return;
    }

    Duration diferencia = fechaVencimiento!.difference(fechaInicio!);
    int meses = (diferencia.inDays / 30).ceil();

    final data = {
      'Préstamo': prestamo,
      'Interés': interes,
      'PagoFinal': pagoFinal,
      'fechaInicio': fechaInicio,
      'fechaVencimiento': fechaVencimiento,
      'Periodo': '$meses meses',
      'Estado': 'pendiente',
    };

    final ref = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.userId)
        .collection('Créditos');

    if (widget.docId != null) {
      await ref.doc(widget.docId!).update(data);
    } else {
      await ref.add(data);
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Crédito guardado correctamente.')),
    );
  }

  Future<void> pickDate({required bool isInicio}) async {
    final initialDate = isInicio ? fechaInicio ?? DateTime.now() : fechaVencimiento ?? DateTime.now();
    final newDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (newDate != null) {
      setState(() {
        if (isInicio) {
          fechaInicio = newDate;
        } else {
          fechaVencimiento = newDate;
        }
      });
    }
  }

  Future<void> pickAbonoDate() async {
    final newDate = await showDatePicker(
      context: context,
      initialDate: fechaAbono,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (newDate != null) {
      setState(() {
        fechaAbono = newDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.docId == null ? 'Asignar Nuevo Crédito' : 'Gestión de Crédito'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isEditMode) ...[
              Text("💵 Monto del Préstamo: \$${prestamoController.text}"),
              Text("📈 Interés: ${interesController.text}%"),
              Text("💳 Pago Final: \$${pagoFinalController.text}"),
              Text("📅 Fecha Inicio: ${fechaInicio != null ? dateFormat.format(fechaInicio!) : '-'}"),
              Text("⏰ Fecha Vencimiento: ${fechaVencimiento != null ? dateFormat.format(fechaVencimiento!) : '-'}"),
              const SizedBox(height: 20),
              const Divider(),
            ] else ...[
              TextField(
                controller: prestamoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Monto del Préstamo *'),
              ),
              TextField(
                controller: interesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Interés (%) - Opcional'),
              ),
              TextField(
                controller: pagoFinalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Pago Final *'),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Fecha Inicio:'),
                  TextButton(
                    onPressed: () => pickDate(isInicio: true),
                    child: Text(fechaInicio != null ? dateFormat.format(fechaInicio!) : 'Seleccionar'),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Fecha Vencimiento:'),
                  TextButton(
                    onPressed: () => pickDate(isInicio: false),
                    child: Text(fechaVencimiento != null ? dateFormat.format(fechaVencimiento!) : 'Seleccionar'),
                  ),
                ],
              ),
              const Divider(),
            ],
            if (widget.docId != null) ...[
              const Text("Registrar Abono Manual", style: TextStyle(fontWeight: FontWeight.bold)),
              TextField(
                controller: abonoManualController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Ej: 1000'),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('📅 Fecha del Abono:'),
                  TextButton(
                    onPressed: pickAbonoDate,
                    child: Text(dateFormat.format(fechaAbono)),
                  ),
                ],
              ),
            ]
          ],
        ),
      ),
      actions: [
        if (widget.docId != null && !isEditMode)
          TextButton(
            onPressed: () => setState(() => isEditMode = true),
            child: const Text('Editar', style: TextStyle(color: Colors.purple)),
          ),
        if (isEditMode)
          ElevatedButton(
            onPressed: guardarEdicion,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent),
            child: const Text('Guardar Cambios'),
          ),
        if (widget.docId != null)
          TextButton(
            onPressed: finalizarCreditoManual,
            child: const Text('Finalizar Crédito', style: TextStyle(color: Colors.red)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        if (widget.docId != null)
          ElevatedButton(
            onPressed: registrarAbonoManual,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
            child: const Text('Actualizar Abono'),
          ),
      ],
    );
  }
}
