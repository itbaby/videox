import AVFoundation

struct CompositionBuilder {
    let tracks: [TimelineTrack]
    let videoSize: CGSize

    init(tracks: [TimelineTrack], videoSize: CGSize = CGSize(width: 1920, height: 1080)) {
        self.tracks = tracks
        self.videoSize = videoSize
    }

    func build() async throws -> AVMutableComposition {
        let composition = AVMutableComposition()

        var videoTrack: AVMutableCompositionTrack?
        var audioTrack: AVMutableCompositionTrack?

        for track in tracks {
            let sortedClips = track.clips.sorted { $0.startTime < $1.startTime }

            for clip in sortedClips {
                let effectiveDuration = clip.effectiveDuration
                guard effectiveDuration.isNumeric, effectiveDuration.seconds > 0 else { continue }

                switch clip.type {
                case .video:
                    if videoTrack == nil {
                        videoTrack = composition.addMutableTrack(
                            withMediaType: .video,
                            preferredTrackID: kCMPersistentTrackID_Invalid
                        )
                    }
                    if audioTrack == nil {
                        audioTrack = composition.addMutableTrack(
                            withMediaType: .audio,
                            preferredTrackID: kCMPersistentTrackID_Invalid
                        )
                    }

                    let asset = AVAsset(url: clip.url)
                    let timeRange = CMTimeRange(start: clip.trimStart, duration: effectiveDuration)

                    if let vTrack = videoTrack {
                        let assetTracks = try await asset.loadTracks(withMediaType: .video)
                        if let assetTrack = assetTracks.first {
                            try vTrack.insertTimeRange(timeRange, of: assetTrack, at: clip.startTime)
                        }
                    }
                    if let aTrack = audioTrack {
                        let assetTracks = try await asset.loadTracks(withMediaType: .audio)
                        if let assetTrack = assetTracks.first {
                            try aTrack.insertTimeRange(timeRange, of: assetTrack, at: clip.startTime)
                        }
                    }

                case .audio:
                    if audioTrack == nil {
                        audioTrack = composition.addMutableTrack(
                            withMediaType: .audio,
                            preferredTrackID: kCMPersistentTrackID_Invalid
                        )
                    }
                    let asset = AVAsset(url: clip.url)
                    let timeRange = CMTimeRange(start: clip.trimStart, duration: effectiveDuration)
                    if let aTrack = audioTrack {
                        let assetTracks = try await asset.loadTracks(withMediaType: .audio)
                        if let assetTrack = assetTracks.first {
                            try aTrack.insertTimeRange(timeRange, of: assetTrack, at: clip.startTime)
                        }
                    }

                case .image:
                    if videoTrack == nil {
                        videoTrack = composition.addMutableTrack(
                            withMediaType: .video,
                            preferredTrackID: kCMPersistentTrackID_Invalid
                        )
                    }
                    if let vTrack = videoTrack {
                        vTrack.insertEmptyTimeRange(
                            CMTimeRange(start: clip.startTime, duration: effectiveDuration)
                        )
                    }

                case .text:
                    break
                }
            }
        }

        return composition
    }

    func totalDuration() -> CMTime {
        var maxEnd: CMTime = .zero
        for track in tracks {
            for clip in track.clips {
                let end = clip.endTime
                if end > maxEnd { maxEnd = end }
            }
        }
        return maxEnd
    }
}
