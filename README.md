# LingoPerch

A macOS menu bar translation app. It translates text selected in other apps and shows the result in a popup near the mouse cursor.

## Features

- Translates text on your Mac using Apple's Translation framework. No sign-in is required.
- Shows a popup without dimming the screen. Press `Esc` or click outside to close it.
- Built natively in Swift with AppKit and SwiftUI. It uses no third-party libraries and runs inside the App Sandbox.

## Usage

Select text in another app and trigger translation in one of these ways:

- Press your assigned keyboard shortcut
- App menu > Services > "Translate with LingoPerch"
- Right-click > Services > "Translate with LingoPerch"

The translation appears near the mouse cursor.

Translation works between two languages selected in Settings. The source language is detected automatically. By default, the target language is your primary macOS preferred language and the other language is English. If the target language is English, the second language is the next preferred language, or Spanish if none is set.

### Keyboard Shortcut

No keyboard shortcut is assigned by default. Launching the app for the first time without a shortcut opens Settings.

1. Click the menu bar icon, choose "Settings…", and click "Open Services Settings…". You can also open System Settings > Keyboard > Keyboard Shortcuts… > Services > Text directly.
2. Under Text, double-click the right side of "Translate with LingoPerch" and press your key combination.

Settings displays your current shortcut and suggests one for your keyboard layout. It suggests `⌘'` on US and similar layouts and `⌘@` on JIS layouts. No suggestion is shown for German layouts.

If the frontmost app uses the same shortcut, that app handles it first.

### Paste and Translate

For apps that do not support macOS Services, click the menu bar icon and choose "Paste and Translate…".

Paste text into the left pane using `⌘V` or the paste button. The translation appears on the right. Editing the text on the left updates the translation automatically.

## Language Data

You must download language data to your Mac before translating.

Check download status from the menu bar icon under "Settings…" > "On-Device Translation". If a language is not downloaded, click "Download…" and follow the macOS prompt.

To remove language data, go to System Settings > General > Language & Region > Translation Languages, or click "Open System Settings…" in Settings.

In Settings, use "Engine" to switch between two on-device translation engines.

| Engine | Translation Framework Strategy | Speed on M-Series Macs | Language Data |
|---|---|---|---|
| Fast (standard), default | `TranslationSession.Strategy.lowLatency` | 0.1-0.2 s per sentence, 0.01 s per word | Downloaded manually |
| High quality (Apple Intelligence) | `.highFidelity` | 2-3 s per sentence, 0.3 s per word | Often installed when Apple Intelligence is enabled |

If language data for "Fast (standard)" is missing and data for "High quality (Apple Intelligence)" is installed, LingoPerch translates with "High quality (Apple Intelligence)".

## Display Languages

The UI switches automatically to match your macOS language setting across 11 languages:

English, Japanese, Italian, Spanish, German, French, Portuguese (Brazil), Russian, Simplified Chinese, Traditional Chinese, Korean

Translations into languages other than English have not been reviewed by native speakers.

## Requirements

- Runtime: macOS 27 or later
- Build: Xcode with the macOS 26.4 SDK or later

## Build

```sh
scripts/build-app.sh             # Build build/LingoPerch.app
scripts/build-app.sh --install   # Copy to /Applications and relaunch
scripts/build-app.sh --appstore PROFILE   # Build build/LingoPerch.pkg for the Mac App Store
```

The build script signs the app with the App Sandbox entitlements in `scripts/LingoPerch.entitlements`. It uses a Developer ID Application certificate from your keychain if one is available, and falls back to ad-hoc signing otherwise. Override the signing identity with `CODESIGN_IDENTITY` and the bundle identifier with `BUNDLE_ID`.

`--appstore` takes a Mac App Store Connect provisioning profile for the bundle identifier. It embeds the profile, signs the app with an Apple Distribution certificate, and signs the package with a 3rd Party Mac Developer Installer certificate. Set the version with `VERSION` and the build number with `BUILD_NUMBER`. The build number must increase with every upload of the same version.

If the service does not appear in the Services list immediately after installation, run:

```sh
/System/Library/CoreServices/pbs -update
```

### Testing and Logs

For development testing, pass launch arguments with `open -a LingoPerch --args`:

```sh
open -a LingoPerch --args --text "Sample text"
```

Supported arguments:

- `--text "Sample text"`: Translates the given text instead of the current selection.
- `--show-settings`: Launches with Settings open.
- `--show-paste`: Launches with the Paste and Translate window open. When combined with `--text`, inserts that text into the source field.
- `-AppleLanguages "(de)"`: Displays the UI in the specified language.

Text passed to `--text` remains in shell history and process arguments. Use dummy text when testing.

View runtime logs with:

```sh
/usr/bin/log show --last 5m --info --predicate 'subsystem == "LingoPerch"'
```

Source text and translations are not logged. Logs record only service registration status, character count, engine type, duration, and result status.

## Project Structure

| File | Role |
|---|---|
| `Sources/LingoPerch/main.swift` | Menu bar items, `translateService` handler, and Paste and Translate window |
| `PopupPanel.swift` | `NSPanel` popup, translation calls, and restoring focus to the previous app on close |
| `LanguageData.swift` | On-device translation engine types, language data status checks, and downloads |
| `ShortcutGuide.swift` | Assigned shortcut lookup and keyboard-layout-aware shortcut suggestions |
| `Settings.swift` / `SettingsView.swift` | Settings storage and Settings UI |
| `scripts/make-strings.py` | UI string translations and `.lproj` generation for each language |
| `scripts/build-app.sh` | `.app` bundle assembly, `Info.plist` generation with `NSServices`, and code signing |
| `scripts/LingoPerch.entitlements` | App Sandbox entitlements |
| `scripts/PrivacyInfo.xcprivacy` | Privacy manifest |
| `scripts/make-icon.swift` / `scripts/make-icon.sh` | Source artwork rendering and `assets/AppIcon.icns` generation |
| `assets/AppIcon.icns` / `assets/AppIcon-1024.png` | App icon assets |

## Privacy

LingoPerch makes no network connections. Its App Sandbox entitlements do not include network access. Language data downloads are handled by macOS.

See the [Privacy Policy](https://coni524.github.io/lingoperch/privacy) for details.

## Bug Reports

Report bugs on GitHub Issues.

## License

Licensed under the MIT License. See [LICENSE](LICENSE) for details.
