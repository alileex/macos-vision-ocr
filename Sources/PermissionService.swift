import AppKit
import CoreGraphics

final class PermissionService {
    var hasScreenRecordingPermission: Bool {
        CGPreflightScreenCaptureAccess()
    }

    func requestScreenRecordingPermission() {
        CGRequestScreenCaptureAccess()
    }

    func openScreenRecordingSettings() {
        openSettings(path: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")
    }

    func openAccessibilitySettings() {
        openSettings(path: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
    }

    private func openSettings(path: String) {
        guard let url = URL(string: path) else { return }
        NSWorkspace.shared.open(url)
    }
}
