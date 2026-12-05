import AppKit
import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings = Settings.shared
    /// The shortcut the user assigned in System Settings. nil when not assigned.
    @State private var shortcut = ShortcutGuide.assignedShortcut()
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    /// Adds a recommended shortcut when one fits the current keyboard layout.
    private var recommendation: String {
        let conflict = "If the frontmost app uses the same keys, that app's command runs instead, so choose a combination the apps you use don't."
        if let key = ShortcutGuide.recommendedShortcut() {
            return L("We recommend %@ for this keyboard. " + conflict, key)
        }
        return L(conflict)
    }

    var body: some View {
        Form {
            Section(L("Shortcut")) {
                HStack {
                    Text(L("Current shortcut"))
                    Spacer()
                    if let shortcut {
                        Label(shortcut, systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                    } else {
                        Label(L("Not assigned"), systemImage: "exclamationmark.circle.fill").foregroundStyle(.orange)
                    }
                }
                if shortcut == nil {
                    Text(L("Assign a shortcut to start using LingoPerch.")).bold()
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(L("Select text in another app and press your shortcut to see the translation. You assign the shortcut in the macOS Services settings."))
                    .fixedSize(horizontal: false, vertical: true)
                Text(L("In the window that opens, expand “Text”, double-click the right edge of “%@”, then press the keys you want to use.", serviceMenuTitle))
                    .font(.callout).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(recommendation)
                    .font(.callout).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Spacer()
                    Button(L("Open Services Settings…")) {
                        // ?Services opens the Keyboard Shortcuts sheet with Services selected.
                        // ?Shortcuts selects Modifier Keys.
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension?Services")!)
                    }
                }
                Text(L("Even without a shortcut, you can use the app menu > Services or right-click > Services. In apps that don't show Services, use “Paste and Translate…” from the menu bar icon."))
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Section(L("Translation")) {
                Picker(L("Translate into"), selection: $settings.primaryLanguage) {
                    ForEach(languageChoices, id: \.self) { Text(languageLabel($0)).tag($0) }
                }
                Picker(L("When the text is already in that language"), selection: $settings.secondaryLanguage) {
                    ForEach(languageChoices, id: \.self) { Text(languageLabel($0)).tag($0) }
                }
            }

            LanguageDataSection()

            Section {
                Toggle(L("Launch at login"), isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in
                        do {
                            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
                        } catch {
                            launchAtLogin = SMAppService.mainApp.status == .enabled
                        }
                    }
            }
        }
        .formStyle(.grouped)
        .frame(width: 520, height: 740)
        // Follow the shortcut assigned in System Settings.
        .onReceive(Timer.publish(every: 1.5, on: .main, in: .common).autoconnect()) { _ in
            let current = ShortcutGuide.assignedShortcut()
            if current != shortcut { shortcut = current }
        }
    }
}
