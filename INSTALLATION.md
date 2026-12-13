# Local Setup & Installation

You don't need Android Studio or an Android Emulator to contribute to most of BloomPath. We run the app in **Google Chrome** using Flutter Web, and we keep a **Mock Mode (`USE_MOCK_AI=true`)** so you never need paid Gemini keys to work on UI or state issues.

Pick the setup that matches the issue you're working on:

| What you're working on | What you need installed |
| :--- | :--- |
| **Onboarding, JSON templates, wellness docs, design** | Just **Git** (and Figma/editor of choice) |
| **Flutter UI, themes, charts, screens, models** (~80% of code issues) | **Git**, **Flutter SDK 3.x**, **Google Chrome**, VS Code |
| **Cloud Functions, Firestore rules, Gemini backend** (`#4`, `#11`, `#12`, `#15`–`#19`, `#35`, `#43`) | Everything above + **Node.js 20+**, **Java 11/17+**, **Firebase CLI** |
| **Android notifications & release APK** | Flutter + a **real Android phone** plugged in via USB |

---

## 1. Install the basics

1. **Git:** [git-scm.com/downloads](https://git-scm.com/downloads)
2. **Google Chrome:** [google.com/chrome](https://www.google.com/chrome/)
3. **Flutter SDK (3.x):** Follow [docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install), add `flutter/bin` to your `PATH`, then run:
   ```bash
   flutter config --enable-web
   flutter devices
   ```
   As long as `Chrome (web)` shows up in `flutter devices`, you're good to go—ignore Android/Xcode warnings if you're only doing Web/UI issues.

---

## 2. Clone your fork

Fork `opencodeiiita/bloompath` on GitHub first, then clone your fork:

```bash
git clone https://github.com/<your-username>/bloompath.git
cd bloompath
git remote add upstream https://github.com/opencodeiiita/bloompath.git
```

---

## 3. Run the app in Chrome (Mock Mode)

Use this for almost every Flutter issue:

```bash
cd apps/mobile
flutter pub get
flutter run -d chrome --dart-define=USE_MOCK_AI=true
```

### Checking mobile layout inside Chrome
Even though we develop in Chrome, BloomPath is a phone app. Before taking screenshots for a PR:
1. Hit **`F12`** in Chrome (`Ctrl+Shift+I` / `Cmd+Option+I`).
2. Turn on Device Toolbar (`Ctrl+Shift+M` / `Cmd+Shift+M`).
3. Set the size to **`390 x 844`** (or pick Pixel 7 / iPhone 14).
4. Make sure nothing overflows in **Light** or **Dark** mode.

---

## 4. Backend & Firebase Emulators (only for backend issues)

You'll need **Node.js 20+**, **Java JDK 11 or 17+** (Firebase emulators require Java), and **Firebase CLI**:

```bash
npm install -g firebase-tools
```

### Build & test Cloud Functions
```bash
cd backend/functions
cp .env.example .env
npm install
npm run lint
npm run build
npm test
```

### Run local Firebase Emulators
From the repo root:
```bash
firebase emulators:start
```
Then in another terminal, point Chrome to the local emulators:
```bash
cd apps/mobile
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATOR=true
```
*(Never commit `.env`, `.secret.local`, or any API keys.)*

---

## 5. Testing notifications on a physical Android phone

Chrome cannot schedule background Android alarms (`flutter_local_notifications`). If you're working on Android notification or APK release issues:
1. Turn on **USB Debugging** in your phone's Developer Options and plug it in.
2. Check `flutter devices` to confirm your phone appears.
3. Run:
   ```bash
   cd apps/mobile
   flutter run --dart-define=USE_MOCK_AI=true
   ```

---

## 6. Checks to run before opening a PR

```bash
# Inside apps/mobile/
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test

# At repo root (once schema validation script is added)
node scripts/validate-templates.js
```

---

## Quick fixes if you get stuck

- **`Chrome` missing from `flutter devices`:** Run `flutter config --enable-web`. On Windows, if Chrome is in a custom path, set `CHROME_EXECUTABLE`.
- **Crash on Chrome saying `Unsupported operation: Platform._operatingSystem`:** Something used `dart:io` (`Platform.isAndroid`) or a mobile plugin without checking `if (!kIsWeb)`. Wrap it with `kIsWeb`.
- **Missing `.g.dart` or `.freezed.dart` files:** Run `dart run build_runner build --delete-conflicting-outputs` inside `apps/mobile/`.
- **Emulator fails to start:** Make sure `java -version` prints Java 11 or higher.
- **Weird cached web build:** Run `flutter clean && flutter pub get` and launch again.

Still stuck? Drop your terminal screenshot in **`#bloompath`** on the OpenCode Discord.
