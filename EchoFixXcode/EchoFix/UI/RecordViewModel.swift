import Combine
import Foundation

@MainActor
final class RecordViewModel: ObservableObject {
    @Published var isRecording = false
    @Published var meterLevel: Float = 0
    @Published var elapsedTime: TimeInterval = 0
    @Published var statusText: String = ""
    @Published var qualityIssues: [String] = []
    @Published var scanResult: ScanResult?
    @Published var isProcessing = false

    private let recorder = AudioRecorder()
    private let processor: ScanProcessor
    private let scanStore: ScanStore
    private var cancellables: Set<AnyCancellable> = []

    init(scanStore: ScanStore) {
        self.scanStore = scanStore
        let library = ReferenceLibrary.loadBundled()
        let embeddingModel = EmbeddingModelProvider.makeModel()
        self.processor = ScanProcessor(referenceLibrary: library, embeddingModel: embeddingModel)

        recorder.$isRecording.assign(to: &$isRecording)
        recorder.$meterLevel.assign(to: &$meterLevel)
        recorder.$elapsedTime.assign(to: &$elapsedTime)
    }

    func toggleRecording() {
        if isRecording {
            stopAndProcess()
        } else {
            startRecording()
        }
    }

    func startRecording() {
        statusText = ""
        qualityIssues = []
        scanResult = nil
        Task {
            do {
                try await recorder.startRecording(sampleRate: AppConfig.sampleRate)
            } catch {
                statusText = "Microphone permission denied"
            }
        }
    }

    func stopAndProcess() {
        let recordedDuration = elapsedTime
        recorder.stopRecording()
        guard let url = recorder.lastRecordingURL else {
            statusText = "No recording saved"
            return
        }

        if recordedDuration < AppConfig.minRecordingDuration {
            qualityIssues = ["Recording too short"]
            statusText = "Try again"
            return
        }

        isProcessing = true
        statusText = "Processing…"
        Task {
            let outcome = await processor.process(url: url) { [weak self] update in
                Task { @MainActor in
                    self?.statusText = update
                }
            }
            if let result = outcome.result {
                scanStore.add(scan: result)
                scanResult = result
                statusText = "Recording OK"
            } else {
                qualityIssues = outcome.qualityCheck.issues
                statusText = "Try again"
            }
            isProcessing = false
        }
    }
}
