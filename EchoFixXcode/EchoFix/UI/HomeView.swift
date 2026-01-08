import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var scanStore: ScanStore
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.95, green: 0.92, blue: 0.85), Color(red: 0.85, green: 0.90, blue: 0.96)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("EchoFix")
                            .font(.custom("Avenir Next", size: 38))
                            .fontWeight(.semibold)
                        Text("Mechanical sound checks, on-device.")
                            .font(.custom("Avenir Next", size: 16))
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Record 10–15 seconds")
                        Text("Hold phone near the source")
                        Text("Avoid talking and wind")
                    }
                    .font(.custom("Avenir Next", size: 16))
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.7))
                    .cornerRadius(16)

                    NavigationLink {
                        RecordView(scanStore: scanStore)
                    } label: {
                        Text("Record Sound")
                            .font(.custom("Avenir Next", size: 20))
                            .fontWeight(.bold)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                            .background(Color.black)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                    }

                    NavigationLink {
                        ScanHistoryView()
                    } label: {
                        Text("Library")
                            .font(.custom("Avenir Next", size: 16))
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.85))
                            .cornerRadius(12)
                    }
                }
                .padding(24)
            }
        }
    }
}

#Preview {
    HomeView()
}
