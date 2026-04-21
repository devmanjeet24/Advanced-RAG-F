import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme.dart';
import '../../models/chat_message.dart';
import '../../widgets/common_widgets.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const ChatBubble({super.key, required this.message});

  bool get isUser => message.role == 'user';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            const NexusLogo(size: 28),
            const SizedBox(width: 8),
          ],
          Flexible(child: _bubble(context)),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _bubble(BuildContext context) => GestureDetector(
    onLongPress: () {
      Clipboard.setData(ClipboardData(text: message.content));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Copied to clipboard'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.bgElevated,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isUser ? AppTheme.userBubble : AppTheme.aiBubble,
        borderRadius: BorderRadius.only(
          topLeft:     const Radius.circular(18),
          topRight:    const Radius.circular(18),
          bottomLeft:  Radius.circular(isUser ? 18 : 4),
          bottomRight: Radius.circular(isUser ? 4 : 18),
        ),
        boxShadow: isUser
            ? [BoxShadow(
                color: AppTheme.accentGlow, blurRadius: 12,
                offset: const Offset(0, 3))]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            message.content,
            style: TextStyle(
              color: isUser ? Colors.white : AppTheme.textPrimary,
              fontSize: 15,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatTime(message.time),
            style: TextStyle(
              color: isUser
                  ? Colors.white.withOpacity(0.55)
                  : AppTheme.textMuted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    ),
  );

  String _formatTime(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}