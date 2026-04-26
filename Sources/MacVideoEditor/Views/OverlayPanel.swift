import SwiftUI

struct OverlayPanel: View {
    @EnvironmentObject private var viewModel: EditorViewModel
    @State private var overlayText: String = ""
    @State private var textColor: Color = .white
    @State private var fontSize: CGFloat = 36

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Overlays")
                .font(.headline)

            // Text overlay section
            GroupBox("Text Overlay") {
                VStack(spacing: 8) {
                    TextField("Enter text...", text: $overlayText)
                        .textFieldStyle(.roundedBorder)

                    HStack {
                        Text("Color:")
                            .font(.caption)
                        ColorPicker("", selection: $textColor, supportsOpacity: false)
                            .labelsHidden()
                            .frame(width: 30, height: 20)

                        Text("Size:")
                            .font(.caption)
                        Slider(value: $fontSize, in: 12...72) {
                            Text("\(Int(fontSize))pt")
                                .font(.caption)
                                .frame(width: 40)
                        }
                    }

                    Button("Add Text Overlay") {
                        let hex = colorToHex(textColor)
                        viewModel.addTextOverlay(text: overlayText, color: hex, fontSize: fontSize)
                        overlayText = ""
                    }
                    .disabled(overlayText.isEmpty)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
            }

            // Image overlay section
            GroupBox("Image Overlay") {
                Button("Add Image as Overlay") {
                    let panel = NSOpenPanel()
                    panel.allowedContentTypes = [.image]
                    panel.canChooseFiles = true
                    panel.canChooseDirectories = false

                    if panel.runModal() == .OK, let url = panel.url {
                        viewModel.addImageOverlay(url: url)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            // Current overlay clips
            if let overlayTrack = viewModel.overlayTrack, !overlayTrack.clips.isEmpty {
                GroupBox("Active Overlays") {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(overlayTrack.clips) { clip in
                            HStack {
                                Image(systemName: clip.type == .text ? "textformat" : "photo")
                                    .font(.caption)
                                Text(clip.content ?? clip.url.lastPathComponent)
                                    .font(.caption)
                                    .lineLimit(1)
                                Spacer()
                                Button(action: { viewModel.removeClip(clip.id) }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func colorToHex(_ color: Color) -> String {
        let nsColor = NSColor(color)
        guard let rgbColor = nsColor.usingColorSpace(.sRGB) else { return "#FFFFFF" }
        let r = Int(rgbColor.redComponent * 255)
        let g = Int(rgbColor.greenComponent * 255)
        let b = Int(rgbColor.blueComponent * 255)
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
