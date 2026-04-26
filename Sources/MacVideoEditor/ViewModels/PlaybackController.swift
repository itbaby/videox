import AVFoundation
import Combine

@MainActor
class PlaybackController: ObservableObject {
    @Published var playheadPosition: CMTime = .zero
    @Published var isPlaying: Bool = false

    private(set) var player: AVPlayer?
    private var timeObserverToken: Any?

    func setupPlayer() -> AVPlayer {
        // Remove previous observer
        if let token = timeObserverToken, let player = player {
            player.removeTimeObserver(token)
        }

        let player = AVPlayer()
        self.player = player

        // Sync playhead from AVPlayer to timeline at ~30fps
        let interval = CMTime(seconds: 1.0 / 30.0, preferredTimescale: 600)
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            Task { @MainActor in
                self?.playheadPosition = time
            }
        }

        return player
    }

    func updatePlayerItem(composition: AVMutableComposition?, videoComposition: AVVideoComposition?) {
        guard let composition = composition else { return }
        let item = AVPlayerItem(asset: composition)
        if let vc = videoComposition {
            item.videoComposition = vc
        }
        player?.replaceCurrentItem(with: item)
    }

    func togglePlayback() {
        if isPlaying {
            player?.pause()
            isPlaying = false
        } else {
            player?.play()
            isPlaying = true
        }
    }

    func seek(to time: CMTime) {
        playheadPosition = time
        player?.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    func cleanup() {
        if let token = timeObserverToken, let player = player {
            player.removeTimeObserver(token)
            timeObserverToken = nil
        }
    }

    deinit {
        if let token = timeObserverToken, let player = player {
            player.removeTimeObserver(token)
        }
    }
}
