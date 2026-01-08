import Foundation

struct ConfidenceScoring {
    func score(aggregatedMatches: [SimilarityMatch], segmentEmbeddings: [[Float]], search: SimilaritySearch) -> ConfidenceReport {
        guard let top1 = aggregatedMatches.first else {
            return ConfidenceReport(score: 0, reason: "No reference matches", bestSimilarity: 0, gap: 0, segmentAgreement: 0)
        }
        let top2Sim = aggregatedMatches.dropFirst().first?.similarity ?? 0
        let gap = top1.similarity - top2Sim

        let agreement = segmentAgreement(label: top1.label, segmentEmbeddings: segmentEmbeddings, search: search)
        let score = scoreValue(bestSim: top1.similarity, gap: gap, agreement: agreement)
        let reason = reasonSummary(label: top1.label, agreement: agreement, gap: gap, segmentCount: segmentEmbeddings.count)

        return ConfidenceReport(
            score: score,
            reason: reason,
            bestSimilarity: top1.similarity,
            gap: gap,
            segmentAgreement: agreement
        )
    }

    private func segmentAgreement(label: String, segmentEmbeddings: [[Float]], search: SimilaritySearch) -> Float {
        guard !segmentEmbeddings.isEmpty else { return 0 }
        var matchCount = 0
        for embedding in segmentEmbeddings {
            if search.topLabel(for: embedding) == label {
                matchCount += 1
            }
        }
        return Float(matchCount) / Float(segmentEmbeddings.count)
    }

    private func scoreValue(bestSim: Float, gap: Float, agreement: Float) -> Int {
        if bestSim >= 0.85, gap >= 0.05, agreement >= 0.65 {
            return min(100, 90 + Int((bestSim - 0.85) * 100))
        }
        if bestSim >= 0.80, gap >= 0.03 {
            return min(89, 70 + Int((bestSim - 0.80) * 100))
        }
        if bestSim >= 0.75 {
            return min(69, 55 + Int((bestSim - 0.75) * 100))
        }
        return max(10, Int(bestSim * 100 * 0.6))
    }

    private func reasonSummary(label: String, agreement: Float, gap: Float, segmentCount: Int) -> String {
        let agreedSegments = Int(round(Float(segmentCount) * agreement))
        let margin = gap >= 0.05 ? "clear margin" : "narrow margin"
        return "Strong match for \(label) across \(agreedSegments)/\(segmentCount) segments; \(margin) vs 2nd match"
    }
}
