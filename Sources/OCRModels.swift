import CoreGraphics
import Vision

struct OCRRecognitionOptions {
    var recognitionLanguages: [String]
    var recognitionLevel: VNRequestTextRecognitionLevel
    var usesLanguageCorrection: Bool

    static func defaults(languages: [String]) -> OCRRecognitionOptions {
        OCRRecognitionOptions(
            recognitionLanguages: languages,
            recognitionLevel: .accurate,
            usesLanguageCorrection: true
        )
    }
}

struct OCRRecognitionResult {
    var text: String
    var observations: [OCRObservation]
}

struct OCRObservation {
    var text: String
    var confidence: VNConfidence
    var quad: OCRQuad
}

struct OCRQuad {
    var topLeft: CGPoint
    var topRight: CGPoint
    var bottomRight: CGPoint
    var bottomLeft: CGPoint
}

enum OCRError: Error, LocalizedError {
    case noTextFound
    case recognitionFailed(String)

    var errorDescription: String? {
        switch self {
        case .noTextFound:
            return "未识别到文本"
        case .recognitionFailed(let message):
            return message
        }
    }
}
