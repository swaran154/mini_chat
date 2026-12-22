import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mini_chat/main.dart';
import 'package:mini_chat/screens/chat_screen.dart';
import 'package:mini_chat/services/translation_service.dart';
import 'package:mini_chat/widgets/chat_bubble.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Displays header, Ravi online status, and all 5 initial messages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiniChatApp());

    // Header and contact info.
    expect(find.text('Chat Screen'), findsOneWidget);
    expect(find.text('Ravi'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);

    // Exactly five initial chat bubbles.
    expect(find.byType(ChatBubble), findsNWidgets(5));

    // Verify all five English sample messages and timestamps.
    expect(find.text('Good morning!'), findsOneWidget);
    expect(find.text('How are you?'), findsOneWidget);
    expect(find.text('I am fine, thank you.'), findsOneWidget);
    expect(find.text('Are you coming to the meeting?'), findsOneWidget);
    expect(find.text('Yes, I will be there at 10.'), findsOneWidget);

    expect(find.text('9:00 AM'), findsOneWidget);
    expect(find.text('9:01 AM'), findsOneWidget);
    expect(find.text('9:02 AM'), findsOneWidget);
    expect(find.text('9:03 AM'), findsOneWidget);
    expect(find.text('9:04 AM'), findsOneWidget);

    // Verify alignment: Ravi (other) on left, Me on right.
    final List<Align> bubbleAlignments = tester
        .widgetList<Align>(
          find.descendant(
            of: find.byType(ChatBubble),
            matching: find.byType(Align),
          ),
        )
        .toList();

    expect(bubbleAlignments[0].alignment, Alignment.centerLeft);
    expect(bubbleAlignments[1].alignment, Alignment.centerRight);
    expect(bubbleAlignments[2].alignment, Alignment.centerLeft);
    expect(bubbleAlignments[3].alignment, Alignment.centerLeft);
    expect(bubbleAlignments[4].alignment, Alignment.centerRight);
  });

  testWidgets('Sends a message via Send button and Enter key, clears input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiniChatApp());

    final Finder inputField = find.byType(TextField);
    final Finder sendButton = find.byIcon(Icons.send_rounded);

    // Send using Send button.
    await tester.enterText(inputField, 'Hello Ravi!');
    await tester.pump();
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    expect(find.text('Hello Ravi!'), findsOneWidget);
    expect(
      tester.widget<ListView>(find.byType(ListView)).childrenDelegate.estimatedChildCount,
      6,
    );
    expect(tester.widget<TextField>(inputField).controller?.text, isEmpty);

    // Send using keyboard Enter / submit action.
    await tester.enterText(inputField, '  Testing Enter key  ');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.text('Testing Enter key'), findsOneWidget);
    expect(
      tester.widget<ListView>(find.byType(ListView)).childrenDelegate.estimatedChildCount,
      7,
    );
  });

  testWidgets('Ignores empty and spaces-only messages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiniChatApp());

    final Finder inputField = find.byType(TextField);
    final Finder sendButton = find.byIcon(Icons.send_rounded);

    // Empty input.
    await tester.tap(sendButton);
    await tester.pump();
    expect(
      tester.widget<ListView>(find.byType(ListView)).childrenDelegate.estimatedChildCount,
      5,
    );

    // Spaces-only input.
    await tester.enterText(inputField, '     ');
    await tester.tap(sendButton);
    await tester.pump();
    expect(
      tester.widget<ListView>(find.byType(ListView)).childrenDelegate.estimatedChildCount,
      5,
    );

    // Spaces-only submitted via Enter.
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(
      tester.widget<ListView>(find.byType(ListView)).childrenDelegate.estimatedChildCount,
      5,
    );
  });

  testWidgets('Toggles a message between English and Telugu', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiniChatApp());

    // Initially shows English for the first message.
    expect(find.text('Good morning!'), findsOneWidget);
    expect(find.text('శుభోదయం!'), findsNothing);

    // Tap Translate on the first message.
    await tester.tap(find.text('Translate').first);
    await tester.pump();

    expect(find.text('Good morning!'), findsNothing);
    expect(find.text('శుభోదయం!'), findsOneWidget);
    expect(find.text('Show English'), findsOneWidget);

    // Tap Show English to switch back.
    await tester.tap(find.text('Show English').first);
    await tester.pump();

    expect(find.text('Good morning!'), findsOneWidget);
    expect(find.text('శుభోదయం!'), findsNothing);
  });

  testWidgets('Auto-scrolls to the newest message when list overflows', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiniChatApp());

    final Finder inputField = find.byType(TextField);
    final Finder sendButton = find.byIcon(Icons.send_rounded);

    for (int i = 1; i <= 10; i++) {
      await tester.enterText(inputField, 'Message number $i');
      await tester.pump();
      await tester.tap(sendButton);
      await tester.pumpAndSettle();
    }

    // Verify latest message is scrolled into view and scrollable offset moved.
    expect(find.text('Message number 10'), findsOneWidget);
    final ScrollableState scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollable.position.pixels, greaterThan(0));
  });

  testWidgets('Toggles between light and dark themes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiniChatApp());

    // Starts in light mode.
    BuildContext context = tester.element(find.byType(ChatBubble).first);
    expect(Theme.of(context).brightness, Brightness.light);
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);

    // Toggle to dark mode.
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();

    context = tester.element(find.byType(ChatBubble).first);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

    // Toggle back to light mode.
    await tester.tap(find.byIcon(Icons.light_mode_rounded));
    await tester.pumpAndSettle();

    context = tester.element(find.byType(ChatBubble).first);
    expect(Theme.of(context).brightness, Brightness.light);
  });

  testWidgets('Translates newly sent messages using offline phrase cache and free translator', (
    WidgetTester tester,
  ) async {
    int networkCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(
          isDarkMode: false,
          onToggleTheme: () {},
          translator: (String text) async {
            networkCalls++;
            return 'ఈరోజు ఎక్కడికి వెళ్తున్నావు?';
          },
        ),
      ),
    );

    final Finder inputField = find.byType(TextField);
    final Finder sendButton = find.byIcon(Icons.send_rounded);

    // 1. Known local phrase translates instantaneously with zero network calls.
    await tester.enterText(inputField, 'Thank you!');
    await tester.pump();
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Translate').last);
    await tester.pump();
    expect(find.text('ధన్యవాదాలు!'), findsOneWidget);
    expect(networkCalls, 0);

    // 2. Arbitrary new sentence calls the translator once and caches the result.
    await tester.enterText(inputField, 'Where are you going today?');
    await tester.pump();
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Translate').last);
    await tester.pumpAndSettle();
    expect(find.text('ఈరోజు ఎక్కడికి వెళ్తున్నావు?'), findsOneWidget);
    expect(networkCalls, 1);

    // Toggle back to English and to Telugu again: uses cached translation.
    await tester.tap(find.text('Show English').last);
    await tester.pump();
    expect(find.text('Where are you going today?'), findsOneWidget);

    await tester.tap(find.text('Translate').last);
    await tester.pump();
    expect(find.text('ఈరోజు ఎక్కడికి వెళ్తున్నావు?'), findsOneWidget);
    expect(networkCalls, 1);
  });

  test('TranslationService uses MyMemory primary, Google GTX backup, and offline fallbacks', () async {
    // 1. Primary MyMemory API response.
    final TranslationService myMemoryService = TranslationService(
      client: MockClient((http.Request request) async {
        expect(request.url.host, 'api.mymemory.translated.net');
        expect(request.url.queryParameters['q'], 'Where are you?');
        expect(request.url.queryParameters['langpair'], 'en|te');
        return http.Response(
          '{"responseStatus":200,"responseData":{"translatedText":"మీరు ఎక్కడ ఉన్నారు?"}}',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    expect(
      await myMemoryService.translateEnglishToTelugu('Where are you?'),
      'మీరు ఎక్కడ ఉన్నారు?',
    );

    // 2. Falls back to Google GTX when MyMemory hits rate limit (429).
    final TranslationService fallbackService = TranslationService(
      client: MockClient((http.Request request) async {
        if (request.url.host == 'api.mymemory.translated.net') {
          return http.Response('rate limited', 429);
        }
        expect(request.url.host, 'translate.googleapis.com');
        return http.Response(
          '[[["హలో! ","Hello! ",null,null,3],["ఎలా ఉన్నారు?","How are you?",null,null,3]]]',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    expect(
      await fallbackService.translateEnglishToTelugu('Hello! How are you?'),
      'హలో! ఎలా ఉన్నారు?',
    );

    // 3. Falls back to local word dictionary when both endpoints fail.
    final TranslationService offlineService = TranslationService(
      client: MockClient((http.Request request) async {
        return http.Response('offline', 503);
      }),
    );
    expect(
      await offlineService.translateEnglishToTelugu('Meeting today?'),
      'సమావేశం ఈరోజు?',
    );

    // 4. Returns honest unavailable fallback for unknown offline text.
    expect(
      await offlineService.translateEnglishToTelugu('xyzqwerty'),
      TranslationService.unavailableFallback,
    );
  });

  testWidgets('Disables Send button while input is empty or whitespace-only', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiniChatApp());

    InkWell sendInkWell() => tester.widget<InkWell>(
      find.ancestor(
        of: find.byIcon(Icons.send_rounded),
        matching: find.byType(InkWell),
      ),
    );

    // Initially empty -> disabled.
    expect(sendInkWell().onTap, isNull);

    // Spaces only -> still disabled.
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(sendInkWell().onTap, isNull);

    // Valid text -> enabled.
    await tester.enterText(find.byType(TextField), 'Hi Ravi');
    await tester.pump();
    expect(sendInkWell().onTap, isNotNull);

    // After sending and clearing -> disabled again.
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(sendInkWell().onTap, isNull);
  });

  testWidgets('Shows unread count in AppBar and clears on tap or reply', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiniChatApp());

    // Initially Ravi's 3 incoming messages are unread.
    expect(find.text('3 unread'), findsOneWidget);

    // Tapping the badge marks all as read.
    await tester.tap(find.text('3 unread'));
    await tester.pump();
    expect(find.text('0 unread'), findsOneWidget);

    // Replying on a fresh session also marks unread messages as read.
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MiniChatApp(key: ValueKey('fresh')));
    await tester.pumpAndSettle();
    expect(find.text('3 unread'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'See you soon!');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('0 unread'), findsOneWidget);
  });

  testWidgets('Persists messages, read state, and translations across restart', (
    WidgetTester tester,
  ) async {
    // First app session: send a message and translate it.
    await tester.pumpWidget(const MiniChatApp(key: ValueKey('session-1')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Thank you!');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Translate').last);
    await tester.pumpAndSettle();
    expect(find.text('ధన్యవాదాలు!'), findsOneWidget);
    expect(find.text('0 unread'), findsOneWidget);

    // Simulate closing and reopening the app with a brand-new widget tree.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(const MiniChatApp(key: ValueKey('session-2')));
    await tester.pumpAndSettle();

    expect(find.text('ధన్యవాదాలు!'), findsOneWidget);
    expect(find.text('0 unread'), findsOneWidget);
    expect(
      tester.widget<ListView>(find.byType(ListView)).childrenDelegate.estimatedChildCount,
      6,
    );
  });
}
