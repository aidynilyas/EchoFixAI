import Foundation

struct AppConfig {
    static let sampleRate: Double = 16_000
    static let minRecordingDuration: TimeInterval = 10
    static let maxRecordingDuration: TimeInterval = 15
    static let embeddingDimension = 128
    static let topK = 5
    static let lowConfidenceThreshold: Int = 55
    static let useCoreML = false
}
