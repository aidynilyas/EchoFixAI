import AVFoundation
import Foundation

struct QualityCheckConfig {
    let minDbfs: Float = -35
    let clippingThreshold: Float = 0.98
    let maxClippingPercent: Float = 0.01
    let minSnrDb: Float = 8
    let maxLowFrequencyRatio: Float = 0.55
}

struct QualityMetrics: Codable {
    let rms: Float
    let dbfs: Float
    let clippingPercent: Float
    let snrDb: Float
    let lowFrequencyRatio: Float

    static let empty = QualityMetrics(rms: 0, dbfs: -120, clippingPercent: 0, snrDb: 0, lowFrequencyRatio: 0)
}

struct QualityCheckResult: Codable {
    let passed: Bool
    let issues: [String]
    let metrics: QualityMetrics
}

struct QualityCheck {
    private let config = QualityCheckConfig()

    func evaluate(buffer: AVAudioPCMBuffer) -> QualityCheckResult {
        let samples = buffer.toFloatArray()
        guard !samples.isEmpty else {
            return QualityCheckResult(passed: false, issues: ["Empty recording"], metrics: .empty)
        }

        let rms = computeRMS(samples: samples)
        let dbfs = 20 * log10(max(rms, 1e-7))
        let clippingPercent = computeClippingPercent(samples: samples)
        let snrDb = estimateSnr(samples: samples)
        let lowFreqRatio = estimateLowFrequencyRatio(samples: samples, sampleRate: buffer.format.sampleRate)

        var issues: [String] = []
        if dbfs < config.minDbfs { issues.append("Too quiet") }
        if clippingPercent > config.maxClippingPercent { issues.append("Clipping") }
        if snrDb < config.minSnrDb { issues.append("Too noisy") }
        if lowFreqRatio > config.maxLowFrequencyRatio { issues.append("Too much wind") }

        let speechDetected = false
        if speechDetected {
            issues.append("Speech detected")
        }

        let metrics = QualityMetrics(
            rms: rms,
            dbfs: dbfs,
            clippingPercent: clippingPercent,
            snrDb: snrDb,
            lowFrequencyRatio: lowFreqRatio
        )

        return QualityCheckResult(passed: issues.isEmpty, issues: issues, metrics: metrics)
    }

    private func computeRMS(samples: [Float]) -> Float {
        var sumSquares: Float = 0
        for sample in samples {
            sumSquares += sample * sample
        }
        return sqrt(sumSquares / Float(samples.count))
    }

    private func computeClippingPercent(samples: [Float]) -> Float {
        let clipped = samples.filter { abs($0) >= config.clippingThreshold }.count
        return Float(clipped) / Float(samples.count)
    }

    private func estimateSnr(samples: [Float]) -> Float {
        let window = 1024
        if samples.count < window { return 0 }
        var energies: [Float] = []
        energies.reserveCapacity(samples.count / window)
        var index = 0
        while index + window <= samples.count {
            let slice = samples[index..<index + window]
            var sum: Float = 0
            for sample in slice { sum += sample * sample }
            energies.append(sum / Float(window))
            index += window
        }
        let sorted = energies.sorted()
        guard !sorted.isEmpty else { return 0 }
        let median = sorted[sorted.count / 2]
        let noiseIndex = max(0, sorted.count / 10)
        let noise = sorted[noiseIndex]
        return 10 * log10((median + 1e-6) / (noise + 1e-6))
    }

    private func estimateLowFrequencyRatio(samples: [Float], sampleRate: Double) -> Float {
        let alpha = exp(-2 * Float.pi * 80 / Float(sampleRate))
        var lowPassed: [Float] = Array(repeating: 0, count: samples.count)
        var prev: Float = 0
        for i in 0..<samples.count {
            prev = alpha * prev + (1 - alpha) * samples[i]
            lowPassed[i] = prev
        }
        let lowEnergy = computeRMS(samples: lowPassed)
        let fullEnergy = computeRMS(samples: samples)
        return fullEnergy > 0 ? lowEnergy / fullEnergy : 0
    }
}
