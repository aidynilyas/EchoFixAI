import AVFoundation
import Foundation

final class AudioRecorder: NSObject, ObservableObject {
    @Published private(set) var isRecording = false
    @Published private(set) var meterLevel: Float = 0
    @Published private(set) var elapsedTime: TimeInterval = 0

    private var recorder: AVAudioRecorder?
    private var meterTimer: Timer?
    private var startDate: Date?

    private(set) var lastRecordingURL: URL?

    func startRecording(sampleRate: Double) async throws {
        let granted = await requestPermission()
        guard granted else {
            throw AudioRecorderError.permissionDenied
        }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try session.setActive(true)

        let fileURL = recordingsDirectory().appendingPathComponent("recording_\(timestampString()).wav")
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 32,
            AVLinearPCMIsFloatKey: true,
            AVLinearPCMIsBigEndianKey: false
        ]

        recorder = try AVAudioRecorder(url: fileURL, settings: settings)
        recorder?.isMeteringEnabled = true
        recorder?.prepareToRecord()
        recorder?.record()

        lastRecordingURL = fileURL
        startDate = Date()
        isRecording = true
        startMetering()
    }

    func stopRecording() {
        recorder?.stop()
        recorder = nil
        stopMetering()
        isRecording = false
    }

    private func startMetering() {
        meterTimer?.invalidate()
        meterTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self, let recorder = self.recorder else { return }
            recorder.updateMeters()
            let averagePower = recorder.averagePower(forChannel: 0)
            self.meterLevel = self.normalizedPowerLevel(from: averagePower)
            if let startDate = self.startDate {
                self.elapsedTime = Date().timeIntervalSince(startDate)
            }
        }
    }

    private func stopMetering() {
        meterTimer?.invalidate()
        meterTimer = nil
        elapsedTime = 0
        meterLevel = 0
        startDate = nil
    }

    private func normalizedPowerLevel(from decibels: Float) -> Float {
        let minDb: Float = -60
        if decibels < minDb { return 0 }
        let clamped = (decibels - minDb) / -minDb
        return sqrt(clamped)
    }

    private func recordingsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    private func timestampString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        return formatter.string(from: Date())
    }

    private func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }
}

enum AudioRecorderError: Error {
    case permissionDenied
}
