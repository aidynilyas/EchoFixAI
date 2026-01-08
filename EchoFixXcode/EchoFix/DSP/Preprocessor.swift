import Foundation

struct PreprocessConfig {
    let targetRMS: Float = 0.1
    let highPassCutoff: Float = 60
    let trimThresholdDb: Float = -35
    let windowLengthSec: Double = 1.0
    let hopSec: Double = 0.5
}

struct Preprocessor {
    private let config = PreprocessConfig()

    func process(samples: [Float], sampleRate: Double) -> [[Float]] {
        guard !samples.isEmpty else { return [] }
        let normalized = normalize(samples: samples)
        let filtered = highPass(samples: normalized, sampleRate: sampleRate)
        let trimmed = trimSilence(samples: filtered, sampleRate: sampleRate)
        return segment(samples: trimmed, sampleRate: sampleRate)
    }

    private func normalize(samples: [Float]) -> [Float] {
        var sumSquares: Float = 0
        for sample in samples { sumSquares += sample * sample }
        let rms = sqrt(sumSquares / Float(samples.count))
        guard rms > 0 else { return samples }
        let gain = config.targetRMS / rms
        return samples.map { $0 * gain }
    }

    private func highPass(samples: [Float], sampleRate: Double) -> [Float] {
        let alpha = exp(-2 * Float.pi * config.highPassCutoff / Float(sampleRate))
        var output: [Float] = Array(repeating: 0, count: samples.count)
        var prevInput: Float = 0
        var prevOutput: Float = 0
        for i in 0..<samples.count {
            let input = samples[i]
            let filtered = input - prevInput + alpha * prevOutput
            output[i] = filtered
            prevInput = input
            prevOutput = filtered
        }
        return output
    }

    private func trimSilence(samples: [Float], sampleRate: Double) -> [Float] {
        let windowSize = Int(0.05 * sampleRate)
        guard windowSize > 0 else { return samples }
        var energies: [Float] = []
        energies.reserveCapacity(samples.count / windowSize)
        var index = 0
        while index + windowSize <= samples.count {
            let slice = samples[index..<index + windowSize]
            var sum: Float = 0
            for sample in slice { sum += sample * sample }
            energies.append(sum / Float(windowSize))
            index += windowSize
        }
        guard let maxEnergy = energies.max(), maxEnergy > 0 else { return samples }
        let threshold = maxEnergy * pow(10, config.trimThresholdDb / 10)
        var startIndex = 0
        for (i, energy) in energies.enumerated() {
            if energy > threshold {
                startIndex = i * windowSize
                break
            }
        }
        var endIndex = samples.count
        for (i, energy) in energies.enumerated().reversed() {
            if energy > threshold {
                endIndex = min(samples.count, (i + 1) * windowSize)
                break
            }
        }
        if startIndex >= endIndex { return samples }
        return Array(samples[startIndex..<endIndex])
    }

    private func segment(samples: [Float], sampleRate: Double) -> [[Float]] {
        let windowLength = Int(config.windowLengthSec * sampleRate)
        let hopLength = Int(config.hopSec * sampleRate)
        guard windowLength > 0, hopLength > 0, samples.count >= windowLength else { return [] }
        var segments: [[Float]] = []
        var index = 0
        while index + windowLength <= samples.count {
            let slice = Array(samples[index..<index + windowLength])
            segments.append(slice)
            index += hopLength
        }
        return segments
    }
}
