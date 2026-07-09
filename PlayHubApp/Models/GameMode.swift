import Foundation

enum GameMode: String, CaseIterable, Codable {
    case tapFrenzy = "Tap Frenzy"
    case lightItUp = "Light It Up"
    case quizRush = "Quiz Rush"
    
    var iconName: String {
        switch self {
        case .tapFrenzy: return "hand.tap.fill"
        case .lightItUp: return "square.grid.3x3.topleft.filled"
        case .quizRush: return "bolt.shield.fill"
        }
    }
    
    var accentColor: String {
        switch self {
        case .tapFrenzy: return "green"
        case .lightItUp: return "blue"
        case .quizRush: return "purple"
        }
    }
}
