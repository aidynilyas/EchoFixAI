import Accelerate
import Foundation

struct SpectrogramConfig {
    let fftSize: Int = 1024
    let hopLength: Int = 512
    let melBands: Int = 64
    let minFreq: Float = 50
    let maxFreq: Float = 8000
}

final class Spectrogram {
    private let config = SpectrogramConfig()
    private let melFilterbank: MelFilterbank
    private let window: [Float]
    private let fftSetup: FFTSetup
    private let log2n: vDSP_Length

    let framesPerSegment: Int
    let melBands: Int

    init(sampleRate: Double) {
        self.melFilterbank = MelFilterbank(
            sampleRate: Float(sampleRate),
            fftSize: config.fftSize,
            melBands: config.melBands,
            minFreq: config.minFreq,
            maxFreq: min(config.maxFreq, Float(sampleRate / 2))
        )
        self.window = vDSP.window(ofType: Float.self, usingSequence: .hanningDenormalized, count: config.fftSize, isHalfWindow: false)
        self.log2n = vDSP_Length(log2(Float(config.fftSize)))
        self.fftSetup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2))!
        let segmentLength = Int(sampleRate * PreprocessConfig().windowLengthSec)
        self.framesPerSegment = 1 + max(0, (segmentLength - config.fftSize) / config.hopLength)
        self.melBands = config.melBands
    }

    deinit {
        vDSP_destroy_fftsetup(fftSetup)
    }

    func computeLogMel(samples: [Float]) -> [Float] {
        let frameCount = 1 + max(0, (samples.count - config.fftSize) / config.hopLength)
        var logMel: [Float] = []
        logMel.reserveCapacity(frameCount * config.melBands)

        var frame = [Float](repeating: 0, count: config.fftSize)
        var real = [Float](repeating: 0, count: config.fftSize)
        var imag = [Float](repeating: 0, count: config.fftSize)
        var power = [Float](repeating: 0, count: config.fftSize / 2)

        for frameIndex in 0..<frameCount {
            let start = frameIndex * config.hopLength
            let end = start + config.fftSize
            if end <= samples.count {
                frame = Array(samples[start..<end])
            } else {
                var padded = Array(samples[start..<samples.count])
                padded += Array(repeating: 0, count: config.fftSize - padded.count)
                frame = padded
            }

            vDSP.multiply(frame, window, result: &frame)
            real = frame
            imag = Array(repeating: 0, count: config.fftSize)

            real.withUnsafeMutableBufferPointer { realPtr in
                imag.withUnsafeMutableBufferPointer { imagPtr in
                    var split = DSPSplitComplex(realp: realPtr.baseAddress!, imagp: imagPtr.baseAddress!)
                    vDSP_fft_zrip(fftSetup, &split, 1, log2n, FFTDirection(FFT_FORWARD))
                    vDSP_zvmags(&split, 1, &power, 1, vDSP_Length(config.fftSize / 2))
                }
            }

            var scaled = power
            var scale = Float(1.0 / Float(config.fftSize))
            vDSP_vsmul(power, 1, &scale, &scaled, 1, vDSP_Length(power.count))

            let mel = melFilterbank.apply(to: scaled)
            let logMelFrame = mel.map { log(max($0, 1e-6)) }
            logMel.append(contentsOf: logMelFrame)
        }

        return logMel
    }
}
