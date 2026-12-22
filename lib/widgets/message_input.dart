import 'package:material_ui/material_ui.dart';

/// Bottom input bar with a text field and a circular Send button.
class MessageInput extends StatefulWidget {
  const MessageInput({
    super.key,
    required this.onSendMessage,
  });

  /// Called with the trimmed message text when the user sends a valid message.
  final ValueChanged<String> onSendMessage;

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  /// Validates the input using trim() and forwards non-empty messages.
  void _handleSend() {
    final String trimmedText = _textController.text.trim();
    if (trimmedText.isEmpty) {
      return;
    }

    widget.onSendMessage(trimmedText);
    _textController.clear();
    // Keep the cursor ready for the next message on both Chrome and Android.
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    // Always dispose controllers and focus nodes to avoid memory leaks.
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color barColor = isDark ? const Color(0xFF172226) : Colors.white;
    final Color borderColor =
        isDark ? const Color(0xFF26353B) : const Color(0xFFE0E7E5);
    final Color inputBgColor =
        isDark ? const Color(0xFF0F171A) : const Color(0xFFF2F5F4);
    final Color sendButtonColor = isDark
        ? const Color(0xFF14B8A6)
        : const Color(0xFF0F766E);

    return Container(
      decoration: BoxDecoration(
        color: barColor,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // Expandable text input box.
              Expanded(
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _handleSend(),
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    filled: true,
                    fillColor: inputBgColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: sendButtonColor, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Circular Send button.
              Tooltip(
                message: 'Send',
                child: Material(
                  color: sendButtonColor,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: _handleSend,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 46,
                      height: 46,
                      child: Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
