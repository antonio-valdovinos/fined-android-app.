import 'package:flutter/material.dart';
import '../styles/app_styles.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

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
            const SizedBox(width: 20),
            const Text('Notificaciones',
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
            _buildFilterRow(),
            Expanded(
              child: ListView(
                children: [
                  _buildNotificationCard(context, Icons.attach_money, Colors.red, 'Es hora de establecer metas!', '/projection'),
                  _buildNotificationCard(context, Icons.trending_down, Colors.green, 'Ingresos bajos este mes', '/chat'),
                  _buildNotificationCard(context, Icons.payments, Colors.indigo, 'Pago', '/expenses'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderImage() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Image.asset(
        'assets/images/notificaciones.png',
        height: 180,
        width: double.infinity,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildFilterRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
              Icon(Icons.arrow_upward, size: 18, color: Colors.black),
              SizedBox(width: 4),
              Text('Orden por', style: TextStyle(color: Colors.black)),
            ],
          ),
          Row(
            children: const [
              Text('Últimas 24h', style: TextStyle(color: Colors.black)),
              Icon(Icons.keyboard_arrow_down, color: Colors.black),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, IconData icon, Color color, String text, String route) {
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
}