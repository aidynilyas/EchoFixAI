import Foundation

final class ScanStore: ObservableObject {
    @Published private(set) var scans: [ScanResult] = []

    private let storeURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init() {
        self.storeURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!.appendingPathComponent("scans.json")
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
        load()
    }

    func add(scan: ScanResult) {
        scans.insert(scan, at: 0)
        persist()
    }

    func reload() {
        load()
    }

    private func load() {
        guard let data = try? Data(contentsOf: storeURL) else {
            scans = []
            return
        }
        scans = (try? decoder.decode([ScanResult].self, from: data)) ?? []
    }

    private func persist() {
        guard let data = try? encoder.encode(scans) else { return }
        try? data.write(to: storeURL, options: [.atomic])
    }
}
