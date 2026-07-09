import SwiftUI

struct LightItUpView: View {
    @StateObject private var viewModel = LightItUpVM()
    @State private var showHistory = false

    var body: some View {
        ZStack {
            AmbientBackground(colors: [
                Color(red: 0.06, green: 0.07, blue: 0.14),
                Color(red: 0.05, green: 0.10, blue: 0.22)
            ])

            if !viewModel.isGameOver {
                VStack(spacing: 20) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Level: \(viewModel.currentLevel.rawValue)")
                                .font(.title2).bold()
                                .foregroundColor(viewModel.currentLevel.glowColor)
                            Text("Time: \(60 - viewModel.timeElapsed)s")
                                .font(.subheadline).foregroundColor(.white.opacity(0.7))
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("Score: \(viewModel.score)").font(.title2).bold()
                                .foregroundColor(.white)
                            Text("High Score: \(viewModel.currentHighScore)").font(.subheadline).foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .padding(.horizontal)

                    ProgressView(value: Double(viewModel.timeElapsed), total: 60)
                        .tint(viewModel.currentLevel.glowColor)
                        .padding(.horizontal)

                    HStack {
                        ForEach(0..<3) { index in
                            Image(systemName: index < viewModel.lives ? "heart.fill" : "heart")
                                .foregroundColor(.red)
                                .font(.title3)
                                .scaleEffect(index < viewModel.lives ? 1.0 : 0.85)
                                .animation(.spring(response: 0.3, dampingFraction: 0.5), value: viewModel.lives)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)

                    Spacer()

                    LazyVGrid(columns: viewModel.currentLevel.columns, spacing: 15) {
                        ForEach(viewModel.cards) { card in
                            RoundedRectangle(cornerRadius: 12)
                                .fill(card.isLit ? viewModel.currentLevel.glowColor : Color.white.opacity(0.08))
                                .frame(height: 110)
                                .shadow(color: card.isLit ? viewModel.currentLevel.glowColor : .clear, radius: card.isLit ? 12 : 0)
                                .scaleEffect(card.isLit ? 1.05 : 1.0)
                                .animation(.spring(response: 0.2, dampingFraction: 0.6), value: card.isLit)
                                .onTapGesture {
                                    viewModel.handleTap(on: card)
                                }
                        }
                    }
                    .padding(25)

                    Spacer()
                }
            } else {
                GameOverCard(
                    title: "Game Over",
                    score: viewModel.score,
                    highScore: viewModel.currentHighScore,
                    isNewHighScore: viewModel.isNewHighScore,
                    accentColor: .blue,
                    onPlayAgain: { viewModel.startGame() },
                    onViewHistory: { showHistory = true }
                )
            }

            if viewModel.showLevelFlash {
                Color.black.opacity(0.5)
                    .edgesIgnoringSafeArea(.all)
                Text("LEVEL UP\n\(viewModel.currentLevel.rawValue)")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundColor(viewModel.currentLevel.glowColor)
                    .multilineTextAlignment(.center)
                    .transition(.scale)
            }
        }
        .navigationTitle("Light It Up")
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
            GameHistoryView(gameID: .lightItUp, gameTitle: "Light It Up", accentColor: .blue)
        }
        .onAppear {
            viewModel.startGame()
        }
        .onDisappear {
            viewModel.stopGame()
        }
    }
}
