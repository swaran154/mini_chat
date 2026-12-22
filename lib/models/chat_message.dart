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
  });

  /// Original English text of the message.
  final String englishText;

  /// Locally stored or cached Telugu translation of the message.
  final String teluguText;

  /// Identifies whether the message was sent by [MessageSender.me] or [MessageSender.other].
  final MessageSender sender;

  /// Formatted time string shown below the message bubble (e.g. "10:05 AM").
  final String timestamp;

  /// Tracks whether the Telugu translation is currently displayed.
  final bool isTranslated;

  /// Tracks whether a live translation request is currently in progress.
  final bool isTranslating;

  /// Whether [teluguText] is already stored/cached locally.
  final bool isTranslationLoaded;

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
  }) {
    return ChatMessage(
      englishText: englishText,
      teluguText: teluguText ?? this.teluguText,
      sender: sender,
      timestamp: timestamp,
      isTranslated: isTranslated ?? this.isTranslated,
      isTranslating: isTranslating ?? this.isTranslating,
      isTranslationLoaded: isTranslationLoaded ?? this.isTranslationLoaded,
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
