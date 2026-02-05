import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../styles/app_styles.dart';

class HomeDiscoverSection extends StatelessWidget {
  const HomeDiscoverSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Descubre más', style: AppStyles.titleStyle),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildDiscoverCard(
                  title: 'EducaTec',
                  description: 'Accede a formación y recursos para seguir creciendo tu negocio.\n\n',
                  image: 'assets/images/educatec_logo.jpg',
                  buttonText: 'Visitar',
                  url: 'https://www.facebook.com/share/15HVkjY2KE/', // URL real o de prueba
                ),
                _buildDiscoverCard(
                  title: 'TECNM',
                  description: 'Conoce los recursos educativos en asociación con el Instituto Tecnológico de la Costa Grande.',
                  image: 'assets/images/tec_logo.jpg',
                  buttonText: 'Conoce más',
                  url: 'https://www.facebook.com/TECNMCostaGrande', // URL real o de prueba
                ),
                _buildDiscoverCard(
                  title: 'Fined',
                  description: 'Conoce más sobre nosotros en nuestro Instagram.\n\n',
                  image: 'assets/images/image3.jpg',
                  buttonText: 'Visítanos',
                  url: 'https://www.instagram.com/fined_finanzas/', // URL real o de prueba
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscoverCard({
    required String title,
    required String description,
    required String image,
    required String buttonText,
    required String url,
  }) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      decoration: AppStyles.discoverCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(image, height: 150, width: double.infinity, fit: BoxFit.cover),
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
                  onPressed: () => _launchURL(url),
                  style: AppStyles.primaryButtonStyle,
                  child: Text(buttonText, style: const TextStyle(color: AppStyles.inputBackground)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'No se pudo abrir $url';
    }
  }
}
