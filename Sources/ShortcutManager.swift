import Foundation
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let captureScreenOCR = Self("captureScreenOCR")
}

final class ShortcutManager {
    init(captureCoordinator: CaptureCoordinator) {
        KeyboardShortcuts.onKeyUp(for: .captureScreenOCR) {
            DispatchQueue.main.async {
                captureCoordinator.startCapture()
            }
        }
    }
}
