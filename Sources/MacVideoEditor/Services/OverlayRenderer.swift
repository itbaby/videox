import AVFoundation
import AppKit
import QuartzCore

struct OverlayRenderer {
    let composition: AVMutableComposition
    let tracks: [TimelineTrack]
    let videoSize: CGSize

    private nonisolated(unsafe) static let imageCache = NSCache<NSString, NSImage>()

    init(composition: AVMutableComposition, tracks: [TimelineTrack], videoSize: CGSize = CGSize(width: 1920, height: 1080)) {
        self.composition = composition
        self.tracks = tracks
        self.videoSize = videoSize
    }

    private struct OverlayClip {
        let clip: Clip
        let sourceTrack: TrackType
    }

    func buildVideoComposition() -> AVVideoComposition? {
        // Collect overlay clips (text + image from overlay track)
        var overlayClips: [OverlayClip] = []
        for track in tracks where track.type == .overlay {
            overlayClips.append(contentsOf: track.clips.map { OverlayClip(clip: $0, sourceTrack: .overlay) })
        }

        // Also collect image clips from the video track (rendered as full-frame via layers)
        for track in tracks where track.type == .video {
            overlayClips.append(contentsOf: track.clips.filter { $0.type == .image }.map { OverlayClip(clip: $0, sourceTrack: .video) })
        }

        guard !overlayClips.isEmpty else { return nil }

        let compositionDuration = composition.duration
        let frameDuration = CMTime(value: 1, timescale: 30)

        let videoComposition = AVMutableVideoComposition()
        videoComposition.renderSize = videoSize
        videoComposition.frameDuration = frameDuration

        // Build CALayer hierarchy
        let parentLayer = CALayer()
        parentLayer.frame = CGRect(origin: .zero, size: videoSize)

        let videoLayer = CALayer()
        videoLayer.frame = CGRect(origin: .zero, size: videoSize)
        parentLayer.addSublayer(videoLayer)

        // Add overlay layers for each overlay clip
        for overlayClip in overlayClips {
            let clip = overlayClip.clip
            let isFullFrame = overlayClip.sourceTrack == .video
            let clipDuration = clip.effectiveDuration
            guard clipDuration.isNumeric else { continue }

            switch clip.type {
            case .text:
                let textLayer = CATextLayer()
                textLayer.string = clip.content ?? ""
                textLayer.fontSize = clip.fontSize
                textLayer.foregroundColor = parseColor(clip.textColor ?? "#FFFFFF")
                textLayer.font = NSFont.systemFont(ofSize: clip.fontSize)
                textLayer.alignmentMode = .left
                textLayer.isWrapped = true
                let textWidth = videoSize.width * 0.8
                let textHeight = videoSize.height * 0.3
                textLayer.frame = CGRect(
                    x: videoSize.width * clip.overlayX,
                    y: videoSize.height * (1.0 - clip.overlayY) - textHeight,
                    width: textWidth,
                    height: textHeight
                )
                textLayer.backgroundColor = CGColor(red: 0, green: 0, blue: 0, alpha: 0.3)

                // Animate visibility based on clip timing
                let startSeconds = clip.startTime.seconds
                let endSeconds = clip.endTime.seconds
                let clipDuration = endSeconds - startSeconds

                let fadeDuration = min(0.2, clipDuration * 0.25)
                let showDuration = max(0, clipDuration - fadeDuration * 2)

                let hideBefore = CABasicAnimation(keyPath: "opacity")
                hideBefore.fromValue = 0
                hideBefore.toValue = 0
                hideBefore.beginTime = 0
                hideBefore.duration = startSeconds
                hideBefore.isRemovedOnCompletion = false

                let fadeIn = CABasicAnimation(keyPath: "opacity")
                fadeIn.fromValue = 0
                fadeIn.toValue = 1
                fadeIn.beginTime = startSeconds
                fadeIn.duration = fadeDuration

                let show = CABasicAnimation(keyPath: "opacity")
                show.fromValue = 1
                show.toValue = 1
                show.beginTime = startSeconds + fadeDuration
                show.duration = showDuration
                show.isRemovedOnCompletion = false

                let fadeOut = CABasicAnimation(keyPath: "opacity")
                fadeOut.fromValue = 1
                fadeOut.toValue = 0
                fadeOut.beginTime = endSeconds - fadeDuration
                fadeOut.duration = fadeDuration

                textLayer.add(hideBefore, forKey: "hideBefore")
                textLayer.add(fadeIn, forKey: "fadeIn")
                textLayer.add(show, forKey: "show")
                textLayer.add(fadeOut, forKey: "fadeOut")

                parentLayer.addSublayer(textLayer)

            case .image:
                let cacheKey = clip.url.absoluteString as NSString
                let image: NSImage? = {
                    if let cached = Self.imageCache.object(forKey: cacheKey) {
                        return cached
                    }
                    guard let loaded = NSImage(contentsOf: clip.url) else { return nil }
                    Self.imageCache.setObject(loaded, forKey: cacheKey)
                    return loaded
                }()
                guard let image,
                      let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
                    continue
                }
                let imageLayer = CALayer()
                let imageSize: CGSize
                let frameRect: CGRect
                let targetOpacity: Float

                if isFullFrame {
                    // Video track image: fill entire frame with aspect-fit
                    let imgAspect = CGFloat(cgImage.width) / CGFloat(cgImage.height)
                    let videoAspect = videoSize.width / videoSize.height
                    if imgAspect > videoAspect {
                        let w = videoSize.width
                        let h = w / imgAspect
                        imageSize = CGSize(width: w, height: h)
                        frameRect = CGRect(x: 0, y: (videoSize.height - h) / 2, width: w, height: h)
                    } else {
                        let h = videoSize.height
                        let w = h * imgAspect
                        imageSize = CGSize(width: w, height: h)
                        frameRect = CGRect(x: (videoSize.width - w) / 2, y: 0, width: w, height: h)
                    }
                    targetOpacity = 1.0
                } else {
                    // Overlay track image: watermark at overlayX/overlayY position
                    imageSize = CGSize(width: videoSize.width * 0.15, height: videoSize.height * 0.15)
                    frameRect = CGRect(
                        x: videoSize.width * clip.overlayX,
                        y: videoSize.height * (1.0 - clip.overlayY) - imageSize.height,
                        width: imageSize.width,
                        height: imageSize.height
                    )
                    targetOpacity = 0.8
                }

                imageLayer.contents = cgImage
                imageLayer.frame = frameRect
                imageLayer.opacity = 0

                let startSeconds = clip.startTime.seconds
                let endSeconds = clip.endTime.seconds

                let hideBefore = CABasicAnimation(keyPath: "opacity")
                hideBefore.fromValue = 0
                hideBefore.toValue = 0
                hideBefore.beginTime = 0
                hideBefore.duration = startSeconds
                hideBefore.isRemovedOnCompletion = false

                let show = CABasicAnimation(keyPath: "opacity")
                show.fromValue = targetOpacity
                show.toValue = targetOpacity
                show.beginTime = startSeconds
                show.duration = endSeconds - startSeconds
                show.isRemovedOnCompletion = false

                imageLayer.add(hideBefore, forKey: "hideBefore")
                imageLayer.add(show, forKey: "show")

                parentLayer.addSublayer(imageLayer)

            default:
                break
            }
        }

        let animationTool = AVVideoCompositionCoreAnimationTool(
            postProcessingAsVideoLayer: videoLayer,
            in: parentLayer
        )

        let instruction = AVMutableVideoCompositionInstruction()
        instruction.timeRange = CMTimeRange(start: .zero, duration: compositionDuration)
        let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: composition.tracks(withMediaType: .video).first!)
        instruction.layerInstructions = [layerInstruction]

        videoComposition.instructions = [instruction]
        videoComposition.animationTool = animationTool

        return videoComposition
    }

    private func parseColor(_ hex: String) -> CGColor {
        var hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard hex.count == 6 else { return CGColor(red: 1, green: 1, blue: 1, alpha: 1) }
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        let r = CGFloat((rgb >> 16) & 0xFF) / 255.0
        let g = CGFloat((rgb >> 8) & 0xFF) / 255.0
        let b = CGFloat(rgb & 0xFF) / 255.0
        return CGColor(red: r, green: g, blue: b, alpha: 1.0)
    }
}
