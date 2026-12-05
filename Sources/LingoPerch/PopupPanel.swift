import AppKit
import Combine
import NaturalLanguage
import os
import SwiftUI
import Translation

/// State of one popup.
@MainActor
final class PopupModel: ObservableObject {
    enum Phase: Equatable { case working, done, failed(String) }

    let source: String
    /// The engine actually used. Differs from the setting when its data is missing and the other engine is used.
    @Published var appleStrategy: AppleStrategy
    /// Set when the fast engine's data is missing and the high quality engine is used; the footer then offers the download.
    @Published var fasterDataAvailable: LanguagePair?
    /// Source language. Always one of the two languages in Settings.
    let sourceCode: String
    let targetCode: String
    @Published var output = ""
    @Published var phase: Phase = .working
    @Published var copied = false
    /// Set after the language data is confirmed to be installed. translationTask starts translating when it sees this.
    @Published var appleConfiguration: TranslationSession.Configuration?
    /// Set when the language data has not been downloaded. The popup then shows a message and a button.
    @Published var missingLanguageData: LanguagePair?
    /// Called when Download… is clicked (opens the Settings window).
    var onOpenLanguageSetup: (() -> Void)?
    private var task: Task<Void, Never>?
    private let startedAt = Date()

    init(source: String, settings: Settings) {
        self.source = source
        appleStrategy = settings.appleStrategy

        // Translation is fixed to the two languages in Settings (by default English → Japanese and
        // Japanese → English). Only which of the two the source is in is detected, on device. Without
        // this constraint, short text can be misdetected as another language and trigger an unneeded download.
        let recognizer = NLLanguageRecognizer()
        recognizer.languageConstraints = [
            NLLanguage(rawValue: settings.primaryLanguage), NLLanguage(rawValue: settings.secondaryLanguage),
        ]
        recognizer.processString(source)
        let sameAsPrimary = recognizer.dominantLanguage?.rawValue == settings.primaryLanguage
        // Text that cannot be identified (symbols only, for example) is treated as the non-target language.
        sourceCode = sameAsPrimary ? settings.primaryLanguage : settings.secondaryLanguage
        targetCode = sameAsPrimary ? settings.secondaryLanguage : settings.primaryLanguage
    }

    func start() {
        task = Task { [weak self] in await self?.startApple() }
    }

    /// Checks that the language data is installed first, then lets translationTask start.
    ///
    /// Running translationTask without the data attaches the macOS download confirmation to this
    /// popup. The popup closes on an outside click, which would dismiss the confirmation too.
    /// So when the data is missing, translation does not start and the user is sent to Settings to download.
    private func startApple() async {
        let target = Locale.Language(identifier: targetCode)
        var status = await languageStatus(appleStrategy, target: target)
        let pair = LanguagePair(source: sourceCode, target: targetCode)
        // If the fast engine's data is missing but the high quality data is installed, use that (slower, but available now).
        if status == .supported, appleStrategy == .lowLatency, AppleStrategy.isSelectable,
           await languageStatus(.highFidelity, target: target) == .installed {
            appleStrategy = .highFidelity
            fasterDataAvailable = pair
            status = .installed
        }
        guard !Task.isCancelled else { return }
        switch status {
        case .supported:
            missingLanguageData = pair
            finish(.failed(L("The language data for on-device translation (%@) has not been downloaded yet.", pair.label)))
        case .unsupported:
            finish(.failed(L("On-device translation does not support this pair (%1$@ → %2$@).", languageLabel(sourceCode), languageLabel(targetCode))))
        default:
            appleConfiguration = appleStrategy.configuration(source: Locale.Language(identifier: sourceCode), target: target)
        }
    }

    private func languageStatus(_ strategy: AppleStrategy, target: Locale.Language) async -> LanguageAvailability.Status {
        await strategy.availability.status(from: Locale.Language(identifier: sourceCode), to: target)
    }

    /// Called from translationTask. On-device translation runs on the Mac.
    func runApple(_ session: TranslationSession) async {
        do {
            let response = try await session.translate(source)
            output = response.targetText
            finish(.done)
        } catch is CancellationError {
        } catch {
            finish(.failed(L("Translation failed: %@", error.localizedDescription)))
        }
    }

    private func finish(_ result: Phase) {
        phase = result
        let ms = Int(Date().timeIntervalSince(startedAt) * 1000)
        // Log only the elapsed time and the kind of result, never the text.
        // The state is a fixed string. Failure descriptions (which include framework strings) are not logged.
        let state: String
        switch result {
        case .working: state = "working"
        case .done: state = "done"
        case .failed: state = "failed"
        }
        diagnostics.info("translate finished strategy=\(self.appleStrategy.rawValue, privacy: .public) \(ms)ms phase=\(state, privacy: .public) outputLength=\(self.output.count)")
    }

    func cancel() { task?.cancel() }

    /// The engine used and the target language (e.g. "On-device translation → Japanese").
    var footer: String {
        let engine = appleStrategy == .highFidelity && AppleStrategy.isSelectable
            ? L("On-device translation (high quality)") : L("On-device translation")
        return "\(engine) → \(languageLabel(targetCode))"
    }

    func copy() {
        guard !output.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(output, forType: .string)
        copied = true
    }
}

struct PopupView: View {
    @ObservedObject var model: PopupModel
    static let width: CGFloat = 440

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(model.source.trimmingCharacters(in: .whitespacesAndNewlines))
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .truncationMode(.tail)

            Divider()

            ScrollView {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 380)
            .scrollBounceBehavior(.basedOnSize)

            HStack(spacing: 6) {
                Text(model.footer)
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
                Spacer()
                if model.phase == .working {
                    ProgressView().controlSize(.mini)
                }
                if model.fasterDataAvailable != nil {
                    Button(L("Download fast engine…")) { model.onOpenLanguageSetup?() }
                        .buttonStyle(.borderless)
                        .font(.system(size: 11))
                }
                Button(model.copied ? L("Copied") : L("Copy  ⌘C")) { model.copy() }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11))
                    .disabled(model.output.isEmpty)
            }
        }
        .padding(14)
        .frame(width: Self.width, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.separator, lineWidth: 0.5))
        .translationTask(model.appleConfiguration) { session in
            await model.runApple(session)
        }
    }

    @ViewBuilder private var content: some View {
        if case .failed(let message) = model.phase, model.missingLanguageData != nil {
            VStack(alignment: .leading, spacing: 8) {
                Text(message)
                    .font(.system(size: 13))
                    .fixedSize(horizontal: false, vertical: true)
                Button(L("Download…")) { model.onOpenLanguageSetup?() }
                    .controlSize(.small)
            }
        } else if case .failed(let message) = model.phase {
            VStack(alignment: .leading, spacing: 6) {
                if !model.output.isEmpty { translated }
                Text(message)
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
                    .textSelection(.enabled)
            }
        } else if model.output.isEmpty {
            Text(L("Translating…"))
                .font(.system(size: 14))
                .foregroundStyle(.tertiary)
        } else {
            translated
        }
    }

    private var translated: some View {
        Text(model.output)
            .font(.system(size: 14))
            .lineSpacing(3)
            .textSelection(.enabled)
            .fixedSize(horizontal: false, vertical: true)
    }

}

/// A borderless panel that can be shown without activating the app.
/// It can become the key window so that it receives Esc and ⌘C.
final class PopupPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

/// Shows, positions and closes the popup.
@MainActor
final class PopupController {
    private var panel: PopupPanel?
    private var model: PopupModel?
    private var hosting: NSHostingView<PopupView>?
    private var monitors: [Any] = []
    private var cancellable: AnyCancellable?
    private var topLeft = NSPoint.zero
    /// Opens the Settings window to download language data (set by AppDelegate).
    var onOpenSettings: (() -> Void)?
    /// The app that was frontmost before. macOS activates this app when the service is invoked,
    /// so focus is returned there when the popup closes.
    private var previousApp: NSRunningApplication?
    private var activationObserver: NSObjectProtocol?

    init() {
        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  app.processIdentifier != ProcessInfo.processInfo.processIdentifier else { return }
            MainActor.assumeIsolated { self?.previousApp = app }
        }
    }

    func show(text: String) {
        close(returnFocus: false)
        let model = PopupModel(source: text, settings: .shared)
        model.onOpenLanguageSetup = { [weak self] in
            self?.close(returnFocus: false)
            self?.onOpenSettings?()
        }
        present(model, near: NSEvent.mouseLocation)
        model.start()
    }

    /// Shows a message in place of a translation, for example when no selected text was found.
    func showMessage(_ message: String) {
        close(returnFocus: false)
        let model = PopupModel(source: "LingoPerch", settings: .shared)
        model.phase = .failed(message)
        present(model, near: NSEvent.mouseLocation)
    }

    private func present(_ model: PopupModel, near mouse: NSPoint) {
        let panel = PopupPanel(
            contentRect: NSRect(x: 0, y: 0, width: PopupView.width, height: 120),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .popUpMenu
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        panel.isReleasedWhenClosed = false

        let hosting = NSHostingView(rootView: PopupView(model: model))
        panel.contentView = hosting
        self.panel = panel
        self.model = model
        self.hosting = hosting

        // The top-left corner sits slightly below and to the right of the mouse cursor.
        topLeft = NSPoint(x: mouse.x + 12, y: mouse.y - 16)
        layout()
        panel.makeKeyAndOrderFront(nil)

        // Refit the height whenever the content changes, keeping the top-left corner fixed.
        cancellable = model.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.layout() }
        }

        // Close on a click outside the popup (a global monitor receives only events sent to other apps).
        if let outside = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown],
            handler: { [weak self] _ in Task { @MainActor in self?.close() } }
        ) { monitors.append(outside) }

        // Esc closes; ⌘C copies the translation when no text is selected.
        if let keys = NSEvent.addLocalMonitorForEvents(matching: .keyDown, handler: { [weak self] event in
            guard let self, event.window === self.panel else { return event }
            if event.keyCode == 53 {  // Esc
                self.close()
                return nil
            }
            if event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command,
               event.charactersIgnoringModifiers == "c" {
                self.model?.copy()
                return nil
            }
            return event
        }) { monitors.append(keys) }
    }

    private func layout() {
        guard let panel, let hosting else { return }
        let size = hosting.fittingSize
        var origin = NSPoint(x: topLeft.x, y: topLeft.y - size.height)
        let screen = NSScreen.screens.first { $0.frame.contains(NSPoint(x: topLeft.x - 12, y: topLeft.y + 16)) }
            ?? NSScreen.main
        if let visible = screen?.visibleFrame {
            origin.x = min(max(origin.x, visible.minX + 8), visible.maxX - size.width - 8)
            origin.y = min(max(origin.y, visible.minY + 8), visible.maxY - size.height - 8)
        }
        panel.setFrame(NSRect(origin: origin, size: size), display: true)
    }

    func close(returnFocus: Bool = true) {
        monitors.forEach { NSEvent.removeMonitor($0) }
        monitors.removeAll()
        cancellable = nil
        model?.cancel()
        model = nil
        hosting = nil
        let wasShowing = panel != nil
        panel?.orderOut(nil)
        panel = nil
        // Unless Settings or Paste and Translate is open, return focus to the previous app.
        // Otherwise the user must click that app again before typing after closing with Esc.
        if returnFocus, wasShowing, NSApp.isActive, !NSApp.windows.contains(where: { $0.isVisible && $0.styleMask.contains(.titled) }) {
            previousApp?.activate()
        }
    }
}
