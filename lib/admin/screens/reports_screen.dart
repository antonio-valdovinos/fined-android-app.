import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../styles/app_styles.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  String? userIdSeleccionado;
  String nombreUsuario = "";
  bool isChatActive = false;
  String searchQuery = "";
  late AnimationController _blinkController;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  Future<void> enviarMensaje() async {
    if (_controller.text.trim().isEmpty || userIdSeleccionado == null || !isChatActive) return;
    final texto = _controller.text.trim();
    _controller.clear();

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userIdSeleccionado)
        .collection('Chat')
        .add({
      'text': texto,
      'timestamp': FieldValue.serverTimestamp(),
      'isUser': false,
    });

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userIdSeleccionado)
        .update({'parpadeo': true});

    Future.delayed(const Duration(milliseconds: 300), _scrollToBottom);
  }

  Future<void> activarChat() async {
    if (userIdSeleccionado == null) return;

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userIdSeleccionado)
        .collection('Chat')
        .add({
      'text': 'La asesoría ha comenzado',
      'timestamp': FieldValue.serverTimestamp(),
      'isUser': false,
    });

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userIdSeleccionado)
        .update({'chatActivo': true});

    await Future.delayed(const Duration(milliseconds: 1000));
    setState(() => isChatActive = true);
  }

  Future<void> finalizarChat() async {
    if (userIdSeleccionado == null) return;

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userIdSeleccionado)
        .collection('Chat')
        .add({
      'text': 'La asesoría terminó',
      'timestamp': FieldValue.serverTimestamp(),
      'isUser': false,
    });

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userIdSeleccionado)
        .update({'chatActivo': false, 'parpadeo': false});

    setState(() => isChatActive = false);
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppStyles.dashboardGradient,
        ),
        child: Row(
          children: [
            // 🟩 Panel izquierdo
            Container(
              width: 280,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topRight: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppStyles.primaryColor,
                      borderRadius: const BorderRadius.only(topRight: Radius.circular(20)),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Asesoría',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => searchQuery = value.toLowerCase());
                      },
                      decoration: AppStyles.inputDecoration.copyWith(
                        hintText: "Buscar por nombre, usuario o empresa...",
                        prefixIcon: const Icon(Icons.search),
                      ),
                    ),
                  ),
                  Expanded(child: _buildUserList()),
                ],
              ),
            ),

            // 🟦 Panel derecho (chat)
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Chat con: $nombreUsuario", style: AppStyles.subtitleStyle),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: isChatActive ? null : activarChat,
                              style: AppStyles.primaryButtonStyle,
                              
                              child: const Text("Activar"),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: isChatActive ? finalizarChat : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text("Finalizar"),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  Expanded(
                    child: userIdSeleccionado == null
                        ? const Center(child: Text("Selecciona un usuario", style: TextStyle(color: Colors.white)))
                        : _buildChatView(),
                  ),
                  if (userIdSeleccionado != null) _buildInputBox(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('usuarios').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;
        docs.sort((a, b) {
          final aData = a.data() as Map<String, dynamic>;
          final bData = b.data() as Map<String, dynamic>;
          final aParpadeo = aData['parpadeo'] == true ? 1 : 0;
          final bParpadeo = bData['parpadeo'] == true ? 1 : 0;
          return bParpadeo.compareTo(aParpadeo);
        });

        final filtrados = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final nombre = (data['nombre'] ?? '').toString().toLowerCase();
          final usuario = (data['nombreUsuario'] ?? '').toString().toLowerCase();
          final empresa = (data['empresa'] ?? '').toString().toLowerCase();
          return nombre.contains(searchQuery) || usuario.contains(searchQuery) || empresa.contains(searchQuery);
        }).toList();

        return ListView.builder(
          itemCount: filtrados.length,
          itemBuilder: (context, index) {
            final data = filtrados[index].data() as Map<String, dynamic>;
            final uid = filtrados[index].id;
            final nombre = data['nombre'] ?? 'Sin nombre';
            final isSelected = userIdSeleccionado == uid;
            final isParpadeo = data['parpadeo'] == true;

            return GestureDetector(
              onTap: () async {
                userIdSeleccionado = uid;
                final usuarioDoc = await FirebaseFirestore.instance
                    .collection('usuarios')
                    .doc(userIdSeleccionado)
                    .get();
                setState(() {
                  nombreUsuario = usuarioDoc.data()?['nombre'] ?? "Usuario";
                  isChatActive = usuarioDoc.data()?['chatActivo'] == true;
                });
              },
              child: AnimatedBuilder(
                animation: _blinkController,
                builder: (context, child) {
                  final color = isParpadeo && !isSelected
                      ? Color.lerp(Colors.orange, Colors.white, _blinkController.value)
                      : (isSelected ? AppStyles.primaryColor.withOpacity(0.2) : AppStyles.inputBackground);

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(nombre, style: const TextStyle(fontSize: 16))),
                        if (isParpadeo && !isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text('Nuevo', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildChatView() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userIdSeleccionado)
          .collection('Chat')
          .orderBy('timestamp', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        return ListView.builder(
          controller: _scrollController,
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final mensaje = docs[index].data() as Map<String, dynamic>;
            final isUser = mensaje['isUser'] == true;
            final texto = mensaje['text'] ?? mensaje['mensaje'] ?? '';
            final timestamp = mensaje['timestamp'] as Timestamp?;
            final fecha = timestamp?.toDate() ?? DateTime.now();
            final fechaLabel = _formatearFechaChat(fecha);

            bool mostrarFecha = true;
            if (index > 0) {
              final anterior = docs[index - 1].data() as Map<String, dynamic>;
              final anteriorFecha = (anterior['timestamp'] as Timestamp?)?.toDate();
              mostrarFecha = _formatearFechaChat(anteriorFecha ?? fecha) != fechaLabel;
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mostrarFecha) _buildDateHeader(fechaLabel),
                Align(
                  alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.grey[300] : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      texto,
                      style: TextStyle(color: isUser ? Colors.black : Colors.black87),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildInputBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => enviarMensaje(),
              enabled: true,
              decoration: AppStyles.inputDecoration.copyWith(
                hintText: "Escribe un mensaje...",
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: Icon(Icons.send, color: AppStyles.primaryColor),
            onPressed: isChatActive ? enviarMensaje : null,
          ),
        ],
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

  Widget _buildDateHeader(String text) {
    return Container(
      alignment: Alignment.center,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.grey[500],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
