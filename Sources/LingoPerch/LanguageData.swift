import Combine
import SwiftUI
import Translation

/// One pair of on-device translation language data (direction is ignored; data is installed per language).
struct LanguagePair: Hashable {
    let source: String
    let target: String

    var label: String { "\(languageLabel(source)) ⇄ \(languageLabel(target))" }
}

/// Engine for on-device translation. macOS 26.4 and later have two engines with separate language data.
/// Earlier versions have only the standard engine, so this setting is ignored there.
enum AppleStrategy: String, CaseIterable, Identifiable {
    /// Standard engine. Fast. The user downloads the language data.
    case lowLatency
    /// Uses the Apple Intelligence model. Higher quality, but a translation takes a few seconds.
    case highFidelity

    var id: String { rawValue }
    var label: String {
        switch self {
        case .lowLatency: return L("Fast (standard)")
        case .highFidelity: return L("High quality (Apple Intelligence)")
        }
    }

    @available(macOS 26.4, *)
    var native: TranslationSession.Strategy {
        switch self {
        case .lowLatency: return .lowLatency
        case .highFidelity: return .highFidelity
        }
    }

    /// Whether this macOS version lets the user choose the engine.
    static var isSelectable: Bool {
        if #available(macOS 26.4, *) { return true }
        return false
    }

    /// Always specify the strategy: without it, which engine is checked depends on how the app was built.
    var availability: LanguageAvailability {
        if #available(macOS 26.4, *) { return LanguageAvailability(preferredStrategy: native) }
        return LanguageAvailability()
    }

    func configuration(source: Locale.Language?, target: Locale.Language) -> TranslationSession.Configuration {
        if #available(macOS 26.4, *) {
            return .init(source: source, target: target, preferredStrategy: native)
        }
        return .init(source: source, target: target)
    }
}

/// Language data status. Only the pair chosen in Settings is handled; no other language is downloaded.
///
/// The system download confirmation is attached to the view that owns translationTask, so it is
/// presented in the Settings window, which stays open, and not in the popup, which closes on an outside click.
@MainActor
final class LanguageData: ObservableObject {
    static let shared = LanguageData()

    @Published var statuses: [LanguagePair: LanguageAvailability.Status] = [:]

    func pairs(settings: Settings) -> [LanguagePair] {
        [LanguagePair(source: settings.secondaryLanguage, target: settings.primaryLanguage)]
    }

    func refresh(settings: Settings) async {
        let availability = settings.appleStrategy.availability
        for pair in pairs(settings: settings) {
            let status = await availability.status(
                from: Locale.Language(identifier: pair.source),
                to: Locale.Language(identifier: pair.target)
            )
            if statuses[pair] != status { statuses[pair] = status }
        }
    }
}

/// The On-Device Translation section of Settings: shows the language data status and downloads missing data.
struct LanguageDataSection: View {
    @ObservedObject var settings = Settings.shared
    @ObservedObject var data = LanguageData.shared
    @State private var configuration: TranslationSession.Configuration?
    @State private var downloading: LanguagePair?
    @State private var errorText: String?

    var body: some View {
        Section(L("On-Device Translation")) {
            if AppleStrategy.isSelectable {
                Picker(L("Engine"), selection: $settings.appleStrategy) {
                    ForEach(AppleStrategy.allCases) { Text($0.label).tag($0) }
                }
            }
            ForEach(data.pairs(settings: settings), id: \.self) { pair in
                HStack {
                    Text(L("Language data  %@", pair.label))
                    Spacer()
                    status(for: pair)
                }
            }
            if let errorText {
                Text(errorText).font(.caption).foregroundStyle(.red)
            }
            HStack {
                Text(L("Delete downloaded language data"))
                Spacer()
                Button(L("Open System Settings…")) {
                    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Localization-Settings.extension")!)
                }
            }
            Text(L("On-device translation needs language data downloaded to your Mac. Click “Download…” and macOS asks for confirmation. Each engine has its own data. While the “Fast” data is missing, LingoPerch uses “High quality” if it is installed. Language data can only be deleted in macOS: System Settings > General > Language & Region > Translation Languages."))
                .font(.caption).foregroundStyle(.secondary)
        }
        .translationTask(configuration) { session in
            do {
                try await session.prepareTranslation()
                errorText = nil
            } catch is CancellationError {
            } catch {
                errorText = L("Download failed: %@", error.localizedDescription)
            }
            downloading = nil
            await data.refresh(settings: settings)
        }
        .task(id: [settings.primaryLanguage, settings.secondaryLanguage, settings.appleStrategy.rawValue]) {
            await data.refresh(settings: settings)
        }
        // Also follow changes made in System Settings and downloads that finish in the background.
        .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in
            Task { await data.refresh(settings: settings) }
        }
    }

    @ViewBuilder private func status(for pair: LanguagePair) -> some View {
        switch data.statuses[pair] {
        case .installed:
            Label(L("Downloaded"), systemImage: "checkmark.circle.fill").foregroundStyle(.green)
        case .supported:
            if downloading == pair {
                ProgressView().controlSize(.small)
            }
            Button(L("Download…")) { download(pair) }
        case .unsupported:
            Text(L("This language pair is not supported")).foregroundStyle(.secondary)
        default:
            Text(L("Checking…")).foregroundStyle(.secondary)
        }
    }

    private func download(_ pair: LanguagePair) {
        downloading = pair
        errorText = nil
        let source = Locale.Language(identifier: pair.source)
        let target = Locale.Language(identifier: pair.target)
        let next = settings.appleStrategy.configuration(source: source, target: target)
        if configuration == next {
            // Same pair again (for example after the confirmation was dismissed). An equal value does not rerun the task, so invalidate it.
            configuration?.invalidate()
        } else {
            configuration = next
        }
    }
}
