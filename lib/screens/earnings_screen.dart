import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../styles/app_styles.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  double totalGanancias = 0.0;
  double totalGastos = 0.0;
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
    _calculateTotalGanancias();
  } else {
    setState(() {
      _isLoading = false; 
    });
  }
}

  Future<void> _calculateTotalGanancias() async {
    if (userId == null || userId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se encontró el usuario. Por favor, inicia sesión.'))
      );
      return;
    }
    
    setState(() => _isLoading = true);

    
    try {

      double total = 0.0;
      double gastos = 0.0;

    QuerySnapshot gananciasSnapshot = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userId)
        .collection('Ganancias')
        .get();
    
    QuerySnapshot gastosSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Gastos')
          .get();

    for (var doc in gananciasSnapshot.docs) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('total') && data['total'] is num) {
          total += (data['total'] as num).toDouble(); 
        }
      }
    }
    for (var doc in gastosSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('cantidad') && data['cantidad'] is num) {
          gastos += (data['cantidad'] as num).toDouble();
        }
      }

    setState(() {
      totalGastos = gastos;
      totalGanancias = total - gastos;
      
    });

  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Hubo un error al calcular las ganancias.'))
    );
  } finally {
    setState(() {
      _isLoading = false;
    });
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
            const Text(
              'Ganancias',
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeaderImage(),
            Expanded(
              child: ListView(
                children: [
                  _buildEarningsCard(context, Icons.attach_money, Colors.green, 'Ventas o servicios', '/earnings/sales'),
                  _buildEarningsCard(context, Icons.inventory_2, Colors.purple, 'Inventario', '/earnings/inventory'),
                  _buildEarningsCard(context, Icons.history, Colors.blue, 'Historial', '/earnings/history'),
                ],
              ),
            ),
            _buildTotalEarnings(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderImage() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Image.asset(
        'assets/images/ganancias.png',
        height: 180,
        width: double.infinity,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildEarningsCard(BuildContext context, IconData icon, Color color, String text, String route) {
    return Container(
      width: double.infinity,
      height: 120,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: AppStyles.cardDecoration,
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(text, style: AppStyles.titleStyle),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        onTap: () => Navigator.pushNamed(context, route),
      ),
    );
  }

  Widget _buildTotalEarnings() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          '\$${totalGanancias.toStringAsFixed(2)}',
          style: AppStyles.titleStyle,
        ),
      ),
    );
  }
}
