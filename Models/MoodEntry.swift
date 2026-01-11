import Foundation

enum MoodType: String, Codable, CaseIterable {
    case happy = "😊"
    case neutral = "😐"
    case stressed = "😟"
    case anxious = "😔"
    
    var score: Int {
        switch self {
        case .happy: return 4
        case .neutral: return 3
        case .stressed: return 2
        case .anxious: return 1
        }
    }
    
    var name: String {
        switch self {
        case .happy: return "Happy"
        case .neutral: return "Neutral"
        case .stressed: return "Stressed"
        case .anxious: return "Anxious"
        }
    }
}

struct MoodEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let mood: MoodType
    let note: String
}
