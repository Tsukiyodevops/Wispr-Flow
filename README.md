# Wispr Flow

[![India No 1](https://img.shields.io/badge/India%20%231-Made%20in%20India%20%F0%9F%87%AE%F0%9F%87%B3-FF9933?style=for-the-badge)](https://github.com/Murlikumar99/Wispr-Flow)
[![Download APK](https://img.shields.io/badge/Download-Release%20APK-138808?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Murlikumar99/Wispr-Flow/releases/latest)
[![Android](https://img.shields.io/badge/Android-11%2B%20(API%2030%2B)-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Murlikumar99/Wispr-Flow/releases)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Kotlin](https://img.shields.io/badge/Kotlin-Android%20Service-7F52FF?style=for-the-badge&logo=kotlin&logoColor=white)](https://kotlinlang.org)
[![Rust](https://img.shields.io/badge/Rust-TinyASR%20JNI-000000?style=for-the-badge&logo=rust&logoColor=white)](https://www.rust-lang.org)
[![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-APK%20CI-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/Murlikumar99/Wispr-Flow/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)

Speak instead of typing, in any Android app (`com.wispr.flowapp`). A frosted-glass mic button floats above your keyboard whenever one is open: tap it, talk, tap done, and polished text is typed where the cursor is. Everything runs offline on your phone with [TinyASR](https://github.com/dkaraush/tinyasr).

## About

**Wispr Flow** is an offline-first Android voice dictation keyboard overlay and AI Notetaker built with Flutter, Kotlin, and Rust (TinyASR + Silero VAD). It delivers fast, private speech-to-text in any app, smart repetition and self-correction cleanup, voice snippets, tone styles, a voice scratchpad, and multi-speaker meeting notes with summaries, action items, and Ask AI—wrapped in a frosted Glassmorphism UI.

`#WisprFlow` `#VoiceDictation` `#SpeechToText` `#AINotetaker` `#OfflineAI` `#Android` `#Flutter` `#Rust` `#TinyASR` `#Glassmorphism`

![Tap the mic button, talk, and the text is in the message](docs/dictation.png)

## Features

- **Private & Offline.** Your voice never leaves the phone. The internet is used only to download language packs.
- **Works in Every App.** Tap or hold the floating mic button above your keyboard, or drag it wherever you like.
- **75+ Languages.** English is built in; other packs are ~30 MB each with automatic language detection.
- **Smart Formatting.** Removes filler words (`um`, `uh`), repeated words, and mid-sentence self-corrections.
- **Personal Dictionary.** Add names, jargon, and custom terms so Wispr Flow recognises them reliably.
- **Snippets (Voice Shortcuts).** Speak a short trigger phrase to insert full pre-formatted text, links, or prompts.
- **Tone / Styles.** Switch between **Formal**, **Casual**, **Very Casual**, and **Excited** output styles.
- **Scratchpad & AI Notetaker.** Capture quick voice notes or record multi-speaker meetings with speaker labeling/correction, automatic summaries, action items, and **Ask AI** Q&A.
- **Glassmorphism UI.** Frosted blur surfaces and a 5-tab floating pill navigation bar (`Home`, `Dictionary`, `Snippets`, `Style`, `Scratchpad`).

## Tech Stack

| Layer | Technology | Role |
| :--- | :--- | :--- |
| **UI & App** | ![Flutter](https://img.shields.io/badge/-Flutter-02569B?style=flat-square&logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/-Dart-0175C2?style=flat-square&logo=dart&logoColor=white) | 5-tab Glassmorphism UI (`Home`, `Dictionary`, `Snippets`, `Style`, `Scratchpad`), `AI Notetaker`, and `Showcase` |
| **Android Services** | ![Kotlin](https://img.shields.io/badge/-Kotlin-7F52FF?style=flat-square&logo=kotlin&logoColor=white) ![Android](https://img.shields.io/badge/-Android%20SDK-3DDC84?style=flat-square&logo=android&logoColor=white) | Accessibility floating mic overlay (`KeylessService`), `MeetingRecorder`, `Polish`, and local JSON storage |
| **Speech Engine** | ![Rust](https://img.shields.io/badge/-Rust-000000?style=flat-square&logo=rust&logoColor=white) | Offline ASR (`TinyASR`), voice activity detection (`Silero VAD`), and language ID (`tinylid`) via JNI |
| **Build & CI/CD** | ![Gradle](https://img.shields.io/badge/-Gradle-02303A?style=flat-square&logo=gradle&logoColor=white) ![GitHub Actions](https://img.shields.io/badge/-GitHub%20Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white) | Automated signed ARM64 release APK builds & GitHub Releases |

## Design Screens

| Setup | Home | Dictionary | Snippets | Add Snippet |
| :---: | :---: | :---: | :---: | :---: |
| ![Setup](docs/screens/setup.png) | ![Home](docs/screens/home.png) | ![Dictionary](docs/screens/dictionary.png) | ![Snippets](docs/screens/snippets.png) | ![Add Snippet](docs/screens/add_snippet.png) |

| Style | Scratchpad | Note Editor | Settings |
| :---: | :---: | :---: | :---: |
| ![Style](docs/screens/style.png) | ![Scratchpad](docs/screens/scratchpad.png) | ![Note Editor](docs/screens/note_editor.png) | ![Settings](docs/screens/settings.png) |

## Install

For Android 11 or newer, on a 64-bit phone:

1. Download `wispr-flow-arm64-release.apk` from the [latest release](https://github.com/Murlikumar99/Wispr-Flow/releases/latest) and install it.
2. Open **Wispr Flow**, allow the microphone, and switch **Wispr Flow** on under Accessibility.
3. Open any app, tap a text box, then tap the mic button.

If Android says "Restricted setting" at step 2, open **Wispr Flow** app info, tap the three dots, choose **Allow restricted settings**, and try again.

## Build

Only Docker is needed locally, or use the [GitHub Actions release workflow](.github/workflows/release.yml):

```bash
tool/build                          # dist/keyless.apk, for phones
adb install -r dist/keyless.apk
```

## Tests

```bash
tool/dev flutter test                                                  # screens
tool/dev bash -c 'cd android && ./gradlew :app:testDebugUnitTest'    # text clean-up
cd native && cargo test --release                                      # engine
```

## Licence

Under the [MIT licence](LICENSE). Includes TinyASR and its models (Apache-2.0), Silero VAD (MIT), and Instrument Sans (SIL OFL 1.1).
