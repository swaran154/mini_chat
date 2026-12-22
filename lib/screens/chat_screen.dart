import 'package:material_ui/material_ui.dart';

import '../models/chat_message.dart';
import '../services/message_storage.dart';
import '../services/translation_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/message_input.dart';

/// Main chat screen holding the message list, unread count badge, persistence,
/// theme toggle, translation toggle, and automatic scrolling behavior.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.translator,
    this.storage,
  });

  /// Whether dark theme is currently active.
  final bool isDarkMode;

  /// Callback passed from [MiniChatApp] to switch between light and dark themes.
  final VoidCallback onToggleTheme;

  /// Optional override used in tests to avoid live HTTP calls.
  final Future<String> Function(String text)? translator;

  /// Optional storage override for testing persistence cleanly.
  final MessageStorage? storage;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final TranslationService _translationService = TranslationService();
  late final MessageStorage _storage = widget.storage ?? const MessageStorage();
  bool _hasUserChangedMessages = false;

  /// Stores all messages shown on screen, starting with the 5 sample messages.
  final List<ChatMessage> _messages = [
    const ChatMessage(
      englishText: 'Good morning!',
      teluguText: 'శుభోదయం!',
      sender: MessageSender.other,
      timestamp: '9:00 AM',
      isUnread: true,
    ),
    const ChatMessage(
      englishText: 'How are you?',
      teluguText: 'మీరు ఎలా ఉన్నారు?',
      sender: MessageSender.me,
      timestamp: '9:01 AM',
    ),
    const ChatMessage(
      englishText: 'I am fine, thank you.',
      teluguText: 'నేను బాగున్నాను, ధన్యవాదాలు.',
      sender: MessageSender.other,
      timestamp: '9:02 AM',
      isUnread: true,
    ),
    const ChatMessage(
      englishText: 'Are you coming to the meeting?',
      teluguText: 'మీరు సమావేశానికి వస్తున్నారా?',
      sender: MessageSender.other,
      timestamp: '9:03 AM',
      isUnread: true,
    ),
    const ChatMessage(
      englishText: 'Yes, I will be there at 10.',
      teluguText: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
      sender: MessageSender.me,
      timestamp: '9:04 AM',
    ),
  ];

  /// Number of incoming messages currently marked unread.
  int get _unreadCount =>
      _messages.where((ChatMessage message) => message.isUnread).length;

  @override
  void initState() {
    super.initState();
    _loadSavedMessages();
  }

  /// Restores saved messages from local storage after the app restarts.
  Future<void> _loadSavedMessages() async {
    final List<ChatMessage>? saved = await _storage.loadMessages();
    if (!mounted || saved == null || _hasUserChangedMessages) {
      return;
    }

    setState(() {
      _messages
        ..clear()
        ..addAll(saved);
    });
    _scrollToBottom();
  }

  /// Saves the current message list locally so it persists across restarts.
  void _saveMessages() {
    _storage.saveMessages(List<ChatMessage>.unmodifiable(_messages));
  }

  /// Marks all unread incoming messages as read.
  void _markAllAsRead() {
    if (_unreadCount == 0) {
      return;
    }

    _hasUserChangedMessages = true;
    setState(() {
      for (int i = 0; i < _messages.length; i++) {
        if (_messages[i].isUnread) {
          _messages[i] = _messages[i].copyWith(isUnread: false);
        }
      }
    });
    _saveMessages();
  }

  /// Adds a new message sent by "Me", clears unread count, saves, and scrolls.
  void _addMessage(String text) {
    final String trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      return;
    }

    // Check the local phrase map first so common messages translate instantly offline.
    final String? instantTelugu =
        TranslationService.lookupOfflinePhrase(trimmedText);

    _hasUserChangedMessages = true;
    setState(() {
      // Replying marks any unread incoming messages as read.
      for (int i = 0; i < _messages.length; i++) {
        if (_messages[i].isUnread) {
          _messages[i] = _messages[i].copyWith(isUnread: false);
        }
      }

      _messages.add(
        ChatMessage(
          englishText: trimmedText,
          teluguText: instantTelugu ?? '',
          sender: MessageSender.me,
          timestamp: formatMessageTime(DateTime.now()),
          isTranslationLoaded: instantTelugu != null,
        ),
      );
    });

    _saveMessages();
    _scrollToBottom();
  }

  /// Toggles a message between English and Telugu.
  /// Sample and cached messages switch immediately; new messages fetch a free
  /// live translation once and cache it locally for future toggles.
  Future<void> _toggleTranslation(int index) async {
    final ChatMessage current = _messages[index];
    if (current.isTranslating) {
      return;
    }

    _hasUserChangedMessages = true;

    // Already translated or cached locally: toggle immediately.
    if (current.isTranslated || current.isTranslationLoaded) {
      setState(() {
        _messages[index] = current.copyWith(isTranslated: !current.isTranslated);
      });
      _saveMessages();
      return;
    }

    setState(() {
      _messages[index] = current.copyWith(isTranslating: true);
    });

    final Future<String> Function(String) translateFn =
        widget.translator ?? _translationService.translateEnglishToTelugu;
    final String translated = await translateFn(current.englishText);

    if (!mounted || index >= _messages.length) {
      return;
    }

    setState(() {
      _messages[index] = _messages[index].copyWith(
        teluguText: translated,
        isTranslated: true,
        isTranslating: false,
        isTranslationLoaded: true,
      );
    });
    _saveMessages();
  }

  /// Scrolls the message list to the bottom after the frame finishes rendering.
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Guard with hasClients to avoid errors if the ListView is not attached.
      if (!mounted || !_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    // Always dispose ScrollController when the screen is removed.
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final int unreadCount = _unreadCount;
    final Color outerBgColor =
        isDark ? const Color(0xFF090F11) : const Color(0xFFE5ECEA);
    final Color chatBgColor =
        isDark ? const Color(0xFF0F171A) : const Color(0xFFF2F5F4);
    final Color surfaceColor =
        isDark ? const Color(0xFF172226) : Colors.white;
    final Color dividerColor =
        isDark ? const Color(0xFF26353B) : const Color(0xFFE0E7E5);
    final Color avatarBgColor =
        isDark ? const Color(0xFF134E4A) : const Color(0xFFCCFBF1);
    final Color avatarTextColor =
        isDark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E);
    final Color onlineColor =
        isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A);
    final Color subtleTextColor =
        isDark ? const Color(0xFF9BB0B5) : const Color(0xFF5F6E6B);
    final Color badgeBgColor = unreadCount > 0
        ? (isDark ? const Color(0xFF14B8A6) : const Color(0xFF0F766E))
        : (isDark ? const Color(0xFF26353B) : const Color(0xFFE5ECEA));
    final Color badgeTextColor =
        unreadCount > 0 ? Colors.white : subtleTextColor;

    return Scaffold(
      backgroundColor: outerBgColor,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: dividerColor),
        ),
        title: const Text(
          'Chat Screen',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          // Unread message count badge in the AppBar (tap to mark all read).
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Tooltip(
              message: unreadCount > 0
                  ? 'Tap to mark all messages as read'
                  : 'All messages read',
              child: Material(
                color: badgeBgColor,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: unreadCount > 0 ? _markAllAsRead : null,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Center(
                      child: Text(
                        '$unreadCount unread',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: badgeTextColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: widget.onToggleTheme,
            tooltip: widget.isDarkMode
                ? 'Switch to light theme'
                : 'Switch to dark theme',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        // Keep a comfortable chat width on large Chrome/desktop monitors while
        // staying full-width on Android phones.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: chatBgColor,
              border: Border.symmetric(
                vertical: BorderSide(color: dividerColor),
              ),
            ),
            child: Column(
              children: [
                // Contact header showing Ravi's avatar and online status indicator.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    border: Border(bottom: BorderSide(color: dividerColor)),
                  ),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: avatarBgColor,
                            child: Text(
                              'R',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: avatarTextColor,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: onlineColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: surfaceColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ravi',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: onlineColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Online',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: subtleTextColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Scrollable list of chat bubbles.
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      return ChatBubble(
                        message: _messages[index],
                        onToggleTranslate: () => _toggleTranslation(index),
                      );
                    },
                  ),
                ),

                // Message composer pinned at the bottom.
                MessageInput(onSendMessage: _addMessage),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
