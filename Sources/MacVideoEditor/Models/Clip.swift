import Foundation
import AVFoundation

enum MediaType: String, Codable {
    case video
    case image
    case audio
    case text
}

struct Clip: Identifiable {
    let id: UUID
    let url: URL
    let type: MediaType
    var startTime: CMTime
    var duration: CMTime
    var trimStart: CMTime
    var trimEnd: CMTime
    var content: String?
    var textColor: String?
    var fontSize: CGFloat
    var overlayX: CGFloat
    var overlayY: CGFloat

    init(
        id: UUID = UUID(),
        url: URL,
        type: MediaType,
        startTime: CMTime = .zero,
        duration: CMTime = .zero,
        trimStart: CMTime = .zero,
        trimEnd: CMTime? = nil,
        content: String? = nil,
        textColor: String = "#FFFFFF",
        fontSize: CGFloat = 36,
        overlayX: CGFloat = 0.1,
        overlayY: CGFloat = 0.1
    ) {
        self.id = id
        self.url = url
        self.type = type
        self.startTime = startTime
        self.duration = duration
        self.trimStart = trimStart
        self.trimEnd = trimEnd ?? duration
        self.content = content
        self.textColor = textColor
        self.fontSize = fontSize
        self.overlayX = overlayX
        self.overlayY = overlayY
    }

    var effectiveDuration: CMTime {
        CMTimeSubtract(trimEnd, trimStart)
    }

    var endTime: CMTime {
        CMTimeAdd(startTime, effectiveDuration)
    }
}
