import SwiftUI
import Combine
import CoreLocation

enum QuizState {
    case loading
    case loaded
    case failed
    case finished
}

@MainActor
class QuizRushVM: ObservableObject {
    @Published var appState: QuizState = .loading
    @Published var questions: [Question] = []
    @Published var currentIndex: Int = 0
    @Published var score: Int = 0
    @Published var streak: Int = 0
    @Published var bestStreak: Int = 0
    @Published var isNewHighScore: Bool = false
    @Published var feedbackColor: Color = .clear
    
    @AppStorage("quizRushHighScore") private var highScore = 0
    private var hasRecordedThisRound = false
    
    var currentHighScore: Int { highScore }
    
    private var scoreMultiplier: Int {
        if streak >= 5 { return 3 }
        if streak >= 3 { return 2 }
        return 1
    }
    
    func loadQuizData() async {
        appState = .loading
        do {
            let items = try await NetworkService.shared.fetchQuizQuestions()
            self.questions = items
            self.currentIndex = 0
            self.score = 0
            self.streak = 0
            self.bestStreak = 0
            self.isNewHighScore = false
            self.hasRecordedThisRound = false
            self.appState = .loaded
        } catch {
            self.appState = .failed
        }
    }
    
    func evaluateUserAnswer(_ selectedOption: String) {
        // Prevent array out-of-bounds crashes if user triple-taps
        guard currentIndex < questions.count else { return }
        
        let currentQuestion = questions[currentIndex]
        
        if selectedOption == currentQuestion.correctAnswer {
            streak += 1
            bestStreak = max(bestStreak, streak)
            score += (10 * scoreMultiplier)
            withAnimation { feedbackColor = .green.opacity(0.4) }
        } else {
            streak = 0
            score = max(0, score - 5)
            withAnimation { feedbackColor = .red.opacity(0.4) }
        }
        
     
        Task {
            try? await Task.sleep(nanoseconds: 450_000_000) 
            
            withAnimation {
                self.feedbackColor = .clear
                if self.currentIndex + 1 < self.questions.count {
                    self.currentIndex += 1
                } else {
                    self.appState = .finished
                    self.finishQuiz()
                }
            }
        }
    }
    
    private func finishQuiz() {
        isNewHighScore = score > highScore
        if isNewHighScore {
            highScore = score
        }
        if !hasRecordedThisRound {
            Task { @MainActor in
                await LocationService.shared.requestLocation()
                let loc = await LocationService.shared.lastLocation
                SessionStore.shared.addSession(
                    mode: .quizRush,
                    score: score,
                    latitude: loc?.latitude ?? 0,
                    longitude: loc?.longitude ?? 0,
                    detail: "Best streak: \(bestStreak)"
                )
            }
            hasRecordedThisRound = true
        }
    }
}
