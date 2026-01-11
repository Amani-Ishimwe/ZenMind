import Foundation

class PersistenceService {
    static let shared = PersistenceService()
    
    private let moodEntriesKey = "mood_entries"
    private let userStatsKey = "user_stats"
    private let favoriteMeditationsKey = "favorite_meditations"
    
    private init() {}
    
    func saveMoodEntries(_ entries: [MoodEntry]) {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: moodEntriesKey)
        }
    }
    
    func loadMoodEntries() -> [MoodEntry] {
        guard let data = UserDefaults.standard.data(forKey: moodEntriesKey),
              let decoded = try? JSONDecoder().decode([MoodEntry].self, from: data) else {
            return []
        }
        return decoded
    }
    
    func saveUserStats(_ stats: UserStats) {
        if let encoded = try? JSONEncoder().encode(stats) {
            UserDefaults.standard.set(encoded, forKey: userStatsKey)
        }
    }
    
    func loadUserStats() -> UserStats {
        guard let data = UserDefaults.standard.data(forKey: userStatsKey),
              let decoded = try? JSONDecoder().decode(UserStats.self, from: data) else {
            return UserStats.defaultValue
        }
        return decoded
    }
    
    func saveFavoriteIds(_ ids: Set<UUID>) {
        let array = Array(ids).map { $0.uuidString }
        UserDefaults.standard.set(array, forKey: favoriteMeditationsKey)
    }
    
    func loadFavoriteIds() -> Set<UUID> {
        guard let array = UserDefaults.standard.stringArray(forKey: favoriteMeditationsKey) else {
            return []
        }
        return Set(array.compactMap { UUID(uuidString: $0) })
    }
}
