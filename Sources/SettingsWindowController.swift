import AppKit
import KeyboardShortcuts

final class SettingsWindowController: NSWindowController {
    init(settingsStore: SettingsStore) {
        let viewController = SettingsViewController(settingsStore: settingsStore)
        let window = NSWindow(contentViewController: viewController)
        window.title = "OCR 设置"
        window.styleMask = [.titled, .closable]
        window.setContentSize(NSSize(width: 420, height: 180))
        super.init(window: window)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class SettingsViewController: NSViewController {
    private let settingsStore: SettingsStore
    private let languagesField = NSTextField()

    init(settingsStore: SettingsStore) {
        self.settingsStore = settingsStore
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 420, height: 180))

        let shortcutLabel = NSTextField(labelWithString: "截图快捷键：")
        shortcutLabel.frame = NSRect(x: 24, y: 122, width: 110, height: 24)
        view.addSubview(shortcutLabel)

        let recorder = KeyboardShortcuts.RecorderCocoa(for: .captureScreenOCR)
        recorder.frame = NSRect(x: 140, y: 116, width: 220, height: 32)
        view.addSubview(recorder)

        let languageLabel = NSTextField(labelWithString: "识别语言：")
        languageLabel.frame = NSRect(x: 24, y: 76, width: 110, height: 24)
        view.addSubview(languageLabel)

        languagesField.frame = NSRect(x: 140, y: 74, width: 240, height: 24)
        languagesField.stringValue = settingsStore.recognitionLanguages.joined(separator: ", ")
        languagesField.target = self
        languagesField.action = #selector(saveLanguages)
        view.addSubview(languagesField)

        let helpLabel = NSTextField(labelWithString: "示例：zh-Hans, zh-Hant, en-US, ja-JP")
        helpLabel.textColor = .secondaryLabelColor
        helpLabel.frame = NSRect(x: 140, y: 48, width: 260, height: 20)
        view.addSubview(helpLabel)
    }

    @objc private func saveLanguages() {
        settingsStore.recognitionLanguages = languagesField.stringValue
            .components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
    }
}
