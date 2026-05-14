import Foundation
import ServiceManagement

enum LaunchAtLoginError: Error, LocalizedError {
    case helperUnavailable

    var errorDescription: String? {
        "当前构建尚未包含登录启动 Helper"
    }
}

final class LaunchAtLoginService {
    private let settingsStore: SettingsStore

    init(settingsStore: SettingsStore) {
        self.settingsStore = settingsStore
    }

    var isEnabled: Bool {
        settingsStore.launchAtLoginEnabled
    }

    func setEnabled(_ enabled: Bool) throws {
        if #available(macOS 13.0, *) {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }

            settingsStore.launchAtLoginEnabled = enabled
            return
        }

        settingsStore.launchAtLoginEnabled = enabled
        throw LaunchAtLoginError.helperUnavailable
    }
}
