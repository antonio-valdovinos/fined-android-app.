import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_screen.dart'; // ✅ Importamos ChatScreen
import '../styles/app_styles.dart'; // ✅ Importamos estilos
import 'home_discover_section.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String nombre = "";
  String empresa = "";
  double balanceTotal =  0.0; 
  double totalEarnings = 0.0;
  double totalExpenses = 0.0;
  double pagoFinal = 0.0;


  String? userId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadUserId();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      nombre = prefs.getString('nombre') ?? "Usuario";
      empresa = prefs.getString('empresa') ?? "Empresa no definida";
    });
  }

  Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getString('userId') ?? "";
    });

    print("Usuario cargado desde SharedPreferences: $userId");

    if (userId!.isNotEmpty) {
      _ObtenerDatos();
    } else {
      setState(() {
        _isLoading = false; 
      });
    }
  }

  Future<void> _ObtenerDatos() async {
    if (userId == null || userId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se encontró el usuario. Por favor, inicia sesión.'))
      );
      return;
    }
  
    setState(() => _isLoading = true);

    try {
      
      double earnings = 0.0;
      double expenses = 0.0;
      double credito = 0.0;

      // Obtener los datos de ganancias y gastos
      QuerySnapshot earningsSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Ganancias')
          .get();
      
      QuerySnapshot expensesSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Gastos')
          .get();

      // Obtener los créditos
      QuerySnapshot creditoSnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Créditos')
          .get();

      for (var doc in earningsSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('total') && data['total'] is num) {
          earnings += (data['total'] as num).toDouble();
        }
      }

      for (var doc in expensesSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('cantidad') && data['cantidad'] is num) {
          expenses += (data['cantidad'] as num).toDouble();
        }
      }

      // Obtener el pago final de los créditos
      for (var doc in creditoSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('PagoFinal') && data['PagoFinal'] is num) {
          credito = (data['PagoFinal'] as num).toDouble();
        }

      }
      setState(() {
  balanceTotal = earnings - expenses;
  totalEarnings = earnings - expenses; 
  totalExpenses = expenses;
  pagoFinal = credito;
});


    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hubo un error al calcular los datos financieros.')),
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
            Image.asset(
  'assets/images/image3.jpg',
  height: 40,
  fit: BoxFit.contain,
),

            const SizedBox(width: 10),
            const SizedBox(width: 50),
            Text(
              nombre, // ✅ Muestra el nombre del usuario
              style: const TextStyle(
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceCard(),
              const SizedBox(height: 20),
              _buildTransactionList(totalEarnings, totalExpenses, pagoFinal),
              const SizedBox(height: 30),
              _buildHelpSection(context), // ✅ Ahora abre `ChatScreen`
              const SizedBox(height: 20),
              const HomeDiscoverSection(),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 Sección del Balance Total (dinero y porcentaje)
  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Balance de $empresa', style: AppStyles.titleStyle), // ✅ Muestra el nombre de la empresa
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '\$${balanceTotal.toStringAsFixed(2)}',
                    style: AppStyles.titleStyle.copyWith(fontSize: 35),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppStyles.positiveColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '+49,89%',
                      style: AppStyles.subtitleStyle.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Image.asset(
                'assets/images/image4.jpg',
                width: 100,
                height: 100,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
  /// 🔹 Sección de la lista de transacciones
  Widget _buildTransactionList(totalEarnings, totalExpenses, pagoFinal) {
    return Column(
      children: [
        _buildTransactionCard(
          amount: '\$${totalEarnings.toStringAsFixed(2)}',     
          id: '\$${totalEarnings.toStringAsFixed(2)}',
          percentage: '+4,89%',
          color: const Color(0xFF7B61FF),
        ),
        _buildTransactionCard(
          amount: '\$${totalExpenses.toStringAsFixed(2)}',
          id: '\$${totalExpenses.toStringAsFixed(2)}',
          percentage: '-54,23%',
          color: AppStyles.negativeColor,
          isNegative: true,
        ),
        _buildTransactionCard(
          amount: '\$${pagoFinal.toStringAsFixed(2)}',
          id: '\$${pagoFinal.toStringAsFixed(2)}',
          percentage: '+5,93%',
          color: AppStyles.primaryColor,
        ),
      ],
    );
  }

  /// 🔹 Tarjetas de transacciones
  Widget _buildTransactionCard({
    required String amount,
    required String id,
    required String percentage,
    required Color color,
    bool isNegative = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.cardDecoration,
      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.attach_money,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(id, style: AppStyles.subtitleStyle),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: AppStyles.subtitleStyle),
              Text(percentage, style: AppStyles.percentageStyle(isNegative)),
            ],
          ),
        ],
      ),
    );
  }

  /// 🔹 Sección de ayuda con botón para abrir `ChatScreen`
  Widget _buildHelpSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.helpSectionDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Solicita ayuda', style: AppStyles.titleStyle),
          const SizedBox(height: 10),
          Text(
            'Conoce tips y consejos para emprender tu negocio',
            style: AppStyles.subtitleStyle,
          ),
          const SizedBox(height: 15),
          Image.asset(
            'assets/images/ayuda.jpg',
            width: 110,
            height: 110,
          ),
          const SizedBox(height: 15),
          ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChatScreen()),
    );
  },
  style: AppStyles.primaryButtonStyle,
  child: const Text('Hablar con un asesor'), // ✅ sin modificar el color manualmente
),

        ],
      ),
    );
  }

  /// 🔹 Tarjetas de "Descubre más"
  Widget _buildDiscoverCard({
    required String title,
    required String description,
    required String image,
    required String buttonText,
  }) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      decoration: AppStyles.discoverCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(image, height: 120, width: double.infinity, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppStyles.subtitleStyle),
                const SizedBox(height: 4),
                Text(description, style: AppStyles.normalTextStyle),
                const SizedBox(height: 8),
                ElevatedButton(
  onPressed: () {},
  style: AppStyles.primaryButtonStyle,
  child: Text(buttonText), // ✅ sin TextStyle manual
),

              ],
            ),
          ),
        ],
      ),
    );
  }