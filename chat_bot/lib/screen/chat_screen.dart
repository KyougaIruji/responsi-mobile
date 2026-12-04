import 'package:flutter/material.dart';
import '../model/message_model.dart';
import '../services/chat_serv.dart';
import '../widget/chat_bubble.dart';
import '../widget/chat_input.dart';
import '../widget/quick_reply.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatService _chatService = ChatService();

  final List<MessageModel> _messages = [
    MessageModel(
      id: '1',
      text:
          'Halo! Aku adalah chatbot sederhana. Silakan sapa aku atau tanya seputar vibe coding.',
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];

  // Daftar saran pertanyaan yang sesuai dengan data.json
  final List<String> _quickReplies = [
    'Halo',
    'Apa kabar',
    'Apa itu vibe coding',
    'Tools untuk vibe coding apa aja',
    'Cursor atau copilot lebih bagus',
  ];

  bool _isBotTyping = false;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSendMessage([String? presetText]) async {
    final text = presetText ?? _textController.text.trim();
    if (text.isEmpty || _isBotTyping) return;

    if (presetText == null) {
      _textController.clear();
    }

    setState(() {
      _messages.add(
        MessageModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _isBotTyping = true;
    });
    _scrollToBottom();

    final reply = await _chatService.getBotResponse(text);

    if (!mounted) return;
    setState(() {
      _isBotTyping = false;
      _messages.add(
        MessageModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: reply,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();
  }

  void _clearChat() {
    setState(() {
      _messages.removeRange(1, _messages.length);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              child: Icon(Icons.smart_toy_rounded, color: colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bot Chat',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isBotTyping ? 'Sedang mengetik...' : 'Online',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Bersihkan Chat',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _clearChat,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return ChatBubble(message: _messages[index]);
              },
            ),
          ),
          if (_isBotTyping)
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Bot sedang membalas...',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          QuickReplyChips(
            suggestions: _quickReplies,
            onSelected: (selectedText) => _handleSendMessage(selectedText),
          ),
          ChatInputField(
            controller: _textController,
            onSend: () => _handleSendMessage(),
            isLoading: _isBotTyping,
          ),
        ],
      ),
    );
  }
}
