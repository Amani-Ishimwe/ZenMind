import Foundation

struct UserStats: Codable {
    var totalMinutes: Int
    var currentStreak: Int
    var lastMeditationDate: Date?
    var isPro: Bool = false
    
    static let defaultValue = UserStats(totalMinutes: 0, currentStreak: 0, lastMeditationDate: nil, isPro: false)
}
