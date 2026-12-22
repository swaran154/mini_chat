/// Represents who sent a chat message.
enum MessageSender {
  /// A message sent by the current user (displayed on the right).
  me,

  /// A message sent by the other person (displayed on the left).
  other,
}

/// Data model for a single chat message with local English/Telugu text.
class ChatMessage {
  const ChatMessage({
    required this.englishText,
    required this.teluguText,
    required this.sender,
    required this.timestamp,
    this.isTranslated = false,
    this.isTranslating = false,
    this.isTranslationLoaded = true,
    this.isUnread = false,
  });

  /// Original English text of the message.
  final String englishText;

  /// Locally stored or cached Telugu translation of the message.
  final String teluguText;

  /// Identifies whether the message was sent by [MessageSender.me] or [MessageSender.other].
  final MessageSender sender;

  /// Formatted time string shown below the message bubble (e.g. "9:04 AM").
  final String timestamp;

  /// Tracks whether the Telugu translation is currently displayed.
  final bool isTranslated;

  /// Tracks whether a live translation request is currently in progress.
  final bool isTranslating;

  /// Whether [teluguText] is already stored/cached locally.
  final bool isTranslationLoaded;

  /// Tracks whether an incoming message has not yet been read by the user.
  final bool isUnread;

  /// Convenience getter for aligning and styling bubbles.
  bool get isMe => sender == MessageSender.me;

  /// Returns whichever language text should currently be shown.
  String get displayText =>
      isTranslated && teluguText.isNotEmpty ? teluguText : englishText;

  /// Returns a copy of this message with updated fields.
  ChatMessage copyWith({
    String? teluguText,
    bool? isTranslated,
    bool? isTranslating,
    bool? isTranslationLoaded,
    bool? isUnread,
  }) {
    return ChatMessage(
      englishText: englishText,
      teluguText: teluguText ?? this.teluguText,
      sender: sender,
      timestamp: timestamp,
      isTranslated: isTranslated ?? this.isTranslated,
      isTranslating: isTranslating ?? this.isTranslating,
      isTranslationLoaded: isTranslationLoaded ?? this.isTranslationLoaded,
      isUnread: isUnread ?? this.isUnread,
    );
  }

  /// Converts this message into a JSON-serializable map for local storage.
  Map<String, dynamic> toJson() {
    return {
      'englishText': englishText,
      'teluguText': teluguText,
      'sender': sender.name,
      'timestamp': timestamp,
      'isTranslated': isTranslated,
      'isTranslationLoaded': isTranslationLoaded,
      'isUnread': isUnread,
    };
  }

  /// Recreates a [ChatMessage] from a map loaded from local storage.
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final String senderName = json['sender'] as String? ?? 'other';
    final MessageSender parsedSender = senderName == MessageSender.me.name
        ? MessageSender.me
        : MessageSender.other;

    return ChatMessage(
      englishText: json['englishText'] as String? ?? '',
      teluguText: json['teluguText'] as String? ?? '',
      sender: parsedSender,
      timestamp: json['timestamp'] as String? ?? '',
      isTranslated: json['isTranslated'] as bool? ?? false,
      isTranslating: false,
      isTranslationLoaded: json['isTranslationLoaded'] as bool? ?? true,
      isUnread: json['isUnread'] as bool? ?? false,
    );
  }
}

/// Formats a [DateTime] into a readable 12-hour clock string like "2:05 PM".
String formatMessageTime(DateTime dateTime) {
  final int hour24 = dateTime.hour;
  final String period = hour24 >= 12 ? 'PM' : 'AM';
  final int hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final String minute = dateTime.minute.toString().padLeft(2, '0');
  return '$hour12:$minute $period';
}
