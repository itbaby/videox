import AVFoundation
import AppKit

actor ThumbnailGenerator {
    private var cache: [String: NSImage] = [:]

    func generateThumbnails(for url: URL, count: Int = 5) async -> [NSImage] {
        let key = url.absoluteString
        let asset = AVAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 160, height: 90)

        do {
            let duration = try await asset.load(.duration)
            guard duration.isNumeric, duration.seconds > 0 else { return [] }

            var images: [NSImage] = []
            let interval = duration.seconds / Double(count + 1)

            for i in 1...count {
                let time = CMTime(seconds: interval * Double(i), preferredTimescale: 600)
                do {
                    let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
                    images.append(NSImage(cgImage: cgImage, size: CGSize(width: 160, height: 90)))
                } catch {
                    continue
                }
            }
            return images
        } catch {
            return []
        }
    }

    func singleThumbnail(for url: URL, at time: CMTime = .zero) async -> NSImage? {
        let key = "\(url.absoluteString)-\(time.seconds)"
        if let cached = cache[key] {
            return cached
        }

        let asset = AVAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 120, height: 68)

        do {
            let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
            let image = NSImage(cgImage: cgImage, size: CGSize(width: 120, height: 68))
            cache[key] = image
            return image
        } catch {
            return nil
        }
    }
}
