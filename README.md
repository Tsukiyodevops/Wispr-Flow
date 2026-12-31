# Wispr Flow

[![India No 1](https://img.shields.io/badge/India%20%231-Made%20in%20India%20%F0%9F%87%AE%F0%9F%87%B3-FF9933?style=for-the-badge)](https://github.com/Murlikumar99/Wispr-Flow)
[![Download APK](https://img.shields.io/badge/Download-Release%20APK-138808?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Murlikumar99/Wispr-Flow/releases/latest)
[![Android](https://img.shields.io/badge/Android-11%2B%20(API%2030%2B)-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Murlikumar99/Wispr-Flow/releases)
[![iOS](https://img.shields.io/badge/iPhone%20%2F%20iOS-Swift%20Runner-000000?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/Murlikumar99/Wispr-Flow/releases)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Kotlin](https://img.shields.io/badge/Kotlin-Android%20Service-7F52FF?style=for-the-badge&logo=kotlin&logoColor=white)](https://kotlinlang.org)
[![Rust](https://img.shields.io/badge/Rust-TinyASR%20JNI-000000?style=for-the-badge&logo=rust&logoColor=white)](https://www.rust-lang.org)
[![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-APK%20%26%20IPA%20CI-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/Murlikumar99/Wispr-Flow/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)

**Speak instead of typing, in any Android or iOS app (`com.wispr.flowapp`).** A **`frosted-glass mic button`** floats above your keyboard whenever one is open: **`tap it, talk naturally, tap done`**, and **`polished text`** is typed right where your cursor is. Core speech recognition runs **`100% offline`** on your phone with [**`TinyASR`**](https://github.com/dkaraush/tinyasr) and **`Silero VAD`**, with optional **`Bring-Your-Own-Key (BYOK)`** cloud AI support for **`Claude`**, **`ChatGPT`**, **`Gemini`**, **`Groq`**, **`OpenRouter`**, **`Mistral`**, and **`Custom OpenAI-compatible APIs`**.

> [!IMPORTANT]
> **Privacy-First Architecture:** Your voice audio never leaves your device for speech-to-text. Internet access is used **only** if you download extra offline language packs or optionally configure your own AI API key.

---

## About

**Wispr Flow** is a privacy-first, offline-capable voice dictation keyboard overlay, voice scratchpad, and multi-speaker **AI Notetaker** built with **Flutter**, **Kotlin**, **Swift**, and **Rust**. Designed with a frosted **Glassmorphism** UI and a 5-tab floating pill navigation bar (`Home`, `Dictionary`, `Snippets`, `Style`, `Scratchpad`), it lets you speak 4× faster than typing across WhatsApp, Gmail, Slack, ChatGPT, Notes, and every other app—while keeping your voice data on your device.

`#WisprFlow` `#VoiceDictation` `#SpeechToText` `#AINotetaker` `#OfflineAI` `#Android` `#iOS` `#Flutter` `#Rust` `#TinyASR` `#Glassmorphism`

![Tap the mic button, talk, and the text is in the message](docs/dictation.png)

---

## How It Works & OS Support

![Wispr Flow — How It Works & OS Support](docs/how-it-works-os.png)

### End-to-End Architecture Pipeline

1. **Voice Input (`KeylessService` on Android / `AVAudioEngine` on iOS)**
   - On **Android**, a single lightweight **`AccessibilityService`** (`KeylessService.kt`) watches for the on-screen keyboard window (`TYPE_INPUT_METHOD`), draws the **floating frosted-glass mic button** above it (requiring **no separate "Display over other apps" permission**), and **hides automatically** on password fields, number/date fields, and the lock screen.
   - On **iPhone / iOS**, **`AppDelegate.swift`** uses **`AVAudioEngine`** + **`SFSpeechRecognizer`** to stream **live microphone audio** and partial speech recognition directly into the **Scratchpad** and **AI Notetaker**.

2. **On-Device AI Engine (`native/engine` in Rust)**
   - Audio is streamed at **16 kHz** into a dedicated native worker thread (`Speech.kt` → `Native.kt` → **Rust JNI**).
   - **Silero VAD** segments natural speech pauses in real time, **tinylid** identifies the spoken language automatically when multiple languages are enabled, and **TinyASR** transcribes **sentence-by-sentence** while you speak so finalization is **near-instant**.
   - The **English pack is bundled directly inside the app**; **75+ additional languages** (~30 MB each) can be downloaded on demand from a pinned Hugging Face revision verified against `packs.json`.

3. **Smart Polish, Snippets, Tone Styles & Optional Cloud AI (`Polish.kt` + `AiClient`)**
   - **Filler & Repetition Cleanup:** Automatically strips English fillers (`um`, `uh`, `erm`), repeated words (`the the`, `by by`), and common mid-sentence self-corrections (`friday actually monday`).
   - **Snippets Expansion:** Matches your saved voice shortcut triggers (e.g., `my email address` or `organize thoughts prompt`) and expands them into full formatted text blocks.
   - **Tone / Styles:** Formats your output according to your chosen style (**Formal**, **Casual**, **Very Casual**, or **Excited**).
   - **Bring-Your-Own-Key (BYOK) AI:** Optionally add your own API key in **Settings → AI & API Keys** for **Google Gemini**, **ChatGPT (OpenAI)**, **Claude (Anthropic)**, **Groq**, **OpenRouter**, **Mistral AI**, or any **Custom OpenAI-compatible** endpoint to power **Ask AI** and **AI Summarize** in the Notetaker.

4. **Universal App Insertion & Multi-Speaker Notetaker**
   - On **Android 13+**, `Inserter.kt` types directly through `AccessibilityService.InputMethod` (`commitText`), reading only the characters immediately around the cursor to get spacing and capitalization right.
   - On **Android 11–12** or fields without an input connection, it falls back to `ACTION_SET_TEXT` / clipboard paste.
   - Inside the app, **AI Notetaker** (`notetaker.dart`) records multi-speaker meetings, separates your speech from other participants, supports tap-to-correct speaker names, extracts action items, and answers questions via **Ask AI**.

---

## OS Support Matrix

| Platform | Minimum Version | Architecture | Artifact | Key Capabilities |
| :--- | :--- | :--- | :--- | :--- |
| **Android** | Android 11+ (API 30+) | `arm64-v8a` | `wispr-flow-arm64-release.apk` | Floating keyboard mic overlay in every app, offline TinyASR + Silero VAD (75+ languages), AI Notetaker, Scratchpad, Snippets, Dictionary, Tone Styles, BYOK AI |
| **iPhone / iOS** | iOS 13+ | `arm64` | `wispr-flow-ios-unsigned.ipa` | Native Swift Runner (`AppDelegate.swift`), `AVAudioEngine` + `SFSpeechRecognizer`, full 5-tab Glassmorphism UI, Scratchpad, Snippets, Dictionary, Tone Styles, AI Notetaker, BYOK AI |

> [!TIP]
> **Multi-Speaker AI Notetaker:** Tap participant chips (**`You`**, **`Rahul`**, **`Aman`**, **`Priya`**, or **`+ Speaker`**) during a meeting to label speakers live, or tap any speaker badge afterward for **Speaker Correction**, **AI Summary**, **Action Items**, and **Ask AI**.

---

## Complete Feature Breakdown

- **5-Tab Glassmorphism UI (`Home`, `Dictionary`, `Snippets`, `Style`, `Scratchpad`):** Frosted `BackdropFilter` blur surfaces, ambient gradients, and a floating pill bottom navigation bar.
- **Home & Live WPM Stats:** Quick-enable toggle, WPM & dictation counter carousel, interactive **Try it** box, and searchable **Today** history with one-tap copy.
- **Personal Dictionary:** Add custom names, company jargon, and technical terms so the speech recognizer prioritizes them.
- **Voice Snippets:** Create `trigger → expansion` shortcuts for emails, links, prompts, and boilerplate text.
- **Tone / Styles:** Choose **Formal**, **Casual**, **Very Casual**, or **Excited** formatting with live message previews.
- **Voice Scratchpad:** Capture quick voice notes with an editable title and live transcription editor.
- **Multi-Speaker AI Notetaker:**
  - Live meeting transcription with participant chips (`You`, `Rahul`, `Aman`, `Priya`, or `+ Speaker`).
  - Tap any speaker badge in the transcript to reassign or correct the speaker.
  - Automatic meeting summary & interactive action-item checklist.
  - **Ask AI** Q&A tab (runs on-device offline by default, or uses your chosen cloud AI provider).
- **7-Slide Visual Tour:** Interactive showcase (`ShowcaseScreen`) demonstrating real-world workflows across ChatGPT, WhatsApp, Notes, Gmail, Languages, and AI formatting.

---

## Tech Stack

| Layer | Technology | Role |
| :--- | :--- | :--- |
| **UI & App** | ![Flutter](https://img.shields.io/badge/-Flutter-02569B?style=flat-square&logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/-Dart-0175C2?style=flat-square&logo=dart&logoColor=white) | 5-tab Glassmorphism UI (`Home`, `Dictionary`, `Snippets`, `Style`, `Scratchpad`), `AI Notetaker`, `AiClient`, and `Showcase` |
| **Android Services** | ![Kotlin](https://img.shields.io/badge/-Kotlin-7F52FF?style=flat-square&logo=kotlin&logoColor=white) ![Android](https://img.shields.io/badge/-Android%20SDK-3DDC84?style=flat-square&logo=android&logoColor=white) | Accessibility floating mic overlay (`KeylessService`), `Inserter`, `MeetingRecorder`, `Polish`, and local JSON storage |
| **iOS Runner** | ![Swift](https://img.shields.io/badge/-Swift-F05138?style=flat-square&logo=swift&logoColor=white) ![iOS](https://img.shields.io/badge/-iOS%20SDK-000000?style=flat-square&logo=apple&logoColor=white) | `AppDelegate.swift` bridging `AVAudioEngine`, `SFSpeechRecognizer`, and `UserDefaults` |
| **Speech Engine** | ![Rust](https://img.shields.io/badge/-Rust-000000?style=flat-square&logo=rust&logoColor=white) | Offline ASR (`TinyASR`), voice activity detection (`Silero VAD`), and language ID (`tinylid`) via JNI |
| **Build & CI/CD** | ![Gradle](https://img.shields.io/badge/-Gradle-02303A?style=flat-square&logo=gradle&logoColor=white) ![GitHub Actions](https://img.shields.io/badge/-GitHub%20Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white) | Automated signed ARM64 Android APK & unsigned iOS IPA builds on GitHub Releases |

---

## Project Structure

```text
Wispr-Flow/
├── lib/
│   ├── main.dart                  # App entry point & theme wiring
│   ├── theme.dart                 # GlassBackdrop, GlassSurface, Panel & light/dark themes
│   ├── device.dart                # MethodChannel/EventChannel state bridge (Prefs, Meetings, Snippets, Notes)
│   ├── ai_client.dart             # Multi-provider BYOK AI client (Gemini, ChatGPT, Claude, Groq, OpenRouter, Mistral, Custom)
│   └── screens/
│       ├── setup.dart             # Glassmorphic permission onboarding
│       ├── home.dart              # 5-tab floating pill shell, WPM carousel, drawer & Today history
│       ├── words.dart             # Personal Dictionary tab & management
│       ├── snippets.dart          # Voice Snippets tab & Add Snippet modal
│       ├── style.dart             # Tone / Style selector (Formal, Casual, Very Casual, Excited)
│       ├── scratchpad.dart        # Quick voice notes & live note editor
│       ├── notetaker.dart         # Multi-speaker AI Notetaker (Transcript, Summary, Action Items, Ask AI)
│       ├── ai_settings.dart       # AI Provider & API Key configuration screen
│       ├── languages.dart         # 75+ offline language pack downloader
│       ├── settings.dart          # Speech, AI, Mic button & Privacy settings
│       └── showcase.dart          # 7-slide visual tour
├── android/                       # Kotlin AccessibilityService, AudioRecorder, Polish, Meetings & Gradle config
├── ios/                           # Swift Runner (AppDelegate.swift, Info.plist, AppIcon.appiconset)
├── native/                        # Rust TinyASR + Silero VAD JNI engine
├── docs/                          # Architecture diagram & UI screenshots
└── .github/workflows/release.yml  # Automated Android APK & iOS IPA release pipeline
```

---

## Design Screens

| Setup | Home | Dictionary | Snippets | Add Snippet |
| :---: | :---: | :---: | :---: | :---: |
| ![Setup](docs/screens/setup.png) | ![Home](docs/screens/home.png) | ![Dictionary](docs/screens/dictionary.png) | ![Snippets](docs/screens/snippets.png) | ![Add Snippet](docs/screens/add_snippet.png) |

| Style | Scratchpad | Note Editor | Settings |
| :---: | :---: | :---: | :---: |
| ![Style](docs/screens/style.png) | ![Scratchpad](docs/screens/scratchpad.png) | ![Note Editor](docs/screens/note_editor.png) | ![Settings](docs/screens/settings.png) |

---

## Install

### **Android (`11+` / 64-bit ARM64)**
1. **Download `wispr-flow-arm64-release.apk`** from the [**latest release**](https://github.com/Murlikumar99/Wispr-Flow/releases/latest) and install it.
2. Open **Wispr Flow**, tap **Allow** on **Microphone**, and **Enable** **Wispr Flow** under **Android Accessibility settings**.
3. Open **any app**, tap any text field, and tap the **floating mic button** above your keyboard.

> **Restricted setting on Android 13+:** If Accessibility is greyed out after sideloading, tap **"Can't switch it on? Allow restricted settings →"** in Setup, tap the **three-dot menu (⋮)** in App Info, choose **Allow restricted settings**, then **enable Accessibility**.

### **iPhone / iOS**
1. **Download `wispr-flow-ios-unsigned.ipa`** from the [**latest release**](https://github.com/Murlikumar99/Wispr-Flow/releases/latest).
2. **Sign and install** it with **Xcode**, **AltStore**, or **Sideloadly**, then grant **Microphone** & **Speech Recognition** permissions when prompted.

---

## Build from Source

### Using Docker (Local Android APK)
```bash
tool/build                          # Outputs dist/keyless.apk (arm64-v8a)
tool/build --x86                    # Includes x86_64 for emulators
adb install -r dist/keyless.apk
```

### Automated Cloud Builds (GitHub Actions)
Every `v*` tag push runs [.github/workflows/release.yml](.github/workflows/release.yml), building both `wispr-flow-arm64-release.apk` (on `ubuntu-latest`) and `wispr-flow-ios-unsigned.ipa` (on `macos-latest`) and publishing them to GitHub Releases.

---

## Tests

```bash
tool/dev flutter test                                                  # Flutter widget & flow tests
tool/dev bash -c 'cd android && ./gradlew :app:testDebugUnitTest'    # Kotlin Polish & text clean-up tests
cd native && cargo test --release                                      # Rust speech engine tests
```

---

## Privacy & Security

- **Offline Speech by Default:** Your audio and transcripts stay on your device (`allowBackup="false"`, `usesCleartextTraffic="false"`).
- **Minimal Permissions:** Only `RECORD_AUDIO`, `VIBRATE`, and `INTERNET` (solely for optional language-pack downloads or your own BYOK AI API calls).
- **Password & Sensitive Field Protection:** The Accessibility overlay automatically hides on password, numeric, phone, date, and lock-screen fields.

---

## Deep-Dive Code Walkthrough

This section explains how each module in the repository works under the hood.

### 1. Flutter UI & State Bridge (`lib/`)

- **`lib/main.dart`**
  - Initializes `Device()..start()`, registers open-source font/model licenses (`Instrument Sans`, `TinyASR`, `Silero VAD`), and observes `AppLifecycleState.resumed` so permissions changed in Android/iOS Settings are immediately reflected when returning to the app.
  - Routes between `SetupScreen` (`setupDone: false`) and `HomeScreen` (`setupDone: true`).

- **`lib/theme.dart`**
  - Defines light and dark `ColorScheme`s (`InstrumentSans` variable font) plus two core Glassmorphism widgets:
    - `GlassBackdrop`: Renders a multi-stop ambient gradient (soft lavender/mint/cream in light mode; obsidian/indigo/teal in dark mode).
    - `GlassSurface`: Wraps children in `ClipRRect` + `BackdropFilter(ImageFilter.blur(sigmaX, sigmaY))` with translucent fill, luminous `1.1px` border, and soft elevation shadow.
    - `Panel`: Uses `GlassSurface` as the shared card container across Setup, Settings, Dictionary, Snippets, Languages, and Notetaker.

- **`lib/device.dart`**
  - `Device` extends `ChangeNotifier` and bridges Flutter to Android/iOS over `MethodChannel('keyless')` and `EventChannel('keyless/events')`.
  - Reactive event stream listens for `settings`, `history`, `packs`, `service`, `meetings`, and live meeting events (`meetingPreview`, `meetingLevel`, `meetingSegment`, `meetingStopped`).
  - Data models: `Status`, `Prefs` (including `style`, `smartFormatting`, `snippets`, `notes`, `aiProvider`, `aiApiKey`, `aiModel`, `aiBaseUrl`), `Dictation`, `Pack`, `Language`, `Snippet`, `ScratchNote`, `Meeting`, `MeetingSegment`, and `ActionItem`.

- **`lib/ai_client.dart`**
  - Zero-dependency HTTP client (`dart:io` `HttpClient` + `dart:convert`) supporting 8 modes (`offline`, `gemini`, `openai`, `claude`, `groq`, `openrouter`, `mistral`, `custom`).
  - Routes requests to:
    - **Google Gemini:** `POST /v1beta/models/{model}:generateContent?key=...`
    - **Anthropic Claude:** `POST /v1/messages` with `x-api-key` and `anthropic-version: 2023-06-01`
    - **OpenAI / Groq / OpenRouter / Mistral / Custom:** `POST /chat/completions` with `Authorization: Bearer ...`

- **`lib/screens/`**
  - `setup.dart`: Frosted-glass onboarding with compact horizontal permission rows (`Microphone`, `Accessibility`, `Background access`) and a restricted-settings helper modal for sideloaded Android APKs.
  - `home.dart`: 5-tab floating frosted-pill navigation bar (`Home`, `Dictionary`, `Snippets`, `Style`, `Scratchpad`), `Wispr Flow` header with quick-enable switch, slide-out `Drawer`, WPM/stats carousel, **Try it** box, and **Today** history.
  - `words.dart`: `DictionaryTab` + `WordsScreen` for managing up to 64 custom names/terms (`device.set('words', ...)`).
  - `snippets.dart`: `SnippetsTab` + `_AddSnippetSheet` for `trigger → expansion` voice shortcuts (`device.set('snippets', ...)`).
  - `style.dart`: `StyleTab` for choosing **Formal**, **Casual**, **Very Casual**, or **Excited** output formatting (`device.set('style', ...)`).
  - `scratchpad.dart`: `ScratchpadTab` + `_NoteEditorScreen` with live voice-to-note dictation via `startMeeting()` / `meetingEvents`.
  - `notetaker.dart`:
    - `NotetakerScreen`: Searchable meeting history + **Sample** 4-person meeting loader.
    - `_LiveMeetingScreen`: Live audio-level meter, participant switcher chips (`You`, `Rahul`, `Aman`, `Priya`, `+ Speaker`), and pause-based turn capture.
    - `MeetingDetailScreen`: 3-tab detail view (**Transcript** with tap-to-correct speaker modal, **Summary** with interactive action-item checkboxes + **AI Summarize**, and **Ask AI** powered by `AiClient` with automatic fallback to on-device `_MeetingAnalyzer`).
  - `ai_settings.dart` & `settings.dart`: Provider picker, obscured API key input, model/base-URL overrides, and **Test & Save** verification.
  - `showcase.dart`: 7-slide swipeable product tour (`PageView`).

---

### 2. Android Native & Accessibility Layer (`android/app/src/main/kotlin/dev/keyless/app/`)

- **`KeylessApp.kt` & `MainActivity.kt`**
  - `KeylessApp.onCreate()` initializes `Settings`, `History`, `Meetings`, `Packs`, and `Speech`.
  - `MainActivity` exposes all `MethodChannel("keyless")` calls and forwards `Bus` events to `EventChannel("keyless/events")`.

- **`bubble/KeylessService.kt`**
  - Extends `AccessibilityService` (`flagDefault|flagRetrieveInteractiveWindows|flagInputMethodEditor`).
  - `keyboardTop()` inspects `windows` for `TYPE_INPUT_METHOD` to position the floating mic button right above the active keyboard.
  - `mayType()` + `Fields.takesProse()` ensure the button never appears over passwords, numbers, phone numbers, dates, or on a locked screen.
  - `onStart()` → `Recorder` streams 16 kHz audio to `Speech.begin(t)` / `Speech.feed(t, ...)`; `onDone()` runs `Polish.clean(...)` followed by `Polish.applyStyleAndSnippets(...)`, saves to `History`, and passes text to `Inserter`.

- **`bubble/Inserter.kt`**
  - **Android 13+ (API 33+):** Uses `AccessibilityService.InputMethod.currentInputConnection` (`getSurroundingText` + `commitText`) on a background executor.
  - **Android 11–12 fallback:** Uses `findFocus(FOCUS_INPUT)` with `ACTION_SET_TEXT` + `ACTION_SET_SELECTION`, or copies with `ClipDescription.EXTRA_IS_SENSITIVE` and triggers `ACTION_PASTE`.

- **`speech/Speech.kt`, `speech/MeetingRecorder.kt` & `speech/Polish.kt`**
  - `Speech.kt` pins a dedicated `keyless-speech` worker thread, loads `Silero VAD`, `tinylid` (after 4–8s of audio when multiple languages are active), and `TinyASR`.
  - `MeetingRecorder.kt` captures in-app audio for meetings/notes and automatically flushes segments after ~1.8s of silence so speaker turns stay separated.
  - `Polish.kt` handles filler removal (`um`, `uh`, `erm`), duplicate-word cleanup (`the the`), self-correction cleanup (`friday actually monday`), snippet trigger expansion, and tone formatting.

- **`data/Settings.kt`, `data/History.kt`, `data/Meetings.kt` & `data/Bus.kt`**
  - `Settings` stores preferences, snippets, notes, and AI API credentials in `SharedPreferences`.
  - `History` and `Meetings` persist JSON arrays in `filesDir`, broadcasting updates over `Bus`.

---

### 3. iOS Swift Runner (`ios/Runner/`)

- **`AppDelegate.swift`**
  - Implements the same `keyless` MethodChannel and `keyless/events` EventChannel contract for iPhone.
  - Uses `AVAudioEngine` + `SFSpeechAudioBufferRecognitionRequest` + `SFSpeechRecognizer` for live partial transcription and audio-level metering in Scratchpad and AI Notetaker, and `UserDefaults` for settings, history, snippets, notes, and meetings.

---

### 4. Rust Native Engine (`native/engine/`)

- Compiled to `libkeyless_engine.so` (`aarch64-linux-android` with 16 KB page alignment `-Wl,-z,max-page-size=16384` for Android 15+ compatibility).
- Wraps `TinyASR` + `Silero VAD` + `tinylid` behind JNI entry points called from `Native.kt`.

---

## Licence

Released under the [MIT licence](LICENSE). Includes TinyASR and its models (Apache-2.0), Silero VAD (MIT), and Instrument Sans (SIL OFL 1.1).
