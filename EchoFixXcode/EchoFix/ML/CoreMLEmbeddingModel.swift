import CoreML
import Foundation

final class CoreMLEmbeddingModel: EmbeddingModel {
    private let model: MLModel
    private let inputName: String
    private let outputName: String

    init?(modelName: String = "EchoFixEmbedding", inputName: String = "log_mel", outputName: String = "embedding") {
        guard let url = Bundle.main.url(forResource: modelName, withExtension: "mlmodelc") else {
            return nil
        }
        guard let loaded = try? MLModel(contentsOf: url) else {
            return nil
        }
        self.model = loaded
        self.inputName = inputName
        self.outputName = outputName
    }

    func embed(logMel: [Float], shape: FeatureShape) -> [Float] {
        guard let inputArray = try? MLMultiArray(shape: [NSNumber(value: shape.frames), NSNumber(value: shape.melBands)], dataType: .float32) else {
            return []
        }
        let count = min(logMel.count, inputArray.count)
        for i in 0..<count {
            inputArray[i] = NSNumber(value: logMel[i])
        }

        let input = MLDictionaryFeatureProvider(dictionary: [inputName: MLFeatureValue(multiArray: inputArray)])
        guard let output = try? model.prediction(from: input), let embeddingArray = output.featureValue(for: outputName)?.multiArrayValue else {
            return []
        }

        var embedding: [Float] = []
        embedding.reserveCapacity(embeddingArray.count)
        for i in 0..<embeddingArray.count {
            embedding.append(embeddingArray[i].floatValue)
        }
        return SimilaritySearch.normalize(vector: embedding)
    }
}
