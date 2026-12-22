import 'package:material_ui/material_ui.dart';

import '../models/chat_message.dart';

/// Displays a single chat message as a rounded bubble with a Translate button
/// inside the bubble and a timestamp directly underneath.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.onToggleTranslate,
  });

  /// The message data to render.
  final ChatMessage message;

  /// Callback triggered when the user taps the Translate button.
  final VoidCallback onToggleTranslate;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isMe = message.isMe;

    // Choose readable bubble, text, border, and button colors for both themes.
    final Color bubbleColor = isMe
        ? (isDark ? const Color(0xFF134E4A) : const Color(0xFFD9F2EC))
        : (isDark ? const Color(0xFF1F2C31) : Colors.white);

    final Color borderColor = isMe
        ? (isDark ? const Color(0xFF1E6B65) : const Color(0xFFBCE3DA))
        : (isDark ? const Color(0xFF2E3F46) : const Color(0xFFDDE5E3));

    final Color textColor = isMe
        ? (isDark ? const Color(0xFFE6F7F5) : const Color(0xFF0F2A26))
        : (isDark ? const Color(0xFFE6EEF0) : const Color(0xFF1F2933));

    final Color accentColor = isDark
        ? const Color(0xFF5EEAD4)
        : const Color(0xFF0F766E);

    final Color translateBgColor = isMe
        ? (isDark
            ? Colors.black.withValues(alpha: 0.22)
            : const Color(0xFF0F766E).withValues(alpha: 0.10))
        : (isDark
            ? Colors.white.withValues(alpha: 0.08)
            : const Color(0xFF0F766E).withValues(alpha: 0.08));

    final Color timestampColor = isDark
        ? const Color(0xFF9BB0B5)
        : const Color(0xFF5F6E6B);

    // Give each bubble a subtle chat "tail" corner facing its sender side.
    final BorderRadius bubbleRadius = BorderRadius.only(
      topLeft: Radius.circular(isMe ? 18 : 4),
      topRight: Radius.circular(isMe ? 4 : 18),
      bottomLeft: const Radius.circular(18),
      bottomRight: const Radius.circular(18),
    );

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.5),
        child: ConstrainedBox(
          // Prevent bubbles from stretching too wide on Chrome/desktop screens.
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // Rounded message bubble containing message text and Translate button.
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: bubbleRadius,
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.18 : 0.05,
                      ),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message.displayText,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    // Compact Translate toggle button inside the bubble.
                    Material(
                      color: translateBgColor,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: message.isTranslating ? null : onToggleTranslate,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (message.isTranslating)
                                SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.8,
                                    color: accentColor,
                                  ),
                                )
                              else
                                Icon(
                                  Icons.translate,
                                  size: 13,
                                  color: accentColor,
                                ),
                              const SizedBox(width: 4),
                              Text(
                                message.isTranslating
                                    ? 'Translating...'
                                    : (message.isTranslated
                                        ? 'Show English'
                                        : 'Translate'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Timestamp displayed directly below the message bubble.
              Padding(
                padding: const EdgeInsets.only(top: 2, left: 6, right: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (message.isUnread) ...[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    if (message.isTranslated) ...[
                      Text(
                        'Telugu • ',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: accentColor,
                        ),
                      ),
                    ],
                    Text(
                      message.timestamp,
                      style: TextStyle(
                        fontSize: 11,
                        color: timestampColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
