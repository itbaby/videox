import SwiftUI
import AVFoundation
import Combine

@MainActor
class EditorViewModel: ObservableObject {
    // MARK: - Published State
    @Published var tracks: [TimelineTrack] = [
        TimelineTrack(type: .video),
        TimelineTrack(type: .audio),
        TimelineTrack(type: .overlay)
    ]
    @Published var selectedClipId: UUID?
    @Published var importedMedia: [ImportedMedia] = []
    @Published var composition: AVMutableComposition?
    @Published var videoComposition: AVVideoComposition?
    @Published var isExporting: Bool = false
    @Published var exportProgress: Double = 0
    @Published var isDraggingClip: Bool = false
    @Published var errorMessage: String?

    // MARK: - Services
    let playback = PlaybackController()
    let thumbnailGenerator = ThumbnailGenerator()
    let exportService = ExportService()
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed
    var totalDuration: CMTime {
        var maxEnd: CMTime = CMTime(seconds: 10, preferredTimescale: 600)
        for track in tracks {
            for clip in track.clips {
                if clip.endTime > maxEnd {
                    maxEnd = clip.endTime
                }
            }
        }
        return maxEnd
    }

    var selectedClip: Clip? {
        tracks.flatMap(\.clips).first { $0.id == selectedClipId }
    }

    var videoTrack: TimelineTrack? {
        tracks.first { $0.type == .video }
    }

    var overlayTrack: TimelineTrack? {
        tracks.first { $0.type == .overlay }
    }

    // MARK: - Initialization
    init() {
        setupBindings()
    }

    private func setupBindings() {
        exportService.$progress
            .assign(to: &$exportProgress)
        exportService.$isExporting
            .assign(to: &$isExporting)
    }

    // MARK: - Player (delegated to PlaybackController)
    func setupPlayer() -> AVPlayer {
        rebuildComposition()
        let player = playback.setupPlayer()
        playback.updatePlayerItem(composition: composition, videoComposition: videoComposition)
        return player
    }

    func updatePlayerItem() {
        playback.updatePlayerItem(composition: composition, videoComposition: videoComposition)
    }

    func togglePlayback() {
        playback.togglePlayback()
    }

    func seek(to time: CMTime) {
        playback.seek(to: time)
    }

    // MARK: - Media Import
    func importMedia() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.movie, .image, .audio]

        guard panel.runModal() == .OK else { return }

        for url in panel.urls {
            Task {
                await addImportedMedia(url: url)
            }
        }
    }

    func addImportedMedia(url: URL) async {
        let ext = url.pathExtension.lowercased()
        let type: MediaType
        if ["mp4", "mov", "m4v", "avi", "mkv"].contains(ext) {
            type = .video
        } else if ["mp3", "wav", "aac", "m4a", "flac"].contains(ext) {
            type = .audio
        } else if ["png", "jpg", "jpeg", "gif", "bmp", "tiff"].contains(ext) {
            type = .image
        } else {
            return
        }

        var duration: CMTime = CMTime(seconds: 5, preferredTimescale: 600) // default for images
        if type == .video || type == .audio {
            let asset = AVAsset(url: url)
            duration = (try? await asset.load(.duration)) ?? CMTime(seconds: 5, preferredTimescale: 600)
        }

        var thumbnail: NSImage?
        if type == .video {
            thumbnail = await thumbnailGenerator.singleThumbnail(for: url)
        } else if type == .image {
            thumbnail = NSImage(contentsOf: url)
        }

        let media = ImportedMedia(
            id: UUID(),
            url: url,
            type: type,
            duration: duration,
            thumbnail: thumbnail
        )
        importedMedia.append(media)
    }

    // MARK: - Clip Operations
    func addClip(from media: ImportedMedia) {
        let clip = Clip(
            url: media.url,
            type: media.type,
            startTime: totalDuration,
            duration: media.duration,
            trimStart: .zero,
            trimEnd: media.duration
        )

        switch media.type {
        case .video, .image:
            if let index = tracks.firstIndex(where: { $0.type == .video }) {
                tracks[index].clips.append(clip)
            }
        case .audio:
            if let index = tracks.firstIndex(where: { $0.type == .audio }) {
                tracks[index].clips.append(clip)
            }
        case .text:
            break
        }

        rebuildComposition()
        updatePlayerItem()
    }

    func moveClip(_ clipId: UUID, to newStartTime: CMTime) {
        for i in tracks.indices {
            for j in tracks[i].clips.indices {
                if tracks[i].clips[j].id == clipId {
                    tracks[i].clips[j].startTime = newStartTime
                    if !isDraggingClip {
                        rebuildComposition()
                        updatePlayerItem()
                    }
                    return
                }
            }
        }
    }

    func trimClip(_ clipId: UUID, trimStart: CMTime? = nil, trimEnd: CMTime? = nil) {
        for i in tracks.indices {
            for j in tracks[i].clips.indices {
                if tracks[i].clips[j].id == clipId {
                    if let ts = trimStart { tracks[i].clips[j].trimStart = ts }
                    if let te = trimEnd { tracks[i].clips[j].trimEnd = te }
                    if !isDraggingClip {
                        rebuildComposition()
                        updatePlayerItem()
                    }
                    return
                }
            }
        }
    }

    func splitClip(at time: CMTime) {
        for i in tracks.indices {
            for j in tracks[i].clips.indices {
                let clip = tracks[i].clips[j]
                let relativeTime = CMTimeSubtract(time, clip.startTime)

                guard relativeTime > clip.trimStart,
                      relativeTime < clip.trimEnd else { continue }

                // Create second half
                let secondClip = Clip(
                    url: clip.url,
                    type: clip.type,
                    startTime: time,
                    duration: clip.duration,
                    trimStart: relativeTime,
                    trimEnd: clip.trimEnd,
                    content: clip.content,
                    textColor: clip.textColor ?? "#FFFFFF",
                    fontSize: clip.fontSize,
                    overlayX: clip.overlayX,
                    overlayY: clip.overlayY
                )

                // Trim first half
                tracks[i].clips[j].trimEnd = relativeTime
                tracks[i].clips.insert(secondClip, at: j + 1)

                rebuildComposition()
                updatePlayerItem()
                return
            }
        }
    }

    func removeClip(_ clipId: UUID) {
        for i in tracks.indices {
            tracks[i].clips.removeAll { $0.id == clipId }
        }
        if selectedClipId == clipId {
            selectedClipId = nil
        }
        rebuildComposition()
        updatePlayerItem()
    }

    // Called when a drag gesture ends to flush pending composition rebuild
    func endDrag() {
        isDraggingClip = false
        rebuildComposition()
        updatePlayerItem()
    }

    // MARK: - Overlay Operations
    func addTextOverlay(text: String, color: String = "#FFFFFF", fontSize: CGFloat = 36) {
        let clip = Clip(
            url: URL(fileURLWithPath: ""),
            type: .text,
            startTime: playback.playheadPosition,
            duration: CMTime(seconds: 5, preferredTimescale: 600),
            content: text,
            textColor: color,
            fontSize: fontSize
        )

        if let index = tracks.firstIndex(where: { $0.type == .overlay }) {
            tracks[index].clips.append(clip)
        }

        rebuildComposition()
        updatePlayerItem()
    }

    func addImageOverlay(url: URL, duration: CMTime = CMTime(seconds: 5, preferredTimescale: 600)) {
        let clip = Clip(
            url: url,
            type: .image,
            startTime: playback.playheadPosition,
            duration: duration
        )

        if let index = tracks.firstIndex(where: { $0.type == .overlay }) {
            tracks[index].clips.append(clip)
        }

        rebuildComposition()
        updatePlayerItem()
    }

    // MARK: - Export
    func exportVideo() async {
        // Rebuild synchronously for export — we need the composition before proceeding
        let builder = CompositionBuilder(tracks: tracks)
        do {
            let newComposition = try await builder.build()
            self.composition = newComposition
            let renderer = OverlayRenderer(composition: newComposition, tracks: tracks)
            self.videoComposition = renderer.buildVideoComposition()
        } catch {
            self.errorMessage = "Composition build error: \(error.localizedDescription)"
            return
        }

        guard let composition = composition else { return }

        guard let outputURL = await ExportService.showSavePanel() else { return }

        await exportService.export(
            composition: composition,
            videoComposition: videoComposition,
            outputURL: outputURL
        )
    }

    // MARK: - Composition
    func rebuildComposition() {
        let builder = CompositionBuilder(tracks: tracks)
        Task {
            do {
                let newComposition = try await builder.build()
                self.composition = newComposition
                let renderer = OverlayRenderer(composition: newComposition, tracks: tracks)
                self.videoComposition = renderer.buildVideoComposition()
            } catch {
                self.errorMessage = "Composition build error: \(error.localizedDescription)"
            }
        }
    }
}

// MARK: - Imported Media
struct ImportedMedia: Identifiable {
    let id: UUID
    let url: URL
    let type: MediaType
    let duration: CMTime
    var thumbnail: NSImage?
}
