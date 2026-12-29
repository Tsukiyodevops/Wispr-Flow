# Keyless

Speak instead of typing, in any Android app. A small mic button floats above the keyboard whenever one is open: tap it,
talk, tap done, and the text is typed where the cursor is. Everything runs on the phone, with Telegram's
[TinyASR](https://github.com/dkaraush/tinyasr).

![Tap the mic button, talk, and the text is in the message](docs/dictation.png)

- **Private.** Your voice never leaves the phone. The internet is used only to download languages.
- **Works in the keyboard you already have.** Tap the button, or hold it while you talk. Drag it wherever you like.
- **75 languages.** English is built in; others are about 30 MB each. Choose several and Keyless tells them apart.
- **Knows your words.** Add names and terms it should recognise.
- **Stays away** from passwords and number fields.

## Install

For Android 11 or newer, on a 64-bit phone.

1. Download the APK from the [latest release](https://github.com/inclinedadarsh/keyless/releases/latest) and open it.
   Android asks you to allow installs from your browser the first time.
2. Open Keyless, allow the microphone, and switch Keyless on under Accessibility.
3. Open any chat, tap the text box, then the mic button.

If Android says "Restricted setting" at step 2, open Keyless's app info, tap the three dots, choose "Allow restricted
settings", and try again. Android does this to apps that don't come from a store.

## Build

Only Docker is needed. The first run builds the toolchain image (Flutter, Android SDK and NDK, Rust).

```bash
tool/build                          # dist/keyless.apk, for phones
adb install -r dist/keyless.apk
```

`tool/build --x86` also builds for the emulator. `tool/dev <command>` runs anything in the toolchain, for example
`tool/dev flutter analyze`.

The first build makes the signing key: `android/keyless.jks` and `android/key.properties`. They are not checked in. Keep
them: without them, a new build can't update an installed app.

## Tests

```bash
tool/dev flutter test                                                  # screens
tool/dev bash -c 'cd android && ./gradlew :app:testDebugUnitTest'    # text clean-up
cd native && cargo test --release                                      # engine
```

`native/engine/examples/eval.rs` measures accuracy over a list of recordings, `bench.rs` the cost on a device.

## How it works

| Part | Where |
| --- | --- |
| Notices the keyboard, runs a dictation from tap to text | `android/.../bubble/KeylessService.kt` |
| The button and the recording pill | `android/.../bubble/Bubble.kt` |
| Types into the field | `android/.../bubble/Inserter.kt` |
| Microphone, engine thread, language packs, text clean-up | `android/.../speech/` |
| TinyASR behind JNI | `native/engine/` |
| The app's screens | `lib/` |

- **One accessibility service does it all.** It sees the keyboard's window, draws the button as an accessibility overlay
  (so no "display over other apps" permission) and may use the microphone while another app is in front. It reads no
  screen content; for the field being typed in it asks for its type, and for the characters next to the cursor, to get
  spaces and capitals right.
- **Typing** goes through the same connection a keyboard uses (Android 13+). On Android 11 and 12 it sets the field's
  text. When neither works, the text goes to the clipboard and the button says so. It is in the app's history too.
- **Hidden** for passwords, numbers, phone numbers and dates, and on the lock screen.
- **Transcription** runs sentence by sentence while you talk, so little is left to do at the end. The words shown while
  you speak come from a second, rougher pass and are never what gets typed.
- **Languages:** the English pack is in the app; the rest are downloaded from a pinned Hugging Face revision and checked
  against `packs.json`. With several languages chosen, the first four seconds or so decide which one is spoken.

## Licence

Keyless is under the [MIT licence](LICENSE). It includes TinyASR and its models (Apache-2.0), Silero VAD (MIT) and
Instrument Sans (SIL OFL 1.1).
