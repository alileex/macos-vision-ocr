import CoreGraphics
import Foundation

struct AppSettings {
    var recognitionLanguages: [String]
    var minimumCaptureSize: CGSize
    var launchAtLoginEnabled: Bool
}

final class SettingsStore {
    private enum Key {
        static let recognitionLanguages = "recognitionLanguages"
        static let minimumCaptureWidth = "minimumCaptureWidth"
        static let minimumCaptureHeight = "minimumCaptureHeight"
        static let launchAtLoginEnabled = "launchAtLoginEnabled"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var settings: AppSettings {
        AppSettings(
            recognitionLanguages: recognitionLanguages,
            minimumCaptureSize: minimumCaptureSize,
            launchAtLoginEnabled: launchAtLoginEnabled
        )
    }

    var recognitionLanguages: [String] {
        get {
            defaults.stringArray(forKey: Key.recognitionLanguages) ?? ["zh-Hans", "zh-Hant", "en-US", "ja-JP"]
        }
        set {
            defaults.set(newValue, forKey: Key.recognitionLanguages)
        }
    }

    var minimumCaptureSize: CGSize {
        get {
            let width = defaults.double(forKey: Key.minimumCaptureWidth)
            let height = defaults.double(forKey: Key.minimumCaptureHeight)
            return CGSize(width: width > 0 ? width : 8, height: height > 0 ? height : 8)
        }
        set {
            defaults.set(newValue.width, forKey: Key.minimumCaptureWidth)
            defaults.set(newValue.height, forKey: Key.minimumCaptureHeight)
        }
    }

    var launchAtLoginEnabled: Bool {
        get { defaults.bool(forKey: Key.launchAtLoginEnabled) }
        set { defaults.set(newValue, forKey: Key.launchAtLoginEnabled) }
    }
}
