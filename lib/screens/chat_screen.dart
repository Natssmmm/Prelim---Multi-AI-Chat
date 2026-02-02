import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import '../services/gemini_service.dart';

class ChatScreen extends StatefulWidget {
  final String persona; // "healthcare", "it", "marketing", "social", "education"
  const ChatScreen({super.key, required this.persona});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();
  bool _isLoading = false;
  final _db = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  void loadHistory() async {
    final snapshot = await _db
        .collection('chat_history')
        .doc(widget.persona)
        .collection('messages')
        .orderBy('timestamp')
        .get();

    setState(() {
      messages.addAll(snapshot.docs
          .map((doc) => ChatMessage.fromMap(doc.data()))
          .toList());
    });

    scrollToBottom();
  }

  void addMessage(String text, String role) {
    final msg = ChatMessage(
      text: text,
      role: role,
      timestamp: DateTime.now(),
    );

    setState(() => messages.add(msg));

    _db
        .collection('chat_history')
        .doc(widget.persona)
        .collection('messages')
        .add(msg.toMap());

    scrollToBottom();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> handleSend(String text) async {
    addMessage(text, "user");
    setState(() => _isLoading = true);

    try {
      final aiResponse = await GeminiService.sendMultiTurnMessage(
          messages, persona: widget.persona);
      addMessage(aiResponse, "model");
    } catch (e) {
      addMessage('❌ Error: $e', "model");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(getPersonaEmoji(widget.persona), style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 8),
            Text('${widget.persona.toUpperCase()} AI Chat'),
          ],
        ),
        backgroundColor: getPersonaColor(widget.persona),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chat, size: 100, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Start chatting!'),
                ],
              ),
            )
                : ListView.builder(
              controller: scrollController,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return MessageBubble(message: messages[index]);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 12),
                  Text('🤖 Thinking...'),
                ],
              ),
            ),
          InputBar(onSendMessage: handleSend),
        ],
      ),
    );
  }

  Color getPersonaColor(String persona) {
    switch (persona) {
      case 'healthcare':
        return Colors.red;
      case 'it':
        return Colors.grey;
      case 'marketing':
        return Colors.yellow;
      case 'social':
        return Colors.purple;
      case 'education':
        return Colors.blue;
      default:
        return Colors.teal;
    }
  }

  String getPersonaEmoji(String persona) {
    switch (persona) {
      case 'healthcare':
        return '🩺';
      case 'it':
        return '💻';
      case 'marketing':
        return '📈';
      case 'social':
        return '🤝';
      case 'education':
        return '📚';
      default:
        return '🤖';
    }
  }
}
