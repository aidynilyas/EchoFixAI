import Foundation

struct ReferenceLibrary {
    let dimension: Int
    let items: [ReferenceEmbedding]

    static func loadBundled() -> ReferenceLibrary {
        guard let url = Bundle.main.url(forResource: "ReferenceEmbeddings", withExtension: "json") else {
            return ReferenceLibrary(dimension: AppConfig.embeddingDimension, items: [])
        }
        guard let data = try? Data(contentsOf: url), let payload = try? JSONDecoder().decode(ReferenceLibraryPayload.self, from: data) else {
            return ReferenceLibrary(dimension: AppConfig.embeddingDimension, items: [])
        }
        return ReferenceLibrary(dimension: payload.dimension, items: payload.items)
    }
}
