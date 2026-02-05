import 'package:cloud_firestore/cloud_firestore.dart';

class NotificacionHelper {
  /// 🔔 Crea una notificación para asesoría
  static Future<void> crearNotificacionAsesoria(String userId) async {
    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Notificaciones')
          .add({
        'mensaje': 'La usuaria solicitó ayuda',
        'estado': 'pendiente',
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Error al crear notificación: $e');
    }
  }

  /// 🔍 Verifica si un mensaje contiene palabras clave relacionadas con problemas
  static bool contienePalabraClave(String mensaje) {
    final claves = [
      'asesor', 'asesoría', 'ayuda', 'problema', 'persona',
      'urgente', 'duda', 'reclamo', 'no funciona', 'emergencia', 
      'necesito apoyo', 'no puedo', 'hola'
    ];
    final texto = mensaje.toLowerCase();
    return claves.any((palabra) => texto.contains(palabra));
  }

  /// 📚 Diccionario de respuestas automáticas (temas clave)
  static Map<String, Map<String, dynamic>> get mensajesTematicos => {
    "metas": {
      "respuesta": "Para establecer metas financieras, define objetivos claros y planifica pasos específicos.",
      "ruta": "/projection",
      "boton": "Ir a Establecer Metas",
    },
    "ventas": {
      "respuesta": "Puedes registrar tus ventas fácilmente desde la sección de ventas.",
      "ruta": "/earnings/sales",
      "boton": "Ir a Registrar Ventas",
    },
    "inventario": {
      "respuesta": "Llevar el control de tu inventario te permite tomar mejores decisiones.",
      "ruta": "/earnings/inventory",
      "boton": "Ir a Controlar Inventario",
    },
    "progreso": {
      "respuesta": "Puedes analizar tu progreso financieramente desde la sección de progreso.",
      "ruta": "/earnings/history",
      "boton": "Ir a Analizar Progreso",
    },
  };

  /// 🎯 Mensajes de tips financieros por meta
  static Map<String, String> get tipsFinancieros => {
    "ahorrar": '''
💡 Tips para Ahorrar:
1. Crea un presupuesto mensual y cúmplelo.
2. Automatiza tus ahorros semanalmente.
3. Reduce gastos innecesarios.
4. Fija metas de ahorro con recompensas.
''',
    "invertir": '''
📈 Tips para Invertir:
1. Investiga antes de invertir.
2. Diversifica tu inversión.
3. Piensa en el largo plazo.
4. Consulta con personas con experiencia.
''',
    "pagar": '''
📉 Tips para Pagar Deudas:
1. Prioriza deudas con intereses altos.
2. Establece un plan de pagos.
3. Considera consolidar deudas pequeñas.
4. Evita nuevas deudas mientras pagas las actuales.
''',
  };
}
