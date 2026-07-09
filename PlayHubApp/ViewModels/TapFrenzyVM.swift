import SwiftUI
import Combine
internal import _LocationEssentials
internal import _LocationEssentials

@MainActor
class TapFrenzyVM: ObservableObject {
    @Published var score = 0
    @Published var timeRemaining = 10
    @Published var buttonColor: Color = .green
    @Published var isGameOver = false
    @Published var isNewHighScore = false
    @Published var tapPulse = false
    
    @AppStorage("tapFrenzyHighScore") private var highScore = 0
    private var hasRecordedThisRound = false
    private let totalTime: Double = 10
    private var timer: AnyCancellable?
    
    var currentHighScore: Int { highScore }
    
    func startGame() {
        score = 0
        timeRemaining = 10
        buttonColor = .green
        isGameOver = false
        isNewHighScore = false
        hasRecordedThisRound = false
        startTimer()
    }
    
    private func startTimer() {
        timer?.cancel()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                    self.buttonColor = Bool.random() ? .green : .gray
                    if self.timeRemaining == 0 {
                        self.finishRound()
                    }
                }
            }
    }
    
    func handleTap() {
        tapPulse = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in
            self?.tapPulse = false
        }
        
        if buttonColor == .green {
            score += 2
        } else {
            score -= 1
        }
    }
    
    private func finishRound() {
        timer?.cancel()
        isGameOver = true
        isNewHighScore = score > highScore
        if isNewHighScore {
            highScore = score
        }
        if !hasRecordedThisRound {
            Task { @MainActor in
                await LocationService.shared.requestLocation()
                let loc = await LocationService.shared.lastLocation
                SessionStore.shared.addSession(
                    mode: .tapFrenzy,
                    score: score,
                    latitude: loc?.latitude ?? 0,
                    longitude: loc?.longitude ?? 0,
                    detail: nil
                )
            }
            hasRecordedThisRound = true
        }
    }
    
    func stopGame() {
        timer?.cancel()
    }
}
