import SwiftUI

struct MainEditorView: View {
    @EnvironmentObject private var viewModel: EditorViewModel
    @State private var showingExport = false

    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack(spacing: 12) {
                Button(action: { viewModel.importMedia() }) {
                    Label("Import", systemImage: "square.and.arrow.down")
                }
                .controlSize(.regular)

                Divider()
                    .frame(height: 20)

                Button(action: { viewModel.splitClip(at: viewModel.playback.playheadPosition) }) {
                    Label("Split", systemImage: "scissors")
                }
                .controlSize(.regular)
                .help("Split clip at playhead position")

                Button(action: {
                    if let id = viewModel.selectedClipId {
                        viewModel.removeClip(id)
                    }
                }) {
                    Label("Delete", systemImage: "trash")
                }
                .controlSize(.regular)
                .disabled(viewModel.selectedClipId == nil)

                Spacer()

                Button(action: { viewModel.togglePlayback() }) {
                    Label(
                        viewModel.playback.isPlaying ? "Pause" : "Play",
                        systemImage: viewModel.playback.isPlaying ? "pause.fill" : "play.fill"
                    )
                }
                .controlSize(.regular)

                Divider()
                    .frame(height: 20)

                Button(action: { showingExport = true }) {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))

            Divider()

            // Main content area
            HSplitView {
                // Left sidebar
                VStack(spacing: 8) {
                    MediaLibraryView()
                    OverlayPanel()
                }
                .frame(minWidth: 220, maxWidth: 280)

                // Center - Preview
                VStack(spacing: 0) {
                    PreviewView()

                    PlaybackControls()
                        .background(Color(nsColor: .controlBackgroundColor))
                }
                .frame(minWidth: 400)
            }
            .frame(minHeight: 400)

            Divider()

            // Bottom - Timeline
            TimelineView()
                .frame(height: 200)
        }
        .sheet(isPresented: $showingExport) {
            ExportSheet()
        }
        .alert("Error", isPresented: .init(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
