import Carbon.HIToolbox
import Foundation

/// Reads the shortcut assigned to the service and recommends one that fits the current keyboard.
///
/// The app ships without a default shortcut (no NSKeyEquivalent in Info.plist). A key equivalent
/// is a character, so a default such as ⌘' is awkward on layouts where ' needs Shift (JIS, German).
/// The user assigns a shortcut that suits their keyboard in System Settings.
enum ShortcutGuide {
    /// The shortcut the user assigned (e.g. "⌃⇧⌘P"). nil when not assigned.
    ///
    /// macOS records the assignment in NSServicesStatus of the "pbs" domain. This is not a documented
    /// format, so an unreadable or unexpected value is treated as not assigned (the guide is merely shown again).
    /// The value is only read, never written.
    static func assignedShortcut() -> String? {
        let domain = "pbs" as CFString
        CFPreferencesAppSynchronize(domain)
        guard let all = CFPreferencesCopyAppValue("NSServicesStatus" as CFString, domain) as? [String: Any],
              let bundleID = Bundle.main.bundleIdentifier
        else { return nil }
        // Key format: "<bundle ID> - <service name> - <NSMessage>"
        for (name, value) in all where name.hasPrefix(bundleID + " - ") && name.hasSuffix(" - translateService") {
            guard let entry = value as? [String: Any], let raw = entry["key_equivalent"] as? String else { continue }
            return display(raw)
        }
        return nil
    }

    /// Converts a record such as "@^$p" to "⌃⇧⌘P". @ = ⌘, ^ = ⌃, ~ = ⌥, $ = ⇧.
    private static func display(_ raw: String) -> String? {
        guard let key = raw.last else { return nil }
        let modifiers = raw.dropLast()
        var result = ""
        if modifiers.contains("^") { result += "⌃" }
        if modifiers.contains("~") { result += "⌥" }
        if modifiers.contains("$") { result += "⇧" }
        if modifiers.contains("@") { result += "⌘" }
        return result + String(key).uppercased()
    }

    /// A recommended shortcut that needs only ⌘ and one key on the current layout (e.g. "⌘'").
    ///
    /// The first choice is ⌘', which rarely collides with shortcuts of common apps. On layouts where
    /// ' needs Shift, @ is used if it can be typed without Shift. If neither can, the result is nil.
    /// With the layout data shipped in macOS, JIS gives ⌘@; US, British, French, Spanish, Italian,
    /// Portuguese, Russian, Korean and the Chinese Latin layouts give ⌘'; German (including Austrian
    /// and DIN 2137) gives nil.
    ///
    /// # is not a candidate. German layouts type it without Shift, but that key is at the position of
    /// \ on a US keyboard (key code 42) and collides with 1Password autofill (⌘\ by default, a global
    /// hotkey that takes precedence over services).
    static func recommendedShortcut() -> String? {
        let unshifted = unshiftedCharacters()
        return ["'", "@"].first { unshifted.contains($0) }.map { "⌘" + $0 }
    }

    /// Characters that can be typed with only ⌘ held on the current layout.
    ///
    /// ⌘ is held because shortcuts are matched in that state. Russian layouts switch to Latin letters
    /// while ⌘ is held, and on the Brazilian layout ' is a dead key on its own.
    private static func unshiftedCharacters() -> Set<String> {
        guard let source = (TISCopyCurrentKeyboardLayoutInputSource() ?? TISCopyCurrentASCIICapableKeyboardLayoutInputSource())?.takeRetainedValue(),
              let pointer = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData)
        else { return [] }
        let data = Unmanaged<CFData>.fromOpaque(pointer).takeUnretainedValue() as Data
        var result = Set<String>()
        data.withUnsafeBytes { raw in
            guard let layout = raw.bindMemory(to: UCKeyboardLayout.self).baseAddress else { return }
            for keyCode in UInt16(0)..<51 {
                var deadKeys: UInt32 = 0
                var characters = [UniChar](repeating: 0, count: 4)
                var length = 0
                let status = UCKeyTranslate(
                    layout, keyCode, UInt16(kUCKeyActionDown), UInt32(cmdKey >> 8), UInt32(LMGetKbdType()),
                    OptionBits(kUCKeyTranslateNoDeadKeysBit), &deadKeys, characters.count, &length, &characters
                )
                if status == noErr, length > 0 {
                    result.insert(String(utf16CodeUnits: characters, count: length))
                }
            }
        }
        return result
    }
}
