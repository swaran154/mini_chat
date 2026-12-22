# Mini Chat

A beginner-friendly **Flutter** chat application built with clean, modular Dart code, built-in Material widgets, and free no-API-key English ↔ Telugu translation for newly sent messages.

## Features

- **5 sample messages** rendered as rounded chat bubbles:
  - Other person (**Ravi**) aligned to the **left**
  - Current user (**Me**) aligned to the **right**
- **Send messages** using the **Send** button or by pressing **Enter** (button stays disabled while input is empty or whitespace-only)
- **Unread message counter**: displays the unread count in the AppBar (tap to mark all read, or clears automatically when you reply)
- **Local persistence**: saves messages, read state, and cached translations across restarts via `shared_preferences`
- **Input clearing & validation**: empty and spaces-only messages are ignored using `trim()`
- **Auto-scrolling**: smoothly scrolls to the newest message using `ScrollController` (with `hasClients` and `mounted` guards)
- **English ↔ Telugu translation**:
  - The 5 sample messages always use locally stored Telugu text (instant & offline)
  - Newly sent custom messages check a local phrase map first, then call free no-key translation endpoints (with caching and offline fallback)
- **Timestamps**: sample timestamps for initial messages and local current time for newly sent messages
- **Light & Dark theme toggle**: switch themes directly from the AppBar with readable contrast in both modes
- **Responsive layout**: full-width on Android phones and centered with a comfortable max width on Chrome/desktop screens
- **GitHub Pages deployment**: included GitHub Actions workflow builds and publishes Flutter Web automatically

## Sample Data

| From | Alignment | English | Telugu | Timestamp |
| :--- | :--- | :--- | :--- | :--- |
| Ravi | Left | Good morning! | శుభోదయం! | 9:00 AM |
| Me | Right | How are you? | మీరు ఎలా ఉన్నారు? | 9:01 AM |
| Ravi | Left | I am fine, thank you. | నేను బాగున్నాను, ధన్యవాదాలు. | 9:02 AM |
| Ravi | Left | Are you coming to the meeting? | మీరు సమావేశానికి వస్తున్నారా? | 9:03 AM |
| Me | Right | Yes, I will be there at 10. | అవును, నేను 10 గంటలకు అక్కడ ఉంటాను. | 9:04 AM |

> **Free live translation for new messages:** `lib/services/translation_service.dart` checks the local offline phrase dictionary first, then calls **MyMemory** (`https://api.mymemory.translated.net/get?q=<message>&langpair=en|te`) as the primary API (with optional `--dart-define=MYMEMORY_API_KEY=your_key` if you register a key for higher daily quota), falls back to the free `translate.googleapis.com` GTX endpoint if rate-limited, and finally falls back to an offline word dictionary if unreachable.

## Project Structure

```text
mini_chat/
├── .github/
│   └── workflows/
│       └── deploy.yml              # GitHub Actions workflow for GitHub Pages
├── .gitignore
├── android/                        # Android platform configuration
├── lib/
│   ├── main.dart                   # Entry point & light/dark theme setup
│   ├── models/
│   │   └── chat_message.dart       # ChatMessage model, JSON serialization, time formatter
│   ├── screens/
│   │   └── chat_screen.dart        # Chat screen, unread badge, persistence, auto-scroll
│   ├── services/
│   │   ├── message_storage.dart    # SharedPreferences JSON storage across restarts
│   │   └── translation_service.dart # Offline phrase map + free no-key English→Telugu lookup
│   └── widgets/
│       ├── chat_bubble.dart        # Individual message bubble, Translate button & timestamp
│       └── message_input.dart      # TextField, disabled-when-empty Send button & disposal
├── test/
│   └── widget_test.dart            # Widget & service tests covering all core features
├── web/                            # Web platform configuration (title: Mini Chat)
├── analysis_options.yaml
└── pubspec.yaml                    # flutter, material_ui, http, and shared_preferences
```

## Architecture Overview

| File | Responsibility |
| :--- | :--- |
| `lib/main.dart` | Launches `MiniChatApp`, manages `ThemeMode` (light/dark), and defines Material 3 themes. |
| `lib/models/chat_message.dart` | Defines `MessageSender` (`me`, `other`), immutable `ChatMessage` model with `copyWith`, unread/loading/cache flags, `toJson`/`fromJson`, and `formatMessageTime()`. |
| `lib/services/message_storage.dart` | Saves and restores chat messages as JSON using `SharedPreferences` across app restarts and browser refreshes. |
| `lib/services/translation_service.dart` | Checks local phrase map first, then fetches free English → Telugu translation with backup & offline word-dictionary fallback. |
| `lib/widgets/chat_bubble.dart` | Renders one message bubble aligned left/right with theme-aware colors, an internal **Translate** / **Translating...** / **Show English** button, unread dot, and timestamp underneath. |
| `lib/widgets/message_input.dart` | Provides the text box and circular Send button (disabled when empty or spaces-only), supports Enter submission, and disposes `TextEditingController` and `FocusNode`. |
| `lib/screens/chat_screen.dart` | Displays the `"Chat Screen"` AppBar with unread count badge and theme toggle, **Ravi** contact header with green `"Online"` indicator, `ListView.builder` of messages, persistence, async translation caching, and `ScrollController` auto-scroll logic. |

## Prerequisites

- **Flutter SDK** (`3.47+` / `3.50+` recommended — uses `package:material_ui/material_ui.dart`)
- **Dart SDK** (`^3.14.0`)
- **Google Chrome** (for web) and/or **Android Studio / Android device** (for Android)

## Running the App

Install dependencies:

```bash
flutter pub get
```

### Run on Chrome

```bash
flutter run -d chrome
```

### Run on Android

Connect an Android device (with USB debugging enabled) or start an emulator:

```bash
flutter devices
flutter run
```

To build a release APK:

```bash
flutter build apk --release
```

## Quality Checks & Tests

```bash
flutter analyze
flutter test
flutter build web --release
```

The widget test suite in `test/widget_test.dart` verifies:
- AppBar title (`Chat Screen`), contact header (`Ravi`, `Online`), and all 5 initial messages
- Left/right bubble alignment (`other` left, `me` right)
- Sending messages via both the Send button and the Enter key, and clearing the input
- Rejecting empty and spaces-only messages
- Switching messages between English and Telugu
- Auto-scrolling to the latest message when the list overflows
- Toggling between light and dark themes

## Deploying to GitHub Pages

This repository includes `.github/workflows/deploy.yml`, which automatically runs `flutter pub get`, `flutter analyze`, `flutter test`, builds Flutter Web with the repository's base path, and deploys to GitHub Pages on every push to `main`:

```bash
flutter build web --release --base-href "/<repo-name>/"
```

To enable deployment:
1. Open your repository on GitHub and go to **Settings → Pages**.
2. Under **Build and deployment → Source**, select **GitHub Actions**.
3. Push to `main` (or trigger the workflow manually from the **Actions** tab).
4. Once complete, your app will be live at:
   ```text
   https://<your-username>.github.io/<repo-name>/
   ```
