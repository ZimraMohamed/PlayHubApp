import SwiftUI
import Charts

struct StatsTab: View {
    @StateObject private var viewModel = StatsVM()

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground(colors: [
                    Color(red: 0.08, green: 0.09, blue: 0.16),
                    Color(red: 0.12, green: 0.08, blue: 0.20)
                ])

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        Text("Your Stats")
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)

                        HStack(spacing: 12) {
                            summaryTile(label: "Total Plays", value: "\(viewModel.totalPlays)", accent: .cyan)
                            summaryTile(label: "Total Score", value: "\(viewModel.totalScore)", accent: .green)
                        }
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Personal Bests")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.white)
                                .padding(.horizontal)

                            ForEach(GameMode.allCases, id: \.self) { mode in
                                HStack {
                                    Image(systemName: mode.iconName)
                                        .foregroundColor(mode == .tapFrenzy ? .green : mode == .lightItUp ? .blue : .purple)
                                    Text(mode.rawValue)
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text("\(viewModel.bestScoreByMode[mode] ?? 0)")
                                        .font(.title3.weight(.heavy))
                                        .foregroundColor(.yellow)
                                }
                                .padding()
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .padding(.horizontal)
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Scores by Mode")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.white)
                                .padding(.horizontal)

                            Chart(viewModel.chartData) { item in
                                BarMark(
                                    x: .value("Mode", item.mode),
                                    y: .value("Best", item.bestScore)
                                )
                                .foregroundStyle(by: .value("Mode", item.mode))
                                .cornerRadius(8)
                            }
                            .frame(height: 200)
                            .padding()
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .padding(.horizontal)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Games")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.white)
                                .padding(.horizontal)

                            if viewModel.recentGames.isEmpty {
                                Text("No games played yet")
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding()
                            } else {
                                ForEach(viewModel.recentGames) { session in
                                    sessionRow(session)
                                }
                                .padding(.horizontal)
                            }
                        }

                        Spacer(minLength: 30)
                    }
                    .padding(.top, 12)
                }
            }
            .navigationTitle("Stats")
            .navigationBarTitleDisplayMode(.large)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.loadSessions()
        }
    }

    private func summaryTile(label: String, value: String, accent: Color) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundColor(accent)
            Text(label.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func sessionRow(_ session: GameSession) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(session.mode == .tapFrenzy ? Color.green.opacity(0.15) : session.mode == .lightItUp ? Color.blue.opacity(0.15) : Color.purple.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: session.isHighScore ? "star.fill" : session.mode.iconName)
                    .foregroundColor(session.isHighScore ? .yellow : session.mode == .tapFrenzy ? .green : session.mode == .lightItUp ? .blue : .purple)
                    .font(.system(size: 16, weight: .semibold))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(session.mode.rawValue)
                    .font(.headline)
                    .foregroundColor(.white)
                Text("Score: \(session.score)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                if let detail = session.detail, !detail.isEmpty {
                    Text(detail)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Text(session.timestamp, style: .date)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
