# Mini Chat

A beginner-friendly, offline **Flutter** chat application built with clean, modular Dart code and built-in Material widgets only (no Firebase, no external APIs, and no third-party translation packages).

## Features

- **5 sample messages** rendered as rounded chat bubbles:
  - Other person (**Ravi**) aligned to the **left**
  - Current user (**Me**) aligned to the **right**
- **Send messages** using the **Send** button or by pressing **Enter**
- **Input clearing & validation**: empty and spaces-only messages are ignored using `trim()`
- **Auto-scrolling**: smoothly scrolls to the newest message using `ScrollController` (with `hasClients` and `mounted` guards)
- **Offline English ↔ Telugu translation**: each bubble includes a **Translate** / **Show English** button backed strictly by locally stored data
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

> Newly sent custom messages stay completely offline. Tapping **Translate** on them toggles to a local offline notice (`స్థానిక అనువాదం అందుబాటులో లేదు`) and back to the original message.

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
│   │   └── chat_message.dart       # ChatMessage model, MessageSender enum, time formatter
│   ├── screens/
│   │   └── chat_screen.dart        # Chat screen, state management, sample data, auto-scroll
│   └── widgets/
│       ├── chat_bubble.dart        # Individual message bubble, Translate button & timestamp
│       └── message_input.dart      # TextField, Send button, trim validation & disposal
├── test/
│   └── widget_test.dart            # Widget tests covering all core features
├── web/                            # Web platform configuration (title: Mini Chat)
├── analysis_options.yaml
└── pubspec.yaml                    # Built-in flutter & material_ui dependencies only
```

## Architecture Overview

| File | Responsibility |
| :--- | :--- |
| `lib/main.dart` | Launches `MiniChatApp`, manages `ThemeMode` (light/dark), and defines Material 3 themes. |
| `lib/models/chat_message.dart` | Defines `MessageSender` (`me`, `other`), immutable `ChatMessage` model with `copyWith`, and `formatMessageTime()`. |
| `lib/widgets/chat_bubble.dart` | Renders one message bubble aligned left/right with theme-aware colors, an internal **Translate** / **Show English** button, and the timestamp underneath. |
| `lib/widgets/message_input.dart` | Provides the text box and circular Send button, validates input with `trim()`, supports Enter submission, and disposes `TextEditingController` and `FocusNode`. |
| `lib/screens/chat_screen.dart` | Displays the `"Chat Screen"` AppBar with theme toggle, **Ravi** contact header with green `"Online"` indicator, `ListView.builder` of messages, and `ScrollController` auto-scroll logic. |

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
