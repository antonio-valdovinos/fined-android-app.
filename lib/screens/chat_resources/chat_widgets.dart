import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'chat_controller.dart';
import '../../styles/app_styles.dart';


/// 🔹 Cabecera de la conversación
Widget buildHeader() {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    color: Colors.grey[300],
    alignment: Alignment.center,
    child: const Text(
      'HOY',
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
    ),
  );
}

/// 🔹 Opciones automáticas del chatbot
Widget buildChatOptions(ChatController controller) {
  if (controller.chatActivo) return const SizedBox(); // ⛔ Oculta si hay asesoría activa

  final List<String> options = [
    "¿Cómo establecer metas financieras?",
    "¿Cómo registrar mis ventas?",
    "¿Cómo controlar mi inventario?",
    "¿Cómo analizar mi progreso?",
    "Tips financieros",
  ];

  return Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Text(
          'Hola, ${controller.nombreUsuario ?? "Emprendedora"}. Escribe tu mensaje o selecciona una opción para ayudarte.',
          style: const TextStyle(fontSize: 18, color: Colors.black87),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        for (var option in options) _buildOptionButton(option, controller),
      ],
    ),
  );
}



/// 🔹 Botón de opción automática
Widget _buildOptionButton(String text, ChatController controller) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: ElevatedButton(
      onPressed: () => controller.sendMessage(text),
      style: AppStyles.primaryButtonStyle.copyWith(
        backgroundColor: MaterialStateProperty.all(Colors.white),
        padding: MaterialStateProperty.all(const EdgeInsets.all(16)),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        elevation: MaterialStateProperty.all(1),
      ),
      child: Row(
        children: [
          const Icon(Icons.help_outline, color: Colors.black54),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
        ],
      ),
    ),
  );
}

/// 🔹 Lista de mensajes y botones en orden correcto (primero Firestore, luego botones)
Widget buildMessageList(ChatController controller, ScrollController scrollController) {
  return StreamBuilder<QuerySnapshot>(
    stream: controller.listenToMessages(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

      final docs = snapshot.data!.docs;
      final customWidgets = controller.messages;

      final List<Widget> mensajesAgrupados = [];
      String? fechaActual;

      for (int i = 0; i < docs.length; i++) {
        final data = docs[i].data() as Map<String, dynamic>;
        final timestamp = data['timestamp'] as Timestamp?;
        final fecha = timestamp?.toDate() ?? DateTime.now();
        final label = _formatearFechaChat(fecha);

        if (label != fechaActual) {
          fechaActual = label;
          mensajesAgrupados.add(_buildDateHeader(label));
        }

        mensajesAgrupados.add(_buildFirestoreMessage(docs[i], context));
      }

      for (final msg in customWidgets) {
        if (msg is Widget) {
          mensajesAgrupados.add(Padding(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            child: msg,
          ));
        }
      }

      return ListView(
        controller: scrollController,
        reverse: true,
        padding: const EdgeInsets.only(bottom: 16, top: 10),
        physics: const BouncingScrollPhysics(),
        children: mensajesAgrupados.reversed.toList(),
      );
    },
  );
}



Widget _buildFirestoreMessage(QueryDocumentSnapshot doc, BuildContext context) {
  final data = doc.data() as Map<String, dynamic>;
  final isUser = data['isUser'] ?? false;
  final text = data['text'] ?? '';
  String time = '';

  DateTime dt;
  if (data['timestamp'] is Timestamp) {
    dt = (data['timestamp'] as Timestamp).toDate();
  } else {
    dt = DateTime.now();
  }
  time = TimeOfDay.fromDateTime(dt).format(context);

  return _buildMessageBubble(text, isUser, time);
}



/// 🔹 Entrada de texto y botón de enviar
Widget buildMessageInput(ChatController controller) {
  return Padding(
    padding: const EdgeInsets.all(1),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller.textController,
            decoration: AppStyles.inputDecoration.copyWith(
              hintText: "Escribe un mensaje...",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (text) {
              final msg = text.trim();
              if (msg.isNotEmpty) {
                controller.sendMessage(msg);
                controller.textController.clear();
              }
            },
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          icon: Icon(Icons.send, color: AppStyles.primaryColor),
          onPressed: () {
            final text = controller.textController.text.trim();
            if (text.isNotEmpty) {
              controller.sendMessage(text);
              controller.textController.clear();
            }
          },
        ),
      ],
    ),
  );
}

/// 🔹 Burbuja de mensaje
Widget _buildMessageBubble(String text, bool isUser, String time) {
  return Align(
    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
    child: Column(
      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isUser ? AppStyles.primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isUser ? Colors.white : AppStyles.textColor,
              fontSize: 16,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            time,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

Widget _buildDateHeader(String text) {
  return Container(
    alignment: Alignment.center,
    margin: const EdgeInsets.symmetric(vertical: 10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[400],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

String _formatearFechaChat(DateTime fecha) {
  final hoy = DateTime.now();
  final hoySinHora = DateTime(hoy.year, hoy.month, hoy.day);
  final mensajeSinHora = DateTime(fecha.year, fecha.month, fecha.day);

  if (mensajeSinHora == hoySinHora) return 'HOY';
  if (mensajeSinHora == hoySinHora.subtract(const Duration(days: 1))) return 'AYER';

  return '${mensajeSinHora.day.toString().padLeft(2, '0')}/${mensajeSinHora.month.toString().padLeft(2, '0')}/${mensajeSinHora.year}';
}
