import SwiftUI

struct ExportSheet: View {
    @EnvironmentObject private var viewModel: EditorViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Text("Export Video")
                .font(.title2)
                .fontWeight(.semibold)

            if viewModel.exportService.isExporting {
                VStack(spacing: 12) {
                    ProgressView(value: viewModel.exportService.progress) {
                        Text("Exporting...")
                    } currentValueLabel: {
                        Text("\(Int(viewModel.exportService.progress * 100))%")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Button("Cancel") {
                        viewModel.exportService.cancelExport()
                    }
                    .buttonStyle(.bordered)
                }
            } else if let error = viewModel.exportService.errorMessage {
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundStyle(.red)
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Close") { dismiss() }
                        .buttonStyle(.bordered)
                }
            } else if viewModel.exportService.progress >= 1.0 {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.green)
                    Text("Export Complete!")
                        .font(.headline)
                    Button("Close") { dismiss() }
                        .buttonStyle(.borderedProminent)
                }
            } else {
                Button("Start Export") {
                    Task {
                        await viewModel.exportVideo()
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 300, height: 200)
    }
}
