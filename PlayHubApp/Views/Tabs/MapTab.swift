import SwiftUI
import MapKit

struct MapTab: View {
    @StateObject private var viewModel = StatsVM()
    @State private var position: MapCameraPosition = .region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 50, longitudeDelta: 50)
    ))
    @State private var selectedSession: GameSession?

    var body: some View {
        NavigationStack {
            ZStack {
                Map(position: $position) {
                    ForEach(viewModel.sessions.filter { $0.latitude != 0 && $0.longitude != 0 }) { session in
                        Annotation("", coordinate: CLLocationCoordinate2D(latitude: session.latitude, longitude: session.longitude)) {
                            Button {
                                selectedSession = session
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(session.mode == .tapFrenzy ? Color.green : session.mode == .lightItUp ? Color.blue : Color.purple)
                                        .frame(width: 36, height: 36)
                                    Image(systemName: session.mode.iconName)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                    }
                }
                .mapStyle(.standard)
                .ignoresSafeArea(edges: .bottom)

                if let session = selectedSession {
                    VStack {
                        Spacer()
                        sessionCard(session)
                            .padding()
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .navigationTitle("Map of Games")
            .navigationBarTitleDisplayMode(.large)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.loadSessions()
        }
    }

    private func sessionCard(_ session: GameSession) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: session.mode.iconName)
                    .foregroundColor(session.mode == .tapFrenzy ? .green : session.mode == .lightItUp ? .blue : .purple)
                Text(session.mode.rawValue)
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Button {
                    withAnimation { selectedSession = nil }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }

            HStack {
                Text("Score: \(session.score)")
                    .font(.title3.weight(.heavy))
                    .foregroundColor(.yellow)
                if session.isHighScore {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                }
                Spacer()
            }

            if let detail = session.detail, !detail.isEmpty {
                Text(detail)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text(session.timestamp, style: .date)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
    }
}
