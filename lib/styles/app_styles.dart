import 'package:flutter/material.dart';

class AppStyles {
  // 🎨 Colores principales
  static const Color primaryColor = Color(0xFF3F8BE5); // Azul profesional
  static const Color backgroundColor = Colors.white;
  static const Color inputBackground = Color(0xFFDCEEFF); // Azulito claro
  static const Color textColor = Colors.black;

  // 📝 Estilos de texto
  static const TextStyle titleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: textColor,
  );

  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: textColor,
  );

  static const TextStyle normalTextStyle = TextStyle(
    fontSize: 14,
    color: textColor,
  );

  static TextStyle percentageStyle(bool isNegative) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: isNegative ? Colors.red : Colors.green,
      );

  // 🔘 Botón principal
  static final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: primaryColor,
  foregroundColor: Colors.white,
  elevation: 6,
  shadowColor: Colors.black.withOpacity(0.2),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(30),
  ),
  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
  textStyle: const TextStyle(
    fontSize: 15.5,
    fontWeight: FontWeight.bold,
  ),
);


  // 🧊 Estilo para cajas de texto bonitas
  static final InputDecoration inputDecoration = InputDecoration(
    filled: true,
    fillColor: inputBackground,
    hintStyle: TextStyle(color: Colors.grey[700]),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.transparent),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: primaryColor, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
  );

  // 🧾 Decoración de tarjeta general
  static final BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ],
  );

  // 🌟 Contenedor de ayuda
  static final BoxDecoration helpSectionDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(25),
    boxShadow: [
      BoxShadow(
        color: Colors.grey.withOpacity(0.1),
        blurRadius: 6,
        offset: const Offset(0, 3),
      ),
    ],
  );

  // ✨ Tarjetas de "descubre más"
  static final BoxDecoration discoverCardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    boxShadow: [
      BoxShadow(
        color: Colors.grey.withOpacity(0.15),
        blurRadius: 5,
        offset: const Offset(0, 2),
      ),
    ],
  );

  // 🟢 Indicador positivo
  static const Color positiveColor = Color(0xFF70C1B3);

  // 🔴 Indicador negativo
  static const Color negativeColor = Color(0xFFEE6C4D);

  // 🌌 Gradiente azul tipo dashboard
static const LinearGradient dashboardGradient = LinearGradient(
  colors: [Color(0xFF3F8BE5), Color(0xFF265DAB)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// 🧾 Título blanco grande con sombra
static const TextStyle headerWhiteStyle = TextStyle(
  fontSize: 28,
  fontWeight: FontWeight.bold,
  color: Colors.white,
  shadows: [
    Shadow(
      blurRadius: 4,
      color: Colors.black26,
      offset: Offset(2, 3),
    ),
  ],
);

}
