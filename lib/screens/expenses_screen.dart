import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../styles/app_styles.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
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
            const SizedBox(width: 40),
            const Text(
              'Gastos',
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
                  _buildExpenseCard(context, Icons.store, Colors.red, 'Inversión', '/expenses/investment'),
                  _buildExpenseCard(context, Icons.person, Colors.orange, 'Personal', '/expenses/personal'),
                  _buildExpenseCard(context, Icons.build, Colors.indigo, 'Servicios', '/expenses/services'),
                ],
              ),
            ),
            _buildTotalExpenses(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderImage() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Image.asset(
        'assets/images/gastos.png',
        height: 180,
        width: double.infinity,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildExpenseCard(BuildContext context, IconData icon, Color color, String text, String route) {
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

  Widget _buildTotalExpenses() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          '\$${totalExpenses.toStringAsFixed(2)}',
          style: AppStyles.titleStyle,
        ),
      ),
    );
  }
}