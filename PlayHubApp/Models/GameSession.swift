import Foundation

struct GameSession: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    let mode: GameMode
    let score: Int
    let timestamp: Date
    let latitude: Double
    let longitude: Double
    var detail: String?
    var isHighScore: Bool = false
}
