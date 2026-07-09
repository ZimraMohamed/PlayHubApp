import Foundation

final class SessionStore {
    static let shared = SessionStore()
    private init() {}
    
    private let maxEntries = 100
    private let storageKey = "gameSessions"
    
    func allSessions() -> [GameSession] {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([GameSession].self, from: data) else {
            return []
        }
        return decoded.sorted { $0.timestamp > $1.timestamp }
    }
    
    func sessions(for mode: GameMode) -> [GameSession] {
        allSessions().filter { $0.mode == mode }
    }
    
    @discardableResult
    func addSession(mode: GameMode, score: Int, latitude: Double, longitude: Double, detail: String? = nil) -> GameSession {
        var current = allSessions()
        let modeSessions = current.filter { $0.mode == mode }
        let newHigh = score > (modeSessions.map(\.score).max() ?? -1)
        let session = GameSession(
            mode: mode,
            score: score,
            timestamp: Date(),
            latitude: latitude,
            longitude: longitude,
            detail: detail,
            isHighScore: newHigh
        )
        current.insert(session, at: 0)
        if current.count > maxEntries {
            current = Array(current.prefix(maxEntries))
        }
        save(current)
        return session
    }
    
    func clearAllSessions() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
    
    func bestScore(for mode: GameMode) -> Int {
        sessions(for: mode).map(\.score).max() ?? 0
    }
    
    func averageScore(for mode: GameMode) -> Int {
        let all = sessions(for: mode)
        guard !all.isEmpty else { return 0 }
        return all.map(\.score).reduce(0, +) / all.count
    }
    
    private func save(_ sessions: [GameSession]) {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
