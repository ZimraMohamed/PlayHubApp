import SwiftUI
import Charts
import Combine

@MainActor
class StatsVM: ObservableObject {
    @Published var sessions: [GameSession] = []
    
    var totalPlays: Int { sessions.count }
    var totalScore: Int { sessions.map(\.score).reduce(0, +) }
    
    var bestScoreByMode: [GameMode: Int] {
        var result: [GameMode: Int] = [:]
        for mode in GameMode.allCases {
            result[mode] = sessions.filter { $0.mode == mode }.map(\.score).max() ?? 0
        }
        return result
    }
    
    var averageScoreByMode: [GameMode: Int] {
        var result: [GameMode: Int] = [:]
        for mode in GameMode.allCases {
            let modeSessions = sessions.filter { $0.mode == mode }
            result[mode] = modeSessions.isEmpty ? 0 : modeSessions.map(\.score).reduce(0, +) / modeSessions.count
        }
        return result
    }
    
    var recentGames: [GameSession] {
        Array(sessions.prefix(20))
    }
    
    var chartData: [ModeChartData] {
        GameMode.allCases.map { mode in
            ModeChartData(
                mode: mode.rawValue,
                bestScore: bestScoreByMode[mode] ?? 0,
                averageScore: averageScoreByMode[mode] ?? 0
            )
        }
    }
    
    func loadSessions() {
        sessions = SessionStore.shared.allSessions()
    }
}

struct ModeChartData: Identifiable {
    let id = UUID()
    let mode: String
    let bestScore: Int
    let averageScore: Int
}
