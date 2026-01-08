import AVFoundation
import SwiftUI

struct ScanHistoryView: View {
    @EnvironmentObject private var scanStore: ScanStore

    var body: some View {
        List(scanStore.scans) { scan in
            NavigationLink {
                ScanDetailView(scan: scan)
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(scan.matches.first?.label ?? "Unknown")
                        .font(.custom("Avenir Next", size: 16))
                        .fontWeight(.semibold)
                    Text(scan.timestamp, style: .date)
                        .font(.custom("Avenir Next", size: 12))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Library")
    }
}

private struct ScanDetailView: View {
    let scan: ScanResult
    @State private var player: AVAudioPlayer?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Scan Details")
                .font(.custom("Avenir Next", size: 22))
                .fontWeight(.semibold)

            ForEach(scan.matches) { match in
                VStack(alignment: .leading, spacing: 4) {
                    Text(match.label)
                        .font(.custom("Avenir Next", size: 16))
                        .fontWeight(.semibold)
                    Text("Similarity: \(String(format: "%.3f", match.similarity))")
                        .font(.custom("Avenir Next", size: 12))
                        .foregroundStyle(.secondary)
                }
            }

            Text("Confidence: \(scan.confidence.score)")
                .font(.custom("Avenir Next", size: 14))

            Button(action: playAudio) {
                Text("Play Recording")
                    .font(.custom("Avenir Next", size: 16))
                    .padding(.vertical, 10)
                    .padding(.horizontal, 16)
                    .background(Color.black)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }

            Spacer()
        }
        .padding()
    }

    private func playAudio() {
        let url = URL(fileURLWithPath: scan.audioFilePath)
        player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        player?.play()
    }
}

#Preview {
    let matches = [SimilarityMatch(id: "1", label: "Wheel bearing hum", context: "", similarity: 0.88)]
    let confidence = ConfidenceReport(score: 82, reason: "Strong match across 8/12 segments; clear margin vs 2nd match", bestSimilarity: 0.88, gap: 0.06, segmentAgreement: 0.7)
    let scan = ScanResult(id: UUID(), timestamp: Date(), audioFilePath: "", matches: matches, confidence: confidence, qcNotes: [])
    return NavigationStack {
        ScanHistoryView()
            .environmentObject(ScanStore())
    }
}
