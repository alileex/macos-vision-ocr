import Cocoa

@main
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarController: MenuBarController?
    private var shortcutManager: ShortcutManager?
    private var settingsWindowController: SettingsWindowController?

    private let settingsStore = SettingsStore()
    private let notificationService = NotificationService()
    private let clipboardService = ClipboardService()
    private let permissionService = PermissionService()
    private lazy var launchAtLoginService = LaunchAtLoginService(settingsStore: settingsStore)
    private let screenCaptureService = ScreenCaptureService()
    private let selectionOverlay = SelectionOverlayController()
    private let ocrService = OCRService()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let coordinator = CaptureCoordinator(
            settingsStore: settingsStore,
            permissionService: permissionService,
            selectionOverlay: selectionOverlay,
            screenCaptureService: screenCaptureService,
            ocrService: ocrService,
            clipboardService: clipboardService,
            notificationService: notificationService
        )

        let settingsWindowController = SettingsWindowController(settingsStore: settingsStore)
        self.settingsWindowController = settingsWindowController

        menuBarController = MenuBarController(
            captureCoordinator: coordinator,
            clipboardService: clipboardService,
            permissionService: permissionService,
            launchAtLoginService: launchAtLoginService,
            settingsWindowController: settingsWindowController
        )

        shortcutManager = ShortcutManager(captureCoordinator: coordinator)
    }
}
