import Foundation

enum MeditationCategory: String, Codable, CaseIterable {
    case stressRelief = "Stress Relief"
    case focus = "Focus & Productivity"
    case sleep = "Sleep"
    case morning = "Morning Energizers"
}

struct Meditation: Identifiable, Codable {
    let id: UUID
    let title: String
    let duration: TimeInterval // in seconds
    let guideAudioURL: String
    let backgroundAudioURL: String?
    let category: MeditationCategory
    let imageName: String
    let isPremium: Bool
    var isFavorite: Bool = false
    
    var durationString: String {
        let minutes = Int(duration / 60)
        return "\(minutes) min"
    }
}
