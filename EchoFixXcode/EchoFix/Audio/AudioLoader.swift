import AVFoundation
import Foundation

struct AudioLoader {
    func loadPCMBuffer(from url: URL) throws -> (AVAudioPCMBuffer, Double) {
        let file = try AVAudioFile(forReading: url)
        let format = file.processingFormat
        let frameCount = AVAudioFrameCount(file.length)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            throw AudioLoaderError.invalidBuffer
        }
        try file.read(into: buffer)
        return (buffer, format.sampleRate)
    }
}

enum AudioLoaderError: Error {
    case invalidBuffer
}

extension AVAudioPCMBuffer {
    func toFloatArray() -> [Float] {
        guard let channelData = floatChannelData else { return [] }
        let channel = channelData[0]
        let count = Int(frameLength)
        return Array(UnsafeBufferPointer(start: channel, count: count))
    }
}
