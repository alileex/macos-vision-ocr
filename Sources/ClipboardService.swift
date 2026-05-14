import AppKit

enum ClipboardError: Error, LocalizedError {
    case writeFailed

    var errorDescription: String? {
        "写入剪切板失败"
    }
}

final class ClipboardService {
    private(set) var latestText: String?

    func copy(_ text: String) throws {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { throw ClipboardError.writeFailed }

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        guard pasteboard.setString(text, forType: .string) else {
            throw ClipboardError.writeFailed
        }

        latestText = text
    }

    func copyLatest() throws {
        guard let latestText else { throw ClipboardError.writeFailed }
        try copy(latestText)
    }
}
