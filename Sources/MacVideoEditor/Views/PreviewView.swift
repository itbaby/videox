import SwiftUI
import AVKit
import Combine

struct PreviewView: NSViewRepresentable {
    @EnvironmentObject private var viewModel: EditorViewModel

    func makeNSView(context: Context) -> AVPlayerView {
        let playerView = AVPlayerView()
        playerView.player = viewModel.setupPlayer()
        playerView.controlsStyle = .none
        playerView.videoGravity = .resizeAspect
        return playerView
    }

    func updateNSView(_ nsView: AVPlayerView, context: Context) {
        if nsView.player !== viewModel.playback.player {
            nsView.player = viewModel.playback.player
        }
    }
}

// MARK: - Transport Controls

struct PlaybackControls: View {
    @EnvironmentObject private var viewModel: EditorViewModel

    var body: some View {
        HStack(spacing: 16) {
            Button(action: { viewModel.seek(to: .zero) }) {
                Image(systemName: "backward.end.fill")
                    .font(.title2)
            }
            .buttonStyle(.plain)

            Button(action: { viewModel.togglePlayback() }) {
                Image(systemName: viewModel.playback.isPlaying ? "pause.fill" : "play.fill")
                    .font(.title)
            }
            .buttonStyle(.plain)

            Button(action: { viewModel.seek(to: viewModel.totalDuration) }) {
                Image(systemName: "forward.end.fill")
                    .font(.title2)
            }
            .buttonStyle(.plain)

            Spacer()

            Text(viewModel.playback.playheadPosition.displayString)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.secondary)

            Text("/")
                .foregroundStyle(.tertiary)

            Text(viewModel.totalDuration.displayString)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}
