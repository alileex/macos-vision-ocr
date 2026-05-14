# macOS OCR Background Capture

Feature Name: macos-ocr-background-capture
Updated: 2026-05-14

## Description

This feature evolves the current Swift command-line OCR tool into a pure macOS menu bar application. The application runs as an AppKit background app, registers a global shortcut through `KeyboardShortcuts`, displays a region-selection overlay, captures the selected screen area, sends the image to a Vision OCR service, and writes recognized text to `NSPasteboard`.

The existing OCR logic in `Sources/ocr.swift` should be reshaped into app services. The release artifact should be a macOS app bundle rather than a command-line binary.

## Architecture

```mermaid
graph TD
    A["Menu Bar App"] --> B["Shortcut Manager"]
    B --> C["Capture Coordinator"]
    C --> D["Selection Overlay"]
    C --> E["Screen Capture Service"]
    E --> F["OCR Service"]
    F --> G["Clipboard Service"]
    A --> H["Settings Store"]
    A --> I["Permission Service"]
    C --> I
```

The app should be split into a reusable OCR core and app-specific integrations. The OCR core owns Vision request setup and text extraction. The macOS app owns lifecycle, shortcut registration, region selection, screen capture, permission checks, pasteboard output, and user feedback.

## Components and Interfaces

### OCRCore

`OCRCore` exposes a synchronous or async API that accepts `CGImage` input and recognition options. It returns recognized plain text and optional observation metadata.

```swift
struct OCRRecognitionOptions {
    var recognitionLanguages: [String]
    var recognitionLevel: VNRequestTextRecognitionLevel
    var usesLanguageCorrection: Bool
}

struct OCRRecognitionResult {
    var text: String
    var observations: [OCRObservation]
}

protocol OCRRecognizing {
    func recognizeText(in image: CGImage, options: OCRRecognitionOptions) throws -> OCRRecognitionResult
}
```

### MenuBarApp

`MenuBarApp` owns `NSApplication` lifecycle and an `NSStatusItem`. It exposes controls for capture, shortcut settings, copy latest result, launch-at-login, permission status, and quit.

### ShortcutManager

`ShortcutManager` registers the configured global shortcut with the `KeyboardShortcuts` Swift package and dispatches capture triggers to `CaptureCoordinator`. `KeyboardShortcuts` also provides shortcut persistence and the user-facing recorder control in settings.

### CaptureCoordinator

`CaptureCoordinator` serializes the capture flow. It prevents concurrent captures, coordinates permissions, opens the overlay, calls screen capture, invokes OCR, and sends results to the clipboard.

### SelectionOverlay

`SelectionOverlay` is a borderless AppKit window displayed across visible displays. It handles mouse drag selection, Escape cancellation, and region normalization in display coordinates.

### ScreenCaptureService

`ScreenCaptureService` captures the selected region as `CGImage`. The project targets macOS 10.15 and should use `CGWindowListCreateImage` or equivalent Core Graphics APIs with Screen Recording permission requirements.

### ClipboardService

`ClipboardService` writes plain text to `NSPasteboard.general`, stores the latest successful recognition result in memory, and supports retrying copy from the menu bar.

### PermissionService

`PermissionService` checks Screen Recording and shortcut-related permissions. It provides user-facing guidance and opens the relevant System Settings pane where possible.

### SettingsStore

`SettingsStore` persists recognition languages, global shortcut configuration, launch-at-login preference, and the latest non-sensitive UI state in `UserDefaults`.

## Data Models

```swift
struct AppSettings: Codable {
    var recognitionLanguages: [String]
    var launchAtLoginEnabled: Bool
    var minimumCaptureSize: CGSize
}

struct CaptureRequest {
    var region: CGRect
    var displayID: CGDirectDisplayID
}

enum CaptureFlowState {
    case idle
    case selecting
    case recognizing
    case copied
    case failed(String)
}
```

## Correctness Properties

- The app processes one capture flow at a time.
- The clipboard is updated only after OCR returns non-empty text.
- Escape cancellation leaves the clipboard unchanged.
- Missing Screen Recording permission prevents screen capture and leaves the app resident.
- The latest recognition result is retained in memory until the app exits or a new successful OCR result replaces it.

## Error Handling

- Shortcut registration failure: show menu bar status, retain previous working shortcut, and allow user reconfiguration.
- Missing screen capture permission: show permission status and open macOS privacy settings from the menu.
- Empty or tiny selection: cancel processing and show a short notification.
- OCR failure: show a notification with a concise failure reason and preserve clipboard contents.
- Clipboard failure: keep recognized text in memory and expose a retry copy command.

## Test Strategy

- Unit test `OCRCore` with fixture images and expected non-empty text output.
- Unit test recognition-language option parsing and supported-language fallback behavior.
- Unit test `CaptureCoordinator` state transitions for success, cancellation, empty selection, OCR failure, and clipboard failure.
- Unit test `ClipboardService` with an injectable pasteboard abstraction.
- Manual test menu bar launch, shortcut registration, multi-display region selection, permission-denied behavior, launch-at-login toggling, and release app bundle startup.

## Implementation Plan

1. Convert the Swift package product from a command-line executable into an AppKit menu bar application target.
2. Reshape existing Vision OCR code from `Sources/ocr.swift` into app-level OCR service types.
3. Add `KeyboardShortcuts` as the global shortcut dependency and implement shortcut settings.
4. Implement the menu bar lifecycle, settings storage, and permission status display.
5. Implement capture flow serialization.
6. Implement selection overlay and Core Graphics screen region capture for macOS 10.15+.
7. Connect capture output to OCR recognition and clipboard writing.
8. Add launch-at-login support and release app bundle packaging instructions.

## References

[^1]: (README.md) - Existing CLI behavior and supported OCR languages
[^2]: (Sources/ocr.swift) - Existing Vision OCR implementation
