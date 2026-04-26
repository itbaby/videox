import SwiftUI
import AVFoundation

struct TimelineView: View {
    @EnvironmentObject private var viewModel: EditorViewModel
    @State private var scrollOffset: CGFloat = 0

    let pixelsPerSecond: CGFloat = 80

    var body: some View {
        VStack(spacing: 0) {
            // Ruler
            TimelineRuler(
                totalDuration: viewModel.totalDuration,
                pixelsPerSecond: pixelsPerSecond,
                playheadPosition: viewModel.playback.playheadPosition,
                onSeek: { time in viewModel.seek(to: time) }
            )

            Divider()

            // Tracks
            ScrollView([.horizontal]) {
                VStack(spacing: 2) {
                    ForEach(viewModel.tracks) { track in
                        TimelineTrackView(
                            track: track,
                            pixelsPerSecond: pixelsPerSecond,
                            selectedClipId: viewModel.selectedClipId,
                            onSelectClip: { id in viewModel.selectedClipId = id },
                            onMoveClip: { id, newStart in viewModel.moveClip(id, to: newStart) },
                            onRemoveClip: { id in viewModel.removeClip(id) },
                            onTrimClip: { id, start, end in viewModel.trimClip(id, trimStart: start, trimEnd: end) },
                            onDragActive: { active in
                                if active {
                                    viewModel.isDraggingClip = true
                                } else {
                                    viewModel.endDrag()
                                }
                            }
                        )
                    }
                }
                .frame(minWidth: CGFloat(viewModel.totalDuration.seconds) * pixelsPerSecond + 200)
            }

            Divider()

            // Toolbar
            HStack(spacing: 12) {
                Button(action: { viewModel.splitClip(at: viewModel.playback.playheadPosition) }) {
                    Label("Split", systemImage: "scissors")
                        .font(.caption)
                }
                .controlSize(.small)
                .help("Split at playhead")

                Button(action: {
                    if let id = viewModel.selectedClipId {
                        viewModel.removeClip(id)
                    }
                }) {
                    Label("Delete", systemImage: "trash")
                        .font(.caption)
                }
                .controlSize(.small)
                .help("Delete selected clip")

                Spacer()

                Text("Zoom: \(Int(pixelsPerSecond))px/s")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(nsColor: .controlBackgroundColor))
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

// MARK: - Ruler

struct TimelineRuler: View {
    let totalDuration: CMTime
    let pixelsPerSecond: CGFloat
    let playheadPosition: CMTime
    let onSeek: (CMTime) -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Tick marks and labels
                Canvas { context, size in
                    let totalSec = max(totalDuration.seconds, 10)
                    for sec in stride(from: 0, through: totalSec + 5, by: 1) {
                        let x = CGFloat(sec) * pixelsPerSecond
                        if x > size.width + 50 { break }

                        // Major tick every 5 seconds
                        if sec.truncatingRemainder(dividingBy: 5) == 0 {
                            context.stroke(
                                Path { p in
                                    p.move(to: CGPoint(x: x, y: size.height - 12))
                                    p.addLine(to: CGPoint(x: x, y: size.height))
                                },
                                with: .color(.secondary.opacity(0.5)),
                                lineWidth: 1
                            )
                            let label = Text("\(Int(sec))s")
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(.tertiary)
                            context.draw(label, at: CGPoint(x: x, y: size.height - 18))
                        } else {
                            context.stroke(
                                Path { p in
                                    p.move(to: CGPoint(x: x, y: size.height - 6))
                                    p.addLine(to: CGPoint(x: x, y: size.height))
                                },
                                with: .color(Color.gray.opacity(0.3)),
                                lineWidth: 0.5
                            )
                        }
                    }
                }

                // Playhead
                Rectangle()
                    .fill(Color.red)
                    .frame(width: 2)
                    .offset(x: CGFloat(playheadPosition.seconds) * pixelsPerSecond - 1)
            }
        }
        .frame(height: 28)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let seconds = Double(value.location.x / pixelsPerSecond)
                    let time = CMTime(seconds: max(0, seconds), preferredTimescale: 600)
                    onSeek(time)
                }
        )
    }
}
