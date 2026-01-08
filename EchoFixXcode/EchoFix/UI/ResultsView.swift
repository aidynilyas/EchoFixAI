import SwiftUI

struct ResultsView: View {
    let result: ScanResult

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Top Matches")
                    .font(.custom("Avenir Next", size: 24))
                    .fontWeight(.semibold)

                ForEach(result.matches.prefix(3)) { match in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(match.label)
                            .font(.custom("Avenir Next", size: 18))
                            .fontWeight(.semibold)
                        Text("Similarity: \(String(format: "%.3f", match.similarity))")
                            .font(.custom("Avenir Next", size: 14))
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.9))
                    .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Confidence: \(result.confidence.score)")
                        .font(.custom("Avenir Next", size: 18))
                        .fontWeight(.semibold)
                    Text(result.confidence.reason)
                        .font(.custom("Avenir Next", size: 14))
                        .foregroundStyle(.secondary)
                }

                if result.confidence.score < AppConfig.lowConfidenceThreshold {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Try a re-record")
                            .font(.custom("Avenir Next", size: 18))
                            .fontWeight(.semibold)
                        Text(guidance(for: result.matches.first?.label ?? ""))
                            .font(.custom("Avenir Next", size: 14))
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.15))
                    .cornerRadius(12)
                }

                Text("Informational only; consult a professional.")
                    .font(.custom("Avenir Next", size: 12))
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)
            }
            .padding()
        }
        .background(
            LinearGradient(
                colors: [Color(red: 0.96, green: 0.94, blue: 0.9), Color(red: 0.9, green: 0.95, blue: 0.98)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    private func guidance(for label: String) -> String {
        switch label {
        case "Wheel bearing hum":
            return "Move 1–2 feet closer and record while coasting."
        case "Belt squeal":
            return "Record with AC ON, then OFF to compare."
        case "Brake squeal":
            return "Record during a slow roll and gentle brake."
        case "Exhaust leak tick":
            return "Record near the tailpipe and underbody."
        case "AC compressor noise":
            return "Record in cabin with AC toggled."
        default:
            return "Move closer to the source and avoid background noise."
        }
    }
}

#Preview {
    let matches = [SimilarityMatch(id: "1", label: "Wheel bearing hum", context: "", similarity: 0.88)]
    let confidence = ConfidenceReport(score: 82, reason: "Strong match across 8/12 segments; clear margin vs 2nd match", bestSimilarity: 0.88, gap: 0.06, segmentAgreement: 0.7)
    let result = ScanResult(id: UUID(), timestamp: Date(), audioFilePath: "", matches: matches, confidence: confidence, qcNotes: [])
    return ResultsView(result: result)
}
