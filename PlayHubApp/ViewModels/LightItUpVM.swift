import SwiftUI
import Combine
internal import _LocationEssentials
internal import _LocationEssentials

@MainActor
class LightItUpVM: ObservableObject {
    @Published var score = 0
    @Published var timeElapsed = 0
    @Published var lives = 3
    @Published var isGameOver = false
    @Published var isNewHighScore = false
    @Published var cards: [Card] = []
    @Published var currentLevel: Level = .L1
    @Published var showLevelFlash = false
    
    @AppStorage("lightItUpHighScore") private var highScore = 0
    private var hasRecordedThisRound = false
    private var roundTimer: AnyCancellable?
    private var gameTimer: AnyCancellable?
    
    var currentHighScore: Int { highScore }
    
    func startGame() {
        score = 0
        timeElapsed = 0
        lives = 3
        isGameOver = false
        isNewHighScore = false
        hasRecordedThisRound = false
        currentLevel = .L1
        setupGrid()
        startTimers()
    }
    
    private func setupGrid() {
        cards = (0..<currentLevel.cardCount).map { Card(id: $0) }
    }
    
    private func startTimers() {
        roundTimer?.cancel()
        roundTimer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, !self.isGameOver else { return }
                self.timeElapsed += 1
                
                if self.timeElapsed >= 60 {
                    self.endGame()
                    return
                }
                
                let computedLevel = Level.getLevel(for: self.timeElapsed)
                if computedLevel != self.currentLevel {
                    withAnimation {
                        self.currentLevel = computedLevel
                        self.showLevelFlash = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        withAnimation { self.showLevelFlash = false }
                    }
                    self.setupGrid()
                    self.startGameTickTimer()
                }
            }
        startGameTickTimer()
    }
    
    private func startGameTickTimer() {
        gameTimer?.cancel()
        gameTimer = Timer.publish(every: currentLevel.litWindow, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, !self.isGameOver && !self.cards.isEmpty else { return }
                
                for i in 0..<self.cards.count {
                    self.cards[i].isLit = false
                }
                
                let countToLight = (self.currentLevel == .L4) ? 2 : 1
                var litIndices = Set<Int>()
                while litIndices.count < min(countToLight, self.cards.count) {
                    let randomIdx = Int.random(in: 0..<self.cards.count)
                    litIndices.insert(randomIdx)
                }
                
                withAnimation(.easeInOut(duration: 0.15)) {
                    for index in litIndices {
                        self.cards[index].isLit = true
                    }
                }
            }
    }
    
    func handleTap(on card: Card) {
        guard let index = cards.firstIndex(where: { $0.id == card.id }) else { return }
        
        if cards[index].isLit {
            score += 1
            withAnimation(.easeOut(duration: 0.1)) {
                cards[index].isLit = false
            }
        } else {
            lives -= 1
            if lives <= 0 {
                endGame()
            }
        }
    }
    
    private func endGame() {
        isGameOver = true
        stopTimers()
        isNewHighScore = score > highScore
        if isNewHighScore {
            highScore = score
        }
        if !hasRecordedThisRound {
            Task { @MainActor in
                await LocationService.shared.requestLocation()
                let loc = await LocationService.shared.lastLocation
                SessionStore.shared.addSession(
                    mode: .lightItUp,
                    score: score,
                    latitude: loc?.latitude ?? 0,
                    longitude: loc?.longitude ?? 0,
                    detail: "Reached Level \(currentLevel.rawValue)"
                )
            }
            hasRecordedThisRound = true
        }
    }
    
    func stopGame() {
        stopTimers()
    }
    
    private func stopTimers() {
        roundTimer?.cancel()
        gameTimer?.cancel()
    }
}

