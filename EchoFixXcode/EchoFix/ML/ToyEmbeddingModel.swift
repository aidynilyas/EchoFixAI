import Foundation

struct ToyEmbeddingModel: EmbeddingModel {
    let dimension: Int
    private let weights: [Float]

    init(dimension: Int = AppConfig.embeddingDimension) {
        self.dimension = dimension
        self.weights = ToyEmbeddingModel.makeWeights(dimension: dimension)
    }

    func embed(logMel: [Float], shape: FeatureShape) -> [Float] {
        guard !logMel.isEmpty else { return Array(repeating: 0, count: dimension) }
        var embedding = Array(repeating: Float(0), count: dimension)
        for i in 0..<logMel.count {
            let idx1 = (i * 31) % dimension
            let idx2 = (i * 17 + 13) % dimension
            let value = logMel[i]
            embedding[idx1] += value * weights[idx1]
            embedding[idx2] -= value * weights[idx2] * 0.5
        }

        let mean = logMel.reduce(0, +) / Float(logMel.count)
        for i in 0..<embedding.count {
            embedding[i] += mean * weights[i] * 0.1
        }

        return SimilaritySearch.normalize(vector: embedding)
    }

    private static func makeWeights(dimension: Int) -> [Float] {
        var weights: [Float] = []
        weights.reserveCapacity(dimension)
        var state: UInt32 = 0x12345678
        for _ in 0..<dimension {
            state = 1664525 &* state &+ 1013904223
            let normalized = Float(state % 10_000) / 10_000.0
            weights.append(0.5 + normalized)
        }
        return weights
    }
}
