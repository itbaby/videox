import SwiftUI
import AVFoundation

struct TimelineTrackView: View {
    let track: TimelineTrack
    let pixelsPerSecond: CGFloat
    let selectedClipId: UUID?
    let onSelectClip: (UUID) -> Void
    let onMoveClip: (UUID, CMTime) -> Void
    let onRemoveClip: (UUID) -> Void
    let onTrimClip: (UUID, CMTime?, CMTime?) -> Void
    let onDragActive: (Bool) -> Void

    var body: some View {
        HStack(spacing: 0) {
            // Track label
            VStack(spacing: 2) {
                Image(systemName: iconForTrack)
                    .font(.caption2)
                Text(track.type.rawValue)
                    .font(.system(size: 8, design: .monospaced))
            }
            .frame(width: 60)
            .foregroundStyle(.secondary)

            Divider()

            // Clips area
            ZStack(alignment: .leading) {
                // Track background
                Rectangle()
                    .fill(Color(nsColor: .textBackgroundColor).opacity(0.3))

                // Clips
                ForEach(track.clips) { clip in
                    ClipView(
                        clip: clip,
                        pixelsPerSecond: pixelsPerSecond,
                        isSelected: clip.id == selectedClipId,
                        onSelect: { onSelectClip(clip.id) },
                        onMove: { newStart in onMoveClip(clip.id, newStart) },
                        onTrimLeft: { newTrimStart in onTrimClip(clip.id, newTrimStart, nil) },
                        onTrimRight: { newTrimEnd in onTrimClip(clip.id, nil, newTrimEnd) },
                        onDragActive: onDragActive
                    )
                    .offset(x: CGFloat(clip.startTime.seconds) * pixelsPerSecond)
                }
            }
        }
        .frame(height: 50)
    }

    private var iconForTrack: String {
        switch track.type {
        case .video: return "film"
        case .audio: return "waveform"
        case .overlay: return "text.bubble"
        }
    }
}
