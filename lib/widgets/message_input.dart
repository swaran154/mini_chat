import 'package:material_ui/material_ui.dart';

/// Bottom input bar with a text field and a circular Send button.
/// The Send button stays disabled while the input box is empty or whitespace-only.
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
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_updateCanSend);
  }

  /// Enables the Send button only when trimmed input is non-empty.
  void _updateCanSend() {
    final bool hasText = _textController.text.trim().isNotEmpty;
    if (hasText != _canSend) {
      setState(() {
        _canSend = hasText;
      });
    }
  }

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
    // Always remove listeners and dispose controllers to avoid memory leaks.
    _textController.removeListener(_updateCanSend);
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
    final Color activeSendColor =
        isDark ? const Color(0xFF14B8A6) : const Color(0xFF0F766E);
    final Color disabledSendColor =
        isDark ? const Color(0xFF2B3B41) : const Color(0xFFCFD8D6);
    final Color disabledIconColor =
        isDark ? const Color(0xFF6B7E85) : const Color(0xFF7B8B88);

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
                      borderSide: BorderSide(color: activeSendColor, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Circular Send button (disabled when input is empty or spaces-only).
              Semantics(
                button: true,
                enabled: _canSend,
                label: 'Send message',
                child: Tooltip(
                  message: _canSend ? 'Send' : 'Type a message to send',
                  child: Material(
                    color: _canSend ? activeSendColor : disabledSendColor,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _canSend ? _handleSend : null,
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 46,
                        height: 46,
                        child: Icon(
                          Icons.send_rounded,
                          color: _canSend ? Colors.white : disabledIconColor,
                          size: 21,
                        ),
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
