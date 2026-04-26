# VideoX

<p align="center">
  <img src="https://img.shields.io/badge/Swift-6.0-orange.svg" alt="Swift">
  <img src="https://img.shields.io/badge/macOS-14+-blue.svg" alt="macOS">
  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">
  <img src="https://img.shields.io/github/actions/workflow/status/itbaby/videox/ci.yml?branch=main&label=CI" alt="CI">
  <img src="https://img.shields.io/github/v/release/itbaby/videox" alt="Release">
</p>

> A modern, native macOS video editor built with Swift and SwiftUI, featuring a professional timeline, real-time preview, and seamless export capabilities.

## ✨ Features

### Core Editing
- **Multi-track Timeline** — Intuitive drag-and-drop timeline with multiple video and audio tracks
- **Real-time Preview** — Smooth playback with accurate scrubbing and frame-accurate preview
- **Media Library** — Browse and organize your media assets with thumbnail previews

### Video Effects
- **Overlay System** — Add text, images, and graphics overlays with precise positioning
- **Custom Renderers** — GPU-accelerated overlay rendering for smooth performance
- **Thumbnail Generation** — Automatic thumbnail generation for media assets

### Export
- **Multiple Formats** — Export to popular video formats with customizable settings
- **Quality Presets** — Quick export with optimized quality settings
- **Progress Tracking** — Real-time export progress with cancellation support

## 🛠 Requirements

- macOS 14.0 (Sonoma) or later
- Xcode 15.0 or later
- Swift 6.0

## 📦 Installation

### From Source

```bash
# Clone the repository
git clone https://github.com/your-org/videox.git
cd videox

# Build with Swift Package Manager
swift build -c release
```

### Using the App Bundle

1. Download the latest release from the [Releases](https://github.com/itbaby/videox/releases) page
2. Open the `.app` bundle
3. Launch VideoX from your Applications folder

## 🚀 Getting Started

1. **Import Media** — Drag files into the Media Library or click "Import" to add videos
2. **Build Timeline** — Drag clips from the library onto the timeline tracks
3. **Add Effects** — Select a clip and use the Overlay Panel to add effects
4. **Preview** — Click the play button to preview your edit
5. **Export** — Click "Export" to render your final video

## 📁 Project Structure

```
Sources/MacVideoEditor/
├── App.swift                    # Application entry point
├── Models/
│   ├── Clip.swift              # Media clip data model
│   └── TimelineTrack.swift     # Timeline track model
├── ViewModels/
│   └── EditorViewModel.swift   # Main editor state management
├── Views/
│   ├── MainEditorView.swift    # Main editor layout
│   ├── TimelineView.swift      # Timeline component
│   ├── TimelineTrackView.swift # Individual track view
│   ├── ClipView.swift          # Clip representation
│   ├── PreviewView.swift      # Video preview player
│   ├── MediaLibraryView.swift  # Media browser panel
│   ├── OverlayPanel.swift      # Effects configuration
│   └── ExportSheet.swift       # Export settings sheet
├── Services/
│   ├── CompositionBuilder.swift    # AVComposition builder
│   ├── ThumbnailGenerator.swift    # Media thumbnails
│   ├── OverlayRenderer.swift      # Overlay rendering
│   └── ExportService.swift        # Video export
└── Utilities/
    └── CMTime+Extensions.swift    # Time utilities
```

## 🎯 Architecture

VideoX follows the **MVVM (Model-View-ViewModel)** pattern for clean separation of concerns:

```
┌─────────────────────────────────────────────────────────┐
│                      Views (SwiftUI)                    │
│  MainEditorView, TimelineView, PreviewView, etc.       │
└──────────────────────────┬──────────────────────────────┘
                           │ @StateObject / @ObservedObject
┌──────────────────────────▼──────────────────────────────┐
│                    ViewModels                           │
│  EditorViewModel (main state, business logic)          │
└──────────────────────────┬──────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────┐
│                     Models                              │
│  Clip, TimelineTrack (pure data)                       │
└──────────────────────────┬──────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────┐
│                    Services                             │
│  CompositionBuilder, ExportService, ThumbnailGenerator │
└─────────────────────────────────────────────────────────┘
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Built with [SwiftUI](https://developer.apple.com/xcode/swiftui/) and [AVFoundation](https://developer.apple.com/documentation/avfoundation/)
- Inspired by professional video editing tools
- Thanks to the macOS developer community

---

<p align="center">
  Made with ❤️ for macOS creators
</p>
