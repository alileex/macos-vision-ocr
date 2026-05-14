import AppKit

enum CaptureFlowState {
    case idle
    case selecting
    case recognizing
    case copied
    case failed(String)
}

final class CaptureCoordinator {
    private let settingsStore: SettingsStore
    private let permissionService: PermissionService
    private let selectionOverlay: SelectionOverlayController
    private let screenCaptureService: ScreenCaptureService
    private let ocrService: OCRService
    private let clipboardService: ClipboardService
    private let notificationService: NotificationService

    private(set) var state: CaptureFlowState = .idle

    init(
        settingsStore: SettingsStore,
        permissionService: PermissionService,
        selectionOverlay: SelectionOverlayController,
        screenCaptureService: ScreenCaptureService,
        ocrService: OCRService,
        clipboardService: ClipboardService,
        notificationService: NotificationService
    ) {
        self.settingsStore = settingsStore
        self.permissionService = permissionService
        self.selectionOverlay = selectionOverlay
        self.screenCaptureService = screenCaptureService
        self.ocrService = ocrService
        self.clipboardService = clipboardService
        self.notificationService = notificationService
    }

    func startCapture() {
        guard case .idle = state else { return }

        guard permissionService.hasScreenRecordingPermission else {
            state = .failed("缺少屏幕录制权限")
            notificationService.show(title: "需要屏幕录制权限", body: "请在系统设置中允许本应用录制屏幕。")
            permissionService.requestScreenRecordingPermission()
            state = .idle
            return
        }

        state = .selecting
        selectionOverlay.beginSelection { [weak self] result in
            DispatchQueue.main.async {
                self?.handleSelection(result)
            }
        }
    }

    private func handleSelection(_ result: Result<CGRect, Error>) {
        switch result {
        case .success(let region):
            process(region: region)
        case .failure:
            state = .idle
        }
    }

    private func process(region: CGRect) {
        let minimumSize = settingsStore.minimumCaptureSize
        guard region.width >= minimumSize.width, region.height >= minimumSize.height else {
            state = .failed("截图区域过小")
            notificationService.show(title: "截图区域过小")
            state = .idle
            return
        }

        state = .recognizing

        do {
            let image = try screenCaptureService.capture(region: region)
            let result = try ocrService.recognizeText(
                in: image,
                options: .defaults(languages: settingsStore.recognitionLanguages)
            )
            try clipboardService.copy(result.text)
            state = .copied
            notificationService.show(title: "已复制 OCR 文本")
        } catch {
            state = .failed(error.localizedDescription)
            notificationService.show(title: "OCR 失败", body: error.localizedDescription)
        }

        state = .idle
    }
}
