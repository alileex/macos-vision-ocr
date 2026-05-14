import AppKit

final class MenuBarController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let captureCoordinator: CaptureCoordinator
    private let clipboardService: ClipboardService
    private let permissionService: PermissionService
    private let launchAtLoginService: LaunchAtLoginService
    private let settingsWindowController: SettingsWindowController

    init(
        captureCoordinator: CaptureCoordinator,
        clipboardService: ClipboardService,
        permissionService: PermissionService,
        launchAtLoginService: LaunchAtLoginService,
        settingsWindowController: SettingsWindowController
    ) {
        self.captureCoordinator = captureCoordinator
        self.clipboardService = clipboardService
        self.permissionService = permissionService
        self.launchAtLoginService = launchAtLoginService
        self.settingsWindowController = settingsWindowController
        super.init()
        configureStatusItem()
    }

    private func configureStatusItem() {
        statusItem.button?.title = "OCR"
        rebuildMenu()
    }

    private func rebuildMenu() {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "截图识别", action: #selector(startCapture), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "复制上次结果", action: #selector(copyLatest), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: permissionTitle, action: #selector(openScreenRecordingSettings), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "设置快捷键", action: #selector(openSettings), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: launchAtLoginTitle, action: #selector(toggleLaunchAtLogin), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q"))

        menu.items.forEach { $0.target = self }
        statusItem.menu = menu
    }

    private var permissionTitle: String {
        permissionService.hasScreenRecordingPermission ? "屏幕录制权限：已开启" : "屏幕录制权限：去开启"
    }

    private var launchAtLoginTitle: String {
        launchAtLoginService.isEnabled ? "登录时启动：已开启" : "登录时启动：已关闭"
    }

    @objc private func startCapture() {
        captureCoordinator.startCapture()
    }

    @objc private func copyLatest() {
        try? clipboardService.copyLatest()
    }

    @objc private func openScreenRecordingSettings() {
        permissionService.openScreenRecordingSettings()
    }

    @objc private func openSettings() {
        settingsWindowController.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            try launchAtLoginService.setEnabled(!launchAtLoginService.isEnabled)
        } catch {
            NSAlert(error: error).runModal()
        }
        rebuildMenu()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
