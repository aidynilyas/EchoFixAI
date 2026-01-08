import Foundation

struct MelFilterbank {
    let melBands: Int
    let fftSize: Int
    let sampleRate: Float
    let minFreq: Float
    let maxFreq: Float
    let weights: [[Float]]

    init(sampleRate: Float, fftSize: Int, melBands: Int, minFreq: Float, maxFreq: Float) {
        self.sampleRate = sampleRate
        self.fftSize = fftSize
        self.melBands = melBands
        self.minFreq = minFreq
        self.maxFreq = maxFreq
        self.weights = MelFilterbank.buildWeights(
            sampleRate: sampleRate,
            fftSize: fftSize,
            melBands: melBands,
            minFreq: minFreq,
            maxFreq: maxFreq
        )
    }

    func apply(to powerSpectrum: [Float]) -> [Float] {
        var mel: [Float] = Array(repeating: 0, count: melBands)
        for band in 0..<melBands {
            let filter = weights[band]
            var sum: Float = 0
            for i in 0..<filter.count {
                sum += filter[i] * powerSpectrum[i]
            }
            mel[band] = sum
        }
        return mel
    }

    private static func buildWeights(sampleRate: Float, fftSize: Int, melBands: Int, minFreq: Float, maxFreq: Float) -> [[Float]] {
        let minMel = hzToMel(minFreq)
        let maxMel = hzToMel(maxFreq)
        let melPoints = (0..<(melBands + 2)).map { i -> Float in
            let mel = minMel + (maxMel - minMel) * Float(i) / Float(melBands + 1)
            return melToHz(mel)
        }

        let binFrequencies = (0..<(fftSize / 2)).map { i -> Float in
            Float(i) * sampleRate / Float(fftSize)
        }

        var weights: [[Float]] = []
        weights.reserveCapacity(melBands)

        for band in 0..<melBands {
            let lower = melPoints[band]
            let center = melPoints[band + 1]
            let upper = melPoints[band + 2]
            var filter = Array(repeating: Float(0), count: fftSize / 2)
            for i in 0..<binFrequencies.count {
                let freq = binFrequencies[i]
                if freq >= lower && freq <= center {
                    filter[i] = (freq - lower) / (center - lower)
                } else if freq >= center && freq <= upper {
                    filter[i] = (upper - freq) / (upper - center)
                }
            }
            weights.append(filter)
        }

        return weights
    }

    private static func hzToMel(_ hz: Float) -> Float {
        2595 * log10(1 + hz / 700)
    }

    private static func melToHz(_ mel: Float) -> Float {
        700 * (pow(10, mel / 2595) - 1)
    }
}
