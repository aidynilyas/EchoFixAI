import AVFoundation
import Testing
@testable import EchoFix

struct EchoFixTests {
    @Test func cosineSimilarityIdentity() async throws {
        let a: [Float] = [1, 0, 0]
        let b: [Float] = [1, 0, 0]
        let sim = SimilaritySearch.cosineSimilarity(a, b)
        #expect(abs(sim - 1.0) < 1e-5)
    }

    @Test func confidenceHighWhenClearWinner() async throws {
        let library = ReferenceLibrary(dimension: 3, items: [
            ReferenceEmbedding(id: "a", label: "A", context: "", embedding: [1, 0, 0]),
            ReferenceEmbedding(id: "b", label: "B", context: "", embedding: [0, 1, 0])
        ])
        let search = SimilaritySearch(referenceLibrary: library)
        let segmentEmbeddings: [[Float]] = Array(repeating: [1, 0, 0], count: 6)
        let matches = search.search(embedding: [1, 0, 0], topK: 2)
        let report = ConfidenceScoring().score(aggregatedMatches: matches, segmentEmbeddings: segmentEmbeddings, search: search)
        #expect(report.score >= 90)
    }

    @Test func qualityCheckDetectsQuiet() async throws {
        let buffer = makeBuffer(samples: Array(repeating: 0.0001, count: 16000), sampleRate: 16000)
        let result = QualityCheck().evaluate(buffer: buffer)
        #expect(result.issues.contains("Too quiet"))
    }

    @Test func qualityCheckDetectsClipping() async throws {
        let samples = Array(repeating: Float(1.0), count: 16000)
        let buffer = makeBuffer(samples: samples, sampleRate: 16000)
        let result = QualityCheck().evaluate(buffer: buffer)
        #expect(result.issues.contains("Clipping"))
    }

    private func makeBuffer(samples: [Float], sampleRate: Double) -> AVAudioPCMBuffer {
        let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: sampleRate, channels: 1, interleaved: false)!
        let frameCount = AVAudioFrameCount(samples.count)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        let channel = buffer.floatChannelData![0]
        for i in 0..<samples.count {
            channel[i] = samples[i]
        }
        return buffer
    }
}
