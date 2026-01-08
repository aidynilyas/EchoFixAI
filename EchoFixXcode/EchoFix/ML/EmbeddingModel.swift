import Foundation

struct FeatureShape {
    let frames: Int
    let melBands: Int
}

protocol EmbeddingModel {
    func embed(logMel: [Float], shape: FeatureShape) -> [Float]
}
