import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme.dart';
import '../../models/chat_message.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _ctrl  = TextEditingController();
  final ScrollController _scroll     = ScrollController();

  bool _loading  = false;
  bool _isTyping = false;

  // ── Send message ──────────────────────────────────────────────────────────
  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _loading) return;

    _ctrl.clear();
    // History = all messages BEFORE this one
    final history = List<ChatMessage>.from(_messages);

    setState(() {
      _messages.add(ChatMessage(role: 'user', content: text));
      _loading  = true;
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final result = await ApiService.chat(text, history);
      final answer = result['answer'] as String;
      setState(() {
        _messages.add(ChatMessage(role: 'assistant', content: answer));
        _isTyping = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          role: 'assistant',
          content: '⚠️ ${e.toString().replaceAll("Exception: ", "")}',
        ));
        _isTyping = false;
      });
    } finally {
      setState(() => _loading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() => setState(() {
    _messages.clear();
    _isTyping = false;
    _loading  = false;
  });

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildInputBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() => AppBar(
    title: Row(
      children: [
        const NexusLogo(size: 34),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nexus Chat',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary, letterSpacing: -0.3)),
            Text('llama-3.3-70b · Groq',
                style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
          ],
        ),
      ],
    ),
    actions: [
      if (_messages.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.delete_sweep_outlined),
          onPressed: _clearChat,
          tooltip: 'Clear chat',
        ),
    ],
  );

  Widget _buildMessageList() {
    if (_messages.isEmpty) return _buildEmptyState();
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _messages.length + (_isTyping ? 1 : 0),
      itemBuilder: (_, i) {
        if (_isTyping && i == _messages.length) return _buildTypingRow();
        return ChatBubble(message: _messages[i]);
      },
    );
  }

  Widget _buildTypingRow() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        const NexusLogo(size: 28),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.aiBubble,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const TypingDots(),
        ),
      ],
    ),
  );

  Widget _buildEmptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const NexusLogo(size: 80),
          const SizedBox(height: 24),
          const Text('How can I help you?',
              style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
          const SizedBox(height: 8),
          const Text('Powered by Llama 3.3 70B via Groq',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(height: 32),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _chip('Quantum computing explain karo'),
              _chip('Python function likhne mein help karo'),
              _chip('Concept summarize karo'),
              _chip('Code debug karne mein help karo'),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _chip(String text) => GestureDetector(
    onTap: () {
      _ctrl.text = text;
      _send();
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(text,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
    ),
  );

  Widget _buildInputBar() => Container(
    decoration: const BoxDecoration(
      color: AppTheme.bgCard,
      border: Border(top: BorderSide(color: AppTheme.border)),
    ),
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
    child: SafeArea(
      top: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
              maxLines: 5,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Message Nexus...',
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 10),
          _sendButton(),
        ],
      ),
    ),
  );

  Widget _sendButton() => GestureDetector(
    onTap: _send,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        gradient: _loading
            ? null
            : const LinearGradient(
                colors: [AppTheme.accent, Color(0xFF9C27B0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        color: _loading ? AppTheme.bgElevated : null,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _loading
            ? null
            : [BoxShadow(color: AppTheme.accentGlow, blurRadius: 12,
                offset: const Offset(0, 4))],
      ),
      child: _loading
          ? const Center(
              child: SizedBox(
                width: 18, height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppTheme.accent),
              ),
            )
          : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
    ),
  );

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }
}