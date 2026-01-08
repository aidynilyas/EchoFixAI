import Foundation

struct ReferenceLibraryPayload: Codable {
    let version: Int
    let dimension: Int
    let items: [ReferenceEmbedding]
}

struct ReferenceEmbedding: Codable, Identifiable {
    let id: String
    let label: String
    let context: String
    let embedding: [Float]
}

struct SimilarityMatch: Codable, Identifiable {
    let id: String
    let label: String
    let context: String
    let similarity: Float
}

struct ConfidenceReport: Codable {
    let score: Int
    let reason: String
    let bestSimilarity: Float
    let gap: Float
    let segmentAgreement: Float
}

struct ScanResult: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let audioFilePath: String
    let matches: [SimilarityMatch]
    let confidence: ConfidenceReport
    let qcNotes: [String]
}
