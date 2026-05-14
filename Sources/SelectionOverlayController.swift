import AppKit

enum SelectionOverlayError: Error, LocalizedError {
    case cancelled
    case invalidSelection

    var errorDescription: String? {
        switch self {
        case .cancelled:
            return "截图已取消"
        case .invalidSelection:
            return "截图区域无效"
        }
    }
}

final class SelectionOverlayController: NSObject {
    private var window: NSWindow?
    private var completion: ((Result<CGRect, Error>) -> Void)?

    func beginSelection(completion: @escaping (Result<CGRect, Error>) -> Void) {
        self.completion = completion

        let frame = NSScreen.screens.reduce(CGRect.null) { partial, screen in
            partial.union(screen.frame)
        }

        let overlayView = SelectionOverlayView(frame: NSRect(origin: .zero, size: frame.size))
        overlayView.onComplete = { [weak self] rect in
            self?.finish(.success(rect))
        }
        overlayView.onCancel = { [weak self] in
            self?.finish(.failure(SelectionOverlayError.cancelled))
        }

        let window = NSWindow(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.level = .screenSaver
        window.backgroundColor = .clear
        window.isOpaque = false
        window.ignoresMouseEvents = false
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.contentView = overlayView
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        self.window = window
    }

    private func finish(_ result: Result<CGRect, Error>) {
        window?.orderOut(nil)
        window = nil
        completion?(result)
        completion = nil
    }
}

private final class SelectionOverlayView: NSView {
    var onComplete: ((CGRect) -> Void)?
    var onCancel: (() -> Void)?

    private var startPoint: CGPoint?
    private var currentRect: CGRect = .zero

    override var acceptsFirstResponder: Bool { true }

    override func viewDidMoveToWindow() {
        window?.makeFirstResponder(self)
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.black.withAlphaComponent(0.25).setFill()
        bounds.fill()

        if currentRect.isEmpty == false {
            NSColor.systemBlue.setStroke()
            let path = NSBezierPath(rect: currentRect)
            path.lineWidth = 2
            path.stroke()
        }
    }

    override func mouseDown(with event: NSEvent) {
        startPoint = convert(event.locationInWindow, from: nil)
        currentRect = .zero
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        guard let startPoint else { return }
        let currentPoint = convert(event.locationInWindow, from: nil)
        currentRect = CGRect(
            x: min(startPoint.x, currentPoint.x),
            y: min(startPoint.y, currentPoint.y),
            width: abs(currentPoint.x - startPoint.x),
            height: abs(currentPoint.y - startPoint.y)
        )
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        guard currentRect.width > 0, currentRect.height > 0 else {
            onCancel?()
            return
        }

        let origin = window?.frame.origin ?? .zero
        onComplete?(currentRect.offsetBy(dx: origin.x, dy: origin.y))
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 {
            onCancel?()
        }
    }
}
