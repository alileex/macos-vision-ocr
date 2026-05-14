import AppKit
import CoreGraphics

enum ScreenCaptureError: Error, LocalizedError {
    case invalidRegion
    case captureFailed

    var errorDescription: String? {
        switch self {
        case .invalidRegion:
            return "截图区域无效"
        case .captureFailed:
            return "屏幕截图失败"
        }
    }
}

final class ScreenCaptureService {
    func capture(region: CGRect) throws -> CGImage {
        guard region.width > 0, region.height > 0 else {
            throw ScreenCaptureError.invalidRegion
        }

        let imageRegion = convertToQuartzCoordinates(region)
        guard let image = CGWindowListCreateImage(imageRegion, .optionOnScreenOnly, kCGNullWindowID, [.bestResolution]) else {
            throw ScreenCaptureError.captureFailed
        }

        return image
    }

    private func convertToQuartzCoordinates(_ rect: CGRect) -> CGRect {
        let maxY = NSScreen.screens.map { $0.frame.maxY }.max() ?? rect.maxY
        return CGRect(x: rect.minX, y: maxY - rect.maxY, width: rect.width, height: rect.height)
    }
}
