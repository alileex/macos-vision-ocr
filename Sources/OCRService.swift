import CoreGraphics
import Foundation
import Vision

final class OCRService {
    func supportedLanguages() -> [String] {
        if #available(macOS 13, *) {
            let request = VNRecognizeTextRequest()
            return (try? request.supportedRecognitionLanguages()) ?? fallbackLanguages
        }

        return fallbackLanguages
    }

    func recognizeText(in image: CGImage, options: OCRRecognitionOptions) throws -> OCRRecognitionResult {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = options.recognitionLevel
        request.usesLanguageCorrection = options.usesLanguageCorrection
        request.recognitionLanguages = options.recognitionLanguages.isEmpty ? supportedLanguages() : options.recognitionLanguages
        request.minimumTextHeight = 0.01
        request.revision = revision

        do {
            try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
        } catch {
            throw OCRError.recognitionFailed(error.localizedDescription)
        }

        let observations = request.results ?? []
        let recognized = observations.compactMap { observation -> (String, OCRObservation)? in
            guard let candidate = observation.topCandidates(1).first else { return nil }

            return (
                candidate.string,
                OCRObservation(
                    text: candidate.string,
                    confidence: observation.confidence,
                    quad: OCRQuad(
                        topLeft: normalize(observation.topLeft),
                        topRight: normalize(observation.topRight),
                        bottomRight: normalize(observation.bottomRight),
                        bottomLeft: normalize(observation.bottomLeft)
                    )
                )
            )
        }

        let text = recognized.map(\.0).joined(separator: "\n")
        guard text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            throw OCRError.noTextFound
        }

        return OCRRecognitionResult(text: text, observations: recognized.map(\.1))
    }

    private var fallbackLanguages: [String] {
        ["zh-Hans", "zh-Hant", "en-US", "ja-JP"]
    }

    private var revision: Int {
        if #available(macOS 13, *) {
            return VNRecognizeTextRequestRevision3
        }

        if #available(macOS 11, *) {
            return VNRecognizeTextRequestRevision2
        }

        return VNRecognizeTextRequestRevision1
    }

    private func normalize(_ point: CGPoint) -> CGPoint {
        CGPoint(x: clamp(point.x), y: clamp(1 - point.y))
    }

    private func clamp(_ value: CGFloat) -> CGFloat {
        max(0, min(1, value))
    }
}
