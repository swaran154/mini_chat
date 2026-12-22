import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/chat_message.dart';

/// Persists chat messages locally using [SharedPreferences] so they survive
/// app restarts on Android and page refreshes on Chrome/Web.
class MessageStorage {
  const MessageStorage();

  static const String _storageKey = 'mini_chat_messages_v1';

  /// Loads saved messages from local storage.
  /// Returns `null` when nothing has been saved yet or if stored data is invalid.
  Future<List<ChatMessage>?> loadMessages() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? rawJson = prefs.getString(_storageKey);
      if (rawJson == null || rawJson.isEmpty) {
        return null;
      }

      final Object? decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return null;
      }

      final List<ChatMessage> messages = decoded
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();

      return messages.isEmpty ? null : messages;
    } catch (_) {
      return null;
    }
  }

  /// Saves the full [messages] list as a JSON string in local storage.
  Future<void> saveMessages(List<ChatMessage> messages) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> serialized =
          messages.map((ChatMessage message) => message.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(serialized));
    } catch (_) {
      // Ignore storage errors silently so chat remains usable.
    }
  }
}
