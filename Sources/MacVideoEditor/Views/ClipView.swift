import SwiftUI
import AVFoundation

struct ClipView: View {
    let clip: Clip
    let pixelsPerSecond: CGFloat
    let isSelected: Bool
    let onSelect: () -> Void
    let onMove: (CMTime) -> Void
    let onTrimLeft: (CMTime?) -> Void
    let onTrimRight: (CMTime?) -> Void
    let onDragActive: (Bool) -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var isDragging: Bool = false
    @State private var originalTrimStart: CMTime = .zero
    @State private var originalTrimEnd: CMTime = .zero

    private var clipWidth: CGFloat {
        CGFloat(clip.effectiveDuration.seconds) * pixelsPerSecond
    }

    var body: some View {
        ZStack(alignment: .leading) {
            // Clip body
            RoundedRectangle(cornerRadius: 4)
                .fill(clipColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
                )
                .overlay {
                    HStack(spacing: 4) {
                        Image(systemName: iconForClip)
                            .font(.system(size: 10))
                            .foregroundStyle(.white.opacity(0.8))

                        if clip.type == .text, let text = clip.content {
                            Text(text)
                                .font(.system(size: 9))
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .foregroundStyle(.white)
                        } else {
                            Text(clip.url.lastPathComponent)
                                .font(.system(size: 9))
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .foregroundStyle(.white.opacity(0.8))
                        }

                        Spacer()
                    }
                    .padding(.horizontal, 8)
                }

            // Left trim handle
            Rectangle()
                .fill(Color.white.opacity(0.6))
                .frame(width: 4)
                .contentShape(Rectangle().size(CGSize(width: 12, height: 50)))
                .gesture(
                    DragGesture(minimumDistance: 1)
                        .onChanged { value in
                            if value.translation.width == 0 {
                                originalTrimStart = clip.trimStart
                            }
                            let deltaSeconds = Double(value.translation.width / pixelsPerSecond)
                            let newTrim = CMTimeAdd(originalTrimStart, CMTime(seconds: deltaSeconds, preferredTimescale: 600))
                            if newTrim >= .zero && newTrim < clip.trimEnd {
                                onTrimLeft(newTrim)
                            }
                        }
                )

            // Right trim handle
            HStack {
                Spacer()
                Rectangle()
                    .fill(Color.white.opacity(0.6))
                    .frame(width: 4)
                    .contentShape(Rectangle().size(CGSize(width: 12, height: 50)))
                    .gesture(
                        DragGesture(minimumDistance: 1)
                            .onChanged { value in
                                if value.translation.width == 0 {
                                    originalTrimEnd = clip.trimEnd
                                }
                                let deltaSeconds = Double(value.translation.width / pixelsPerSecond)
                                let newTrim = CMTimeAdd(originalTrimEnd, CMTime(seconds: deltaSeconds, preferredTimescale: 600))
                                if newTrim > clip.trimStart && newTrim <= clip.duration {
                                    onTrimRight(newTrim)
                                }
                            }
                    )
            }
        }
        .frame(width: max(clipWidth, 20), height: 40)
        .offset(x: isDragging ? dragOffset : 0)
        .gesture(
            DragGesture(minimumDistance: 5)
                .onChanged { value in
                    if !isDragging {
                        isDragging = true
                        onDragActive(true)
                    }
                    dragOffset = value.translation.width
                }
                .onEnded { value in
                    let deltaSeconds = Double(value.translation.width / pixelsPerSecond)
                    let newStart = CMTimeAdd(clip.startTime, CMTime(seconds: deltaSeconds, preferredTimescale: 600))
                    onMove(CMTime(seconds: max(0, newStart.seconds), preferredTimescale: 600))
                    isDragging = false
                    dragOffset = 0
                    onDragActive(false)
                }
        )
        .onTapGesture { onSelect() }
    }

    private var clipColor: Color {
        switch clip.type {
        case .video: return .blue.opacity(0.7)
        case .audio: return .green.opacity(0.7)
        case .image: return .orange.opacity(0.7)
        case .text: return .purple.opacity(0.7)
        }
    }

    private var iconForClip: String {
        switch clip.type {
        case .video: return "film.fill"
        case .audio: return "waveform"
        case .image: return "photo.fill"
        case .text: return "textformat"
        }
    }
}
