import 'package:flutter/material.dart';
import 'chat_resources/chat_controller.dart';
import 'chat_resources/chat_widgets.dart';
import '../styles/app_styles.dart';


class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatController _controller = ChatController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.init(context, () {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      resizeToAvoidBottomInset: true, // ✅ Mantenemos true para que se calcule el padding
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/image3.jpg', height: 50),
            const SizedBox(width: 10),
            const Text('Chat', style: TextStyle(color: Colors.black, fontSize: 20)),
          ],
        ),
        backgroundColor: Colors.white.withOpacity(0.5),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SizedBox(
                  height: constraints.maxHeight,
                  child: NotificationListener<SizeChangedLayoutNotification>(
                    onNotification: (_) => true,
                    child: SizeChangedLayoutNotifier(
                      child: buildMessageList(_controller, _scrollController),
                      ),
                    ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: AnimatedPadding(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SafeArea(
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: _buildMessageInput(),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return SafeArea(
      top: false,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller.textController,
                decoration: AppStyles.inputDecoration.copyWith(
                  hintText: 'Escribe un mensaje...',
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),

                onSubmitted: (value) {
                  final msg = value.trim();
                  if (msg.isNotEmpty) {
                    _controller.sendMessage(msg);
                    _controller.textController.clear();
                    setState(() {});
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              icon: Icon(Icons.send, color: AppStyles.primaryColor),
              onPressed: () {
                final text = _controller.textController.text.trim();
                if (text.isNotEmpty) {
                  _controller.sendMessage(text);
                  _controller.textController.clear();
                  setState(() {});
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
