import Foundation

enum TrackType: String {
    case video
    case audio
    case overlay
}

struct TimelineTrack: Identifiable {
    let id: UUID
    let type: TrackType
    var clips: [Clip]
    var isMuted: Bool
    var isLocked: Bool

    init(
        id: UUID = UUID(),
        type: TrackType,
        clips: [Clip] = [],
        isMuted: Bool = false,
        isLocked: Bool = false
    ) {
        self.id = id
        self.type = type
        self.clips = clips
        self.isMuted = isMuted
        self.isLocked = isLocked
    }
}
