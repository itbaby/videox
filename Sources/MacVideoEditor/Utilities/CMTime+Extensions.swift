import AVFoundation

extension CMTime {
    var displayString: String {
        guard isNumeric else { return "00:00" }
        let totalSeconds = Int(seconds)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    static func * (_ lhs: CMTime, _ rhs: Double) -> CMTime {
        CMTimeMultiplyByFloat64(lhs, multiplier: rhs)
    }

    static func / (_ lhs: CMTime, _ rhs: Double) -> CMTime {
        CMTimeMultiplyByFloat64(lhs, multiplier: 1.0 / rhs)
    }
}
