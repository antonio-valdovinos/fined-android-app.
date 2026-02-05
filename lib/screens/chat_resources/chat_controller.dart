import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/screens/chat_resources/chat_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notificacion_helper.dart';
import '../../styles/app_styles.dart';


class ChatController {
  final TextEditingController textController = TextEditingController();
  final List<dynamic> messages = [];

  String? userId;
  String? nombreUsuario;
  bool chatActivo = false;

  late VoidCallback onUpdate;
  late BuildContext buildContext;

  String? get currentUserId => null;

  void init(BuildContext context, VoidCallback callback) async {
    onUpdate = callback;
    buildContext = context;
    await _loadUserInfo();
    _escucharEstadoChat(); // 👂 Escuchar cambios en el chat
    //await verificarInactividad(); // ⏳ Verificar si el chat está inactivo
    messages.add(buildChatOptions(this));
    messages.add(_buildBotonNotificarAsesora(buildContext, userId!));
    onUpdate();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString('userId');
    nombreUsuario = prefs.getString('nombre') ?? 'Emprendedora';

    if (userId != null) {
      final doc = await FirebaseFirestore.instance.collection('usuarios').doc(userId).get();
      if (doc.exists) {
        final data = doc.data();
        chatActivo = (data?['chatActivo'] ?? false) == true;
      }
    }
  }

  void _escucharEstadoChat() {
    if (userId == null) return;

    FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data();
        final nuevoEstado = (data?['chatActivo'] ?? false) == true;

        if (chatActivo && !nuevoEstado) {
          // 👋 Se cerró la asesoría
          messages.add({
            'text': "La asesora ha cerrado la asesoría.",
            'isUser': false,
            'timestamp': FieldValue.serverTimestamp(),
          });
        }

        chatActivo = nuevoEstado;

        if (chatActivo) {
          messages.clear(); // ❌ Elimina todos los botones visibles
        }

        onUpdate(); // 🔁 Redibuja la interfaz
      }
    });
  }

  Stream<QuerySnapshot> listenToMessages() {
    if (userId == null) return const Stream.empty();
    return FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userId)
        .collection('Chat')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  Future<void> sendMessage(String text) async {
    if (text.isEmpty || userId == null) return;

    final msg = {
      'text': text,
      'isUser': true,
      'timestamp': FieldValue.serverTimestamp(),
    };

    await _saveMessageToFirestore(msg);
    await _handleResponse(text.toLowerCase());
    onUpdate();
  }

  Future<void> _saveMessageToFirestore(Map<String, dynamic> message) async {
    if (userId == null || userId!.isEmpty) return;

    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .collection('Chat')
          .add(message);
    } catch (e) {
      print("❌ Error guardando mensaje: $e");
    }
  }

  Future<void> _handleResponse(String lower) async {
    messages.clear(); // Limpia todos los botones

    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString('userId') ?? "";

    // 🔔 Si el mensaje contiene palabras clave y aún no hay asesoría activa
    if (NotificacionHelper.contienePalabraClave(lower)) {
      if (!chatActivo) {
        messages.add(buildChatOptions(this));
        messages.add(_buildBotonNotificarAsesora(buildContext, uid));
      }
      onUpdate();
      return;
    }

    // ❌ Si hay asesoría activa, no mostrar ningún botón
    if (chatActivo) return;

    void addResponse(String text) => _saveMessageToFirestore({
      'text': text,
      'isUser': false,
      'timestamp': FieldValue.serverTimestamp(),
    });

    void addButton(Widget widget) => messages.add(widget);

    // ⚡ Temas inteligentes
    for (var entry in NotificacionHelper.mensajesTematicos.entries) {
      if (lower.contains(entry.key)) {
        addResponse(entry.value['respuesta']);
        addButton(_buildRouteButton(entry.value['boton'], entry.value['ruta'], buildContext));
        onUpdate();
        return;
      }
    }

    // 💡 Tips financieros
    if (lower.contains("tips") || NotificacionHelper.tipsFinancieros.keys.any((k) => lower.contains(k))) {
      _showTipsForGoal();
    }

    onUpdate();
  }

  Widget _buildRouteButton(String text, String route, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ElevatedButton(
        style: AppStyles.primaryButtonStyle.copyWith(
          padding: MaterialStateProperty.all(const EdgeInsets.symmetric(vertical: 12)),
          shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
        ),
        onPressed: () => Navigator.pushNamed(context, route),
        child: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildTipButton(String label, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ElevatedButton(
        onPressed: () {
          _saveMessageToFirestore({
            'text': content,
            'isUser': false,
            'timestamp': FieldValue.serverTimestamp(),
          });
          onUpdate();
        },
        style: AppStyles.primaryButtonStyle.copyWith(
          padding: MaterialStateProperty.all(const EdgeInsets.symmetric(vertical: 14)),
          shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildBotonNotificarAsesora(BuildContext context, String userId) {
    return ElevatedButton(
      style: AppStyles.primaryButtonStyle.copyWith(
        backgroundColor: MaterialStateProperty.all(AppStyles.primaryColor),
        padding: MaterialStateProperty.all(const EdgeInsets.all(16)),
        shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      ),
      onPressed: () async {
        await NotificacionHelper.crearNotificacionAsesoria(userId);
        await activarChatYParpadeo(userId);
        messages.clear(); // 🔥 Elimina todos los botones rápidos visibles
        onUpdate();
        if (buildContext.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Se ha notificado a una asesora")),
          );
        }
        chatActivo = true;
      },
      child: const Text("Contactar con una asesora", style: TextStyle(color: Colors.white)),
    );
  }

  Future<void> activarChatYParpadeo(String userId) async {
    if (userId.isEmpty) {
      print("⚠️ userId vacío, no se puede activar chat");
      return;
    }

    try {
      final docRef = FirebaseFirestore.instance.collection('usuarios').doc(userId);

      await docRef.set({'chatActivo': true, 'parpadeo': true}, SetOptions(merge: true)).timeout(
      Duration(seconds: 10),
      onTimeout: () {
        throw TimeoutException('Tiempo de espera agotado al conectar con Firestore');
      }
    );

      print("✅ Chat activado correctamente");
    } catch (e) {
      print("❌ Error al activar chat y parpadeo: $e");
    }
  }

  Future<void> verificarInactividad() async {
    if (userId == null || chatActivo) return;

    final chatRef = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userId)
        .collection('Chat');

    final snapshot = await chatRef
        .where('isUser', isEqualTo: true)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final ultimo = snapshot.docs.first;
      final data = ultimo.data();
      final Timestamp? timestamp = data['timestamp'];
      if (timestamp != null) {
        final DateTime fechaUltimoMensaje = timestamp.toDate();
        final Duration diferencia = DateTime.now().difference(fechaUltimoMensaje);

        if (diferencia.inHours >= 24) {
          // 👇 Muestra las opciones nuevamente
          messages.add(buildChatOptions(this));
          messages.add(_buildBotonNotificarAsesora(buildContext, userId!));
          onUpdate();
        }
      }
    }else{
      // Si no hay mensajes, muestra las opciones nuevamente
      messages.add(buildChatOptions(this));
      messages.add(_buildBotonNotificarAsesora(buildContext, userId!));
      onUpdate();
    }
  }

  void _showTipsForGoal() {
    messages.clear();
    NotificacionHelper.tipsFinancieros.forEach((clave, contenido) {
      final titulo = clave[0].toUpperCase() + clave.substring(1);
      messages.add(_buildTipButton(titulo, contenido));
    });
  }
}
