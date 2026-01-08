import Foundation

struct ScanOutcome {
    let result: ScanResult?
    let qualityCheck: QualityCheckResult
}

final class ScanProcessor {
    private let audioLoader = AudioLoader()
    private let qualityCheck = QualityCheck()
    private let preprocessor = Preprocessor()
    private let embeddingModel: EmbeddingModel
    private let search: SimilaritySearch
    private let confidenceScoring = ConfidenceScoring()

    init(referenceLibrary: ReferenceLibrary, embeddingModel: EmbeddingModel) {
        self.embeddingModel = embeddingModel
        self.search = SimilaritySearch(referenceLibrary: referenceLibrary)
    }

    func process(url: URL, progress: @escaping (String) -> Void) async -> ScanOutcome {
        progress("Loading audio…")
        guard let (buffer, sampleRate) = try? audioLoader.loadPCMBuffer(from: url) else {
            let qc = QualityCheckResult(passed: false, issues: ["Failed to load recording"], metrics: .empty)
            return ScanOutcome(result: nil, qualityCheck: qc)
        }

        progress("Running quality check…")
        let qcResult = qualityCheck.evaluate(buffer: buffer)
        guard qcResult.passed else {
            return ScanOutcome(result: nil, qualityCheck: qcResult)
        }

        progress("Preprocessing…")
        let samples = buffer.toFloatArray()
        let segments = preprocessor.process(samples: samples, sampleRate: sampleRate)
        guard !segments.isEmpty else {
            let qc = QualityCheckResult(passed: false, issues: ["Recording too short after trimming"], metrics: qcResult.metrics)
            return ScanOutcome(result: nil, qualityCheck: qc)
        }

        progress("Extracting features…")
        let spectrogram = Spectrogram(sampleRate: sampleRate)
        let shape = FeatureShape(frames: spectrogram.framesPerSegment, melBands: spectrogram.melBands)
        var segmentEmbeddings: [[Float]] = []
        segmentEmbeddings.reserveCapacity(segments.count)
        for segment in segments {
            let logMel = spectrogram.computeLogMel(samples: segment)
            let embedding = embeddingModel.embed(logMel: logMel, shape: shape)
            segmentEmbeddings.append(embedding)
        }

        progress("Comparing…")
        let aggregated = averageEmbedding(segmentEmbeddings)
        let topMatches = search.search(embedding: aggregated, topK: AppConfig.topK)
        let confidence = confidenceScoring.score(aggregatedMatches: topMatches, segmentEmbeddings: segmentEmbeddings, search: search)

        let result = ScanResult(
            id: UUID(),
            timestamp: Date(),
            audioFilePath: url.path,
            matches: Array(topMatches.prefix(3)),
            confidence: confidence,
            qcNotes: qcResult.issues
        )

        return ScanOutcome(result: result, qualityCheck: qcResult)
    }

    private func averageEmbedding(_ embeddings: [[Float]]) -> [Float] {
        guard let first = embeddings.first else { return [] }
        var summed = Array(repeating: Float(0), count: first.count)
        for vector in embeddings {
            for i in 0..<vector.count {
                summed[i] += vector[i]
            }
        }
        let scale = 1.0 / Float(embeddings.count)
        for i in 0..<summed.count {
            summed[i] *= scale
        }
        return SimilaritySearch.normalize(vector: summed)
    }
}
