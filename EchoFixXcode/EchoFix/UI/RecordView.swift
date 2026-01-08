import SwiftUI

struct RecordView: View {
    @StateObject private var viewModel: RecordViewModel
    @State private var showResults = false

    init(scanStore: ScanStore) {
        _viewModel = StateObject(wrappedValue: RecordViewModel(scanStore: scanStore))
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Recording")
                .font(.custom("Avenir Next", size: 24))
                .fontWeight(.semibold)

            Text(timeString(viewModel.elapsedTime))
                .font(.custom("Avenir Next", size: 18))
                .foregroundStyle(.secondary)

            MeterView(level: viewModel.meterLevel)
                .frame(height: 16)
                .padding(.horizontal)

            Button(action: viewModel.toggleRecording) {
                Text(viewModel.isRecording ? "Stop" : "Start")
                    .font(.custom("Avenir Next", size: 18))
                    .fontWeight(.bold)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 40)
                    .background(viewModel.isRecording ? Color.red.opacity(0.85) : Color.black)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }

            if viewModel.isProcessing {
                ProgressView(viewModel.statusText)
                    .font(.custom("Avenir Next", size: 16))
            } else if !viewModel.statusText.isEmpty {
                Text(viewModel.statusText)
                    .font(.custom("Avenir Next", size: 16))
                    .foregroundStyle(viewModel.scanResult == nil ? .red : .green)
            }

            if !viewModel.qualityIssues.isEmpty {
                VStack(spacing: 6) {
                    ForEach(viewModel.qualityIssues, id: \.self) { issue in
                        Text(issue)
                            .font(.custom("Avenir Next", size: 14))
                            .foregroundStyle(.red)
                    }
                }
            }

            Spacer()
        }
        .padding()
        .navigationDestination(isPresented: $showResults) {
            if let result = viewModel.scanResult {
                ResultsView(result: result)
            }
        }
        .onChange(of: viewModel.scanResult) { newValue in
            if newValue != nil {
                showResults = true
            }
        }
    }

    private func timeString(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

private struct MeterView: View {
    let level: Float

    var body: some View {
        GeometryReader { proxy in
            let width = max(4, CGFloat(level) * proxy.size.width)
            ZStack(alignment: .leading) {
                Capsule().fill(Color.gray.opacity(0.2))
                Capsule().fill(Color.blue).frame(width: width)
            }
        }
    }
}

#Preview {
    RecordView(scanStore: ScanStore())
}
