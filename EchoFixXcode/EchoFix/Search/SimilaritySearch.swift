import Foundation

final class SimilaritySearch {
    private let library: ReferenceLibrary
    private let normalizedEmbeddings: [[Float]]

    init(referenceLibrary: ReferenceLibrary) {
        self.library = referenceLibrary
        self.normalizedEmbeddings = referenceLibrary.items.map { SimilaritySearch.normalize(vector: $0.embedding) }
    }

    func search(embedding: [Float], topK: Int) -> [SimilarityMatch] {
        guard !library.items.isEmpty else { return [] }
        let normalized = SimilaritySearch.normalize(vector: embedding)
        var matches: [SimilarityMatch] = []
        matches.reserveCapacity(library.items.count)
        for (index, item) in library.items.enumerated() {
            let sim = SimilaritySearch.cosineSimilarity(normalized, normalizedEmbeddings[index])
            matches.append(SimilarityMatch(id: item.id, label: item.label, context: item.context, similarity: sim))
        }
        return matches.sorted { $0.similarity > $1.similarity }.prefix(topK).map { $0 }
    }

    func topLabel(for embedding: [Float]) -> String? {
        guard let best = search(embedding: embedding, topK: 1).first else { return nil }
        return best.label
    }

    static func cosineSimilarity(_ a: [Float], _ b: [Float]) -> Float {
        guard a.count == b.count, !a.isEmpty else { return 0 }
        var dot: Float = 0
        var normA: Float = 0
        var normB: Float = 0
        for i in 0..<a.count {
            dot += a[i] * b[i]
            normA += a[i] * a[i]
            normB += b[i] * b[i]
        }
        let denom = sqrt(normA) * sqrt(normB)
        return denom > 0 ? dot / denom : 0
    }

    static func normalize(vector: [Float]) -> [Float] {
        guard !vector.isEmpty else { return vector }
        var norm: Float = 0
        for value in vector { norm += value * value }
        let denom = sqrt(norm)
        guard denom > 0 else { return vector }
        return vector.map { $0 / denom }
    }
}
