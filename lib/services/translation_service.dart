import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Translates English text to Telugu using:
/// 1. Local offline phrase dictionary (instant, no internet required)
/// 2. Free no-key web translation endpoints (works for any sentence)
/// 3. Local offline word dictionary fallback if offline or rate-limited
class TranslationService {
  TranslationService({this._client});

  final http.Client? _client;

  static const String unavailableFallback =
      'స్థానిక అనువాదం అందుబాటులో లేదు\n'
      '(Translation unavailable right now — please check your internet connection)';

  /// Common full phrases checked locally before making any network request.
  static const Map<String, String> _englishToTeluguPhrases = {
    'good morning': 'శుభోదయం',
    'good afternoon': 'శుభ మధ్యాహ్నం',
    'good evening': 'శుభ సాయంత్రం',
    'good night': 'శుభ రాత్రి',
    'how are you': 'మీరు ఎలా ఉన్నారు',
    'i am fine': 'నేను బాగున్నాను',
    'i am fine, thank you': 'నేను బాగున్నాను, ధన్యవాదాలు',
    'thank you': 'ధన్యవాదాలు',
    'thanks': 'ధన్యవాదాలు',
    'see you tomorrow': 'రేపు కలుద్దాం',
    'see you soon': 'త్వరలో కలుద్దాం',
    'i am learning flutter': 'నేను ఫ్లట్టర్ నేర్చుకుంటున్నాను',
    'i am happy': 'నేను సంతోషంగా ఉన్నాను',
    'on my way': 'నేను వస్తున్నాను',
    'are you coming to the meeting': 'మీరు సమావేశానికి వస్తున్నారా',
    'yes, i will be there at 10': 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను',
    'what are you doing': 'మీరు ఏమి చేస్తున్నారు',
    'take care': 'జాగ్రత్తగా ఉండండి',
    'no problem': 'పర్వాలేదు',
  };

  /// Single-word fallback dictionary used when offline or APIs are unreachable.
  static const Map<String, String> _englishToTeluguWords = {
    'hello': 'నమస్కారం',
    'hi': 'హాయ్',
    'good': 'మంచి',
    'morning': 'ఉదయం',
    'evening': 'సాయంత్రం',
    'night': 'రాత్రి',
    'yes': 'అవును',
    'no': 'కాదు',
    'ok': 'సరే',
    'okay': 'సరే',
    'please': 'దయచేసి',
    'sorry': 'క్షమించండి',
    'welcome': 'స్వాగతం',
    'bye': 'వీడ్కోలు',
    'today': 'ఈరోజు',
    'tomorrow': 'రేపు',
    'meeting': 'సమావేశం',
    'flutter': 'ఫ్లట్టర్',
    'happy': 'సంతోషంగా',
    'great': 'అద్భుతం',
    'thanks': 'ధన్యవాదాలు',
    'you': 'మీరు',
    'i': 'నేను',
  };

  /// Checks the local phrase map for an instant offline match.
  /// Returns `null` when no exact local phrase matches.
  static String? lookupOfflinePhrase(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    final RegExp trailingPunct = RegExp(r'([.!?]+)$');
    final String punctuation = trailingPunct.firstMatch(trimmed)?.group(0) ?? '';
    final String normalized = trimmed
        .replaceAll(trailingPunct, '')
        .trim()
        .toLowerCase();

    final String? match = _englishToTeluguPhrases[normalized];
    return match != null ? '$match$punctuation' : null;
  }

  /// Translates [text] from English to Telugu for newly sent messages.
  Future<String> translateEnglishToTelugu(String text) async {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    // 1. Instant offline phrase match.
    final String? offlinePhrase = lookupOfflinePhrase(trimmed);
    if (offlinePhrase != null) {
      return offlinePhrase;
    }

    final http.Client client = _client ?? http.Client();
    final bool shouldClose = _client == null;

    try {
      // 2. Primary: MyMemory free API (https://api.mymemory.translated.net/get?q=<message>&langpair=en|te).
      final String? myMemoryResult = await _fetchFromMyMemory(client, trimmed);
      if (myMemoryResult != null && myMemoryResult.isNotEmpty) {
        return myMemoryResult;
      }

      // 3. Backup: free public Google Translate GTX endpoint if MyMemory is rate-limited.
      final String? gtxResult = await _fetchFromGoogleGtx(client, trimmed);
      if (gtxResult != null && gtxResult.isNotEmpty) {
        return gtxResult;
      }
    } finally {
      if (shouldClose) {
        client.close();
      }
    }

    // 4. Offline word-by-word dictionary fallback.
    final String? wordFallback = _translateOfflineWords(trimmed);
    if (wordFallback != null) {
      return wordFallback;
    }

    return unavailableFallback;
  }

  /// Optional MyMemory API key passed securely at build time via:
  /// `--dart-define=MYMEMORY_API_KEY=your_key`
  static const String _myMemoryApiKey =
      String.fromEnvironment('MYMEMORY_API_KEY');

  /// Calls the free MyMemory translation API:
  /// `https://api.mymemory.translated.net/get?q=<message>&langpair=en|te`
  Future<String?> _fetchFromMyMemory(http.Client client, String text) async {
    try {
      final Map<String, String> queryParams = {
        'q': text,
        'langpair': 'en|te',
        if (_myMemoryApiKey.isNotEmpty) 'key': _myMemoryApiKey,
      };

      final Uri uri = Uri.https(
        'api.mymemory.translated.net',
        '/get',
        queryParams,
      );

      final http.Response response =
          await client.get(uri).timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) {
        return null;
      }

      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      if (decoded['responseStatus'] != 200 || decoded['quotaFinished'] == true) {
        return null;
      }

      final Object? responseData = decoded['responseData'];
      if (responseData is Map<String, dynamic>) {
        final Object? translated = responseData['translatedText'];
        if (translated is String && translated.trim().isNotEmpty) {
          return translated.trim();
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Backup: calls the free public Google Translate GTX endpoint.
  /// Note: This is an unofficial endpoint best suited for demos and free apps.
  Future<String?> _fetchFromGoogleGtx(http.Client client, String text) async {
    try {
      final Uri uri = Uri.https(
        'translate.googleapis.com',
        '/translate_a/single',
        {
          'client': 'gtx',
          'sl': 'en',
          'tl': 'te',
          'dt': 't',
          'q': text,
        },
      );

      final http.Response response =
          await client.get(uri).timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) {
        return null;
      }

      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List || decoded.isEmpty || decoded.first is! List) {
        return null;
      }

      final StringBuffer buffer = StringBuffer();
      for (final Object? segment in decoded.first as List) {
        if (segment is List && segment.isNotEmpty && segment.first is String) {
          buffer.write(segment.first as String);
        }
      }

      final String translated = buffer.toString().trim();
      return translated.isEmpty ? null : translated;
    } catch (_) {
      return null;
    }
  }

  /// Word-by-word lookup used only when online translation cannot be reached.
  String? _translateOfflineWords(String text) {
    final RegExp trailingPunct = RegExp(r'([.!?]+)$');
    final String punctuation = trailingPunct.firstMatch(text)?.group(0) ?? '';
    final String normalized = text
        .replaceAll(trailingPunct, '')
        .trim()
        .toLowerCase();

    final List<String> words = normalized.split(RegExp(r'\s+'));
    int matchedCount = 0;

    final List<String> translatedWords = words.map((String word) {
      final String cleanWord = word.replaceAll(RegExp(r'[^\w]'), '');
      final String? wordMatch = _englishToTeluguWords[cleanWord];
      if (wordMatch != null) {
        matchedCount++;
        return wordMatch;
      }
      return word;
    }).toList();

    if (matchedCount == 0) {
      return null;
    }
    return '${translatedWords.join(' ')}$punctuation';
  }
}
