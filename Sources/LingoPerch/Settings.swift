import Combine
import Foundation

/// Settings stored in UserDefaults.
final class Settings: ObservableObject {
    static let shared = Settings()

    private let defaults = UserDefaults.standard

    /// Engine for on-device translation (only meaningful on macOS 26.4 or later).
    @Published var appleStrategy: AppleStrategy { didSet { defaults.set(appleStrategy.rawValue, forKey: "appleStrategy") } }
    /// Primary target language (BCP 47, e.g. ja).
    @Published var primaryLanguage: String { didSet { defaults.set(primaryLanguage, forKey: "primaryLanguage") } }
    /// Target language used when the source text is already in the primary language (e.g. en).
    @Published var secondaryLanguage: String { didSet { defaults.set(secondaryLanguage, forKey: "secondaryLanguage") } }

    private init() {
        appleStrategy = AppleStrategy(rawValue: defaults.string(forKey: "appleStrategy") ?? "") ?? .lowLatency
        let initial = defaultLanguages()
        primaryLanguage = defaults.string(forKey: "primaryLanguage") ?? initial.primary
        secondaryLanguage = defaults.string(forKey: "secondaryLanguage") ?? initial.secondary
    }
}

/// Language choices in the Settings window (BCP 47): the main languages supported by on-device translation.
let languageChoices: [String] = [
    "en", "ja", "zh-Hans", "zh-Hant", "ko", "fr", "de", "es", "it", "pt", "ru", "vi", "th", "id",
]

/// Returns the language name in the app's display language.
func languageLabel(_ code: String) -> String {
    Locale.current.localizedString(forIdentifier: code) ?? code
}

/// The two languages used on first launch. The target is the preferred macOS language if it is
/// among the choices. The other is English; if the target is English, the next preferred language, or Spanish.
func defaultLanguages() -> (primary: String, secondary: String) {
    let preferred: [String] = Locale.preferredLanguages.compactMap { identifier in
        let language = Locale.Language(identifier: identifier)
        guard let code = language.languageCode?.identifier else { return nil }
        if code == "zh" { return language.script?.identifier == "Hant" ? "zh-Hant" : "zh-Hans" }
        return languageChoices.contains(code) ? code : nil
    }
    let primary = preferred.first ?? "en"
    if primary != "en" { return (primary, "en") }
    return (primary, preferred.first { $0 != "en" } ?? "es")
}
