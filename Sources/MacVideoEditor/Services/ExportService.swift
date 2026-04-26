import AVFoundation
import AppKit

@MainActor
class ExportService: ObservableObject {
    @Published var progress: Double = 0
    @Published var isExporting: Bool = false
    @Published var errorMessage: String?

    private var exportSession: AVAssetExportSession?

    func export(
        composition: AVMutableComposition,
        videoComposition: AVVideoComposition?,
        outputURL: URL
    ) async {
        guard AVAssetExportSession.exportPresets(compatibleWith: composition).contains(AVAssetExportPresetHighestQuality) else {
            errorMessage = "Export preset not available"
            return
        }

        guard let session = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
            errorMessage = "Failed to create export session"
            return
        }

        self.exportSession = session
        self.isExporting = true
        self.progress = 0

        // Remove existing file
        try? FileManager.default.removeItem(at: outputURL)

        session.outputURL = outputURL
        session.outputFileType = .mp4

        if let videoComposition = videoComposition {
            session.videoComposition = videoComposition
        }

        // Poll progress on main actor
        let progressTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                self?.progress = Double(session.progress)
                try? await Task.sleep(for: .milliseconds(100))
            }
        }

        await session.export()

        progressTask.cancel()

        switch session.status {
        case .completed:
            self.progress = 1.0
            self.errorMessage = nil
        case .failed:
            self.errorMessage = session.error?.localizedDescription ?? "Export failed"
        case .cancelled:
            self.errorMessage = "Export cancelled"
        default:
            break
        }

        self.isExporting = false
    }

    func cancelExport() {
        exportSession?.cancelExport()
    }

    static func showSavePanel() async -> URL? {
        await withCheckedContinuation { continuation in
            let panel = NSSavePanel()
            panel.allowedContentTypes = [.mpeg4Movie]
            panel.nameFieldStringValue = "MacVideoEditor_Export.mp4"
            panel.canCreateDirectories = true
            panel.begin { response in
                continuation.resume(returning: response == .OK ? panel.url : nil)
            }
        }
    }
}
