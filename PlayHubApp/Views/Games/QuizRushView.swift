import SwiftUI

struct QuizRushView: View {
    @StateObject private var viewModel = QuizRushVM()
    @State private var showHistory = false

    var body: some View {
        ZStack {
            AmbientBackground(colors: [
                Color(red: 0.10, green: 0.06, blue: 0.16),
                Color(red: 0.18, green: 0.05, blue: 0.24)
            ])

            viewModel.feedbackColor
                .edgesIgnoringSafeArea(.all)
                .animation(.easeInOut, value: viewModel.feedbackColor)

            switch viewModel.appState {
            case .loading:
                VStack(spacing: 15) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.white)
                    Text("Fetching Live Trivia Questions...")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.75))
                }

            case .failed:
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.orange)
                    Text("Connection Failure")
                        .font(.title2).bold()
                        .foregroundColor(.white)
                    Button("Retry Load") {
                        Task { await viewModel.loadQuizData() }
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .buttonStyle(BouncyButtonStyle())
                }

            case .loaded:
                let currentQuestion = viewModel.questions[viewModel.currentIndex]

                VStack(spacing: 20) {
                    HStack(spacing: 12) {
                        StatPill(label: "Question", value: "\(viewModel.currentIndex + 1)/\(viewModel.questions.count)", tint: .purple)
                        StatPill(label: "Score", value: "\(viewModel.score)", tint: .white)
                        if viewModel.streak >= 3 {
                            StatPill(label: "🔥 Streak", value: "\(viewModel.streak)", tint: .orange)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)

                    ProgressView(value: Double(viewModel.currentIndex), total: Double(viewModel.questions.count))
                        .tint(.purple)
                        .padding(.horizontal)

                    Spacer()

                    // Safe cleaning utility in use here
                    Text(HTMLCleaner.clean(currentQuestion.question))
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .transition(.opacity.combined(with: .move(edge: .trailing)))
                        .id(viewModel.currentIndex)
                        .animation(.easeInOut(duration: 0.25), value: viewModel.currentIndex)

                    Spacer()

                    VStack(spacing: 14) {
                        ForEach(currentQuestion.allAnswersShuffled, id: \.self) { option in
                            Button(action: {
                                viewModel.evaluateUserAnswer(option)
                            }) {
                                // Safe cleaning utility in use here
                                Text(HTMLCleaner.clean(option))
                                    .font(.body).bold()
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 55)
                                    .background(.white.opacity(0.12))
                                    .cornerRadius(12)
                            }
                            .buttonStyle(BouncyButtonStyle())
                        }
                    }
                    .padding(.horizontal, 25)

                    Spacer()
                }

            case .finished:
                GameOverCard(
                    title: "Quiz Completed!",
                    score: viewModel.score,
                    highScore: viewModel.currentHighScore,
                    isNewHighScore: viewModel.isNewHighScore,
                    accentColor: .purple,
                    onPlayAgain: { Task { await viewModel.loadQuizData() } },
                    onViewHistory: { showHistory = true }
                )
            }
        }
        .navigationTitle("Quiz Rush")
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
            GameHistoryView(gameID: .quizRush, gameTitle: "Quiz Rush", accentColor: .purple)
        }
        .task {
            await viewModel.loadQuizData()
        }
    }
}



struct HTMLCleaner {
    static func clean(_ text: String) -> String {
        guard text.contains("&") else { return text }
        
        var decoded = text
        
        let entities = [
            "&quot;": "\"",
            "&#039;": "'",
            "&apos;": "'",
            "&amp;": "&",
            "&lt;": "<",
            "&gt;": ">",
            "&ldquo;": "“",
            "&rdquo;": "”",
            "&lsquo;": "‘",
            "&rsquo;": "’",
            "&deg;": "°",
            "&ndash;": "–",
            "&mdash;": "—"
        ]
        
        for (entity, replacement) in entities {
            decoded = decoded.replacingOccurrences(of: entity, with: replacement)
        }
        
        decoded = decodeNumericEntities(decoded)
        return decoded
    }
    
    private static func decodeNumericEntities(_ string: String) -> String {
        var result = string
        let pattern = "&#(\\d+);"
        
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return string }
        
        let matches = regex.matches(in: string, options: [], range: NSRange(string.startIndex..., in: string))
        
        for match in matches.reversed() {
            guard let entityRange = Range(match.range(at: 0), in: result),
                  let codeRange = Range(match.range(at: 1), in: result),
                  let codePoint = UInt32(result[codeRange]),
                  let scalar = UnicodeScalar(codePoint) else { continue }
            
            result.replaceSubrange(entityRange, with: String(scalar))
        }
        
        return result
    }
}
