import Foundation

enum EmbeddingModelProvider {
    static func makeModel() -> EmbeddingModel {
        if AppConfig.useCoreML, let model = CoreMLEmbeddingModel() {
            return model
        }
        return ToyEmbeddingModel(dimension: AppConfig.embeddingDimension)
    }
}
