import SwiftUI

struct TapFrenzyView: View {
    @StateObject private var viewModel = TapFrenzyVM()
    @State private var showHistory = false

    var body: some View {
        ZStack {
            AmbientBackground(colors: [
                Color(red: 0.05, green: 0.12, blue: 0.08),
                Color(red: 0.02, green: 0.18, blue: 0.10)
            ])

            if !viewModel.isGameOver {
                VStack(spacing: 26) {
                    HStack(spacing: 12) {
                        StatPill(label: "Score", value: "\(viewModel.score)", tint: .green)
                        StatPill(label: "Best", value: "\(viewModel.currentHighScore)", tint: .yellow)
                        Spacer()
                    }
                    .padding(.horizontal)

                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.15), lineWidth: 8)
                        Circle()
                            .trim(from: 0, to: CGFloat(viewModel.timeRemaining) / 10)
                            .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 1), value: viewModel.timeRemaining)
                        Text("\(viewModel.timeRemaining)")
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(width: 90, height: 90)

                    Spacer()

                    Button(action: { viewModel.handleTap() }) {
                        Text("TAP")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(width: CGFloat(140 + viewModel.timeRemaining * 8), height: CGFloat(140 + viewModel.timeRemaining * 8))
                    .background(viewModel.buttonColor.gradient)
                    .clipShape(Circle())
                    .shadow(color: viewModel.buttonColor.opacity(0.6), radius: 20, y: 8)
                    .scaleEffect(viewModel.tapPulse ? 0.9 : 1.0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.4), value: viewModel.tapPulse)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: viewModel.buttonColor)

                    Spacer()

                    Text(viewModel.buttonColor == .green ? "Green = +2 Points" : "Grey = -1 Point")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.bottom, 10)
                }
                .padding()
            } else {
                GameOverCard(
                    title: "Game Over",
                    score: viewModel.score,
                    highScore: viewModel.currentHighScore,
                    isNewHighScore: viewModel.isNewHighScore,
                    accentColor: .green,
                    onPlayAgain: { viewModel.startGame() },
                    onViewHistory: { showHistory = true }
                )
            }
        }
        .navigationTitle("Tap Frenzy")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showHistory = true
                } label: {
                    Image(systemName: "clock.arrow.circlepath")
                }
            }
        }
        .navigationDestination(isPresented: $showHistory) {
            GameHistoryView(gameID: .tapFrenzy, gameTitle: "Tap Frenzy", accentColor: .green)
        }
        .onAppear {
            viewModel.startGame()
        }
        .onDisappear {
            viewModel.stopGame()
        }
    }
}
