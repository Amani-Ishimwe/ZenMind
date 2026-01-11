import Foundation
import SwiftUI

class ContentViewModel: ObservableObject {
    @Published var meditations: [Meditation] = []
    @Published var moodEntries: [MoodEntry] = []
    @Published var userStats: UserStats = .defaultValue
    @Published var favoriteIds: Set<UUID> = []
    
    init() {
        loadData()
        if meditations.isEmpty {
            seedData()
        }
    }
    
    private func loadData() {
        self.moodEntries = PersistenceService.shared.loadMoodEntries()
        self.userStats = PersistenceService.shared.loadUserStats()
        self.favoriteIds = PersistenceService.shared.loadFavoriteIds()
    }
    
    func saveMood(_ mood: MoodType, note: String) {
        let entry = MoodEntry(id: UUID(), date: Date(), mood: mood, note: note)
        moodEntries.append(entry)
        PersistenceService.shared.saveMoodEntries(moodEntries)
    }
    
    func toggleFavorite(for meditation: Meditation) {
        if favoriteIds.contains(meditation.id) {
            favoriteIds.remove(meditation.id)
        } else {
            favoriteIds.insert(meditation.id)
        }
        PersistenceService.shared.saveFavoriteIds(favoriteIds)
    }
    
    func updateStats(minutes: Int) {
        userStats.totalMinutes += minutes
        // Streak logic
        let calendar = Calendar.current
        if let lastDate = userStats.lastMeditationDate {
            if calendar.isDateInYesterday(lastDate) {
                userStats.currentStreak += 1
            } else if !calendar.isDateInToday(lastDate) {
                userStats.currentStreak = 1
            }
        } else {
            userStats.currentStreak = 1
        }
        userStats.lastMeditationDate = Date()
        PersistenceService.shared.saveUserStats(userStats)
    }
    
    private func seedData() {
        // 25 Seeded Meditations
        // Sources: UCLA Mindful (https://www.uclahealth.org/programs/marc/free-guided-meditations)
        // FreeMindfulness (https://www.freemindfulness.org/download)
        
        let categories: [(MeditationCategory, Int, [String])] = [
            (.stressRelief, 8, ["Let Go of Stress", "Deep Relaxation", "Anxiety Release", "Calm Mind", "Peaceful Escape", "Stress Buster", "Mindful Breathing", "Quiet Moment"]),
            (.focus, 6, ["Work Focus", "Peak Productivity", "Clear Thinking", "Concentration Boost", "Creative Flow", "Study Session"]),
            (.sleep, 7, ["Nightly Rest", "Deep Sleep", "Dreamland", "Unwind for Bed", "Sleepy Head", "Moonlight Rest", "Soothing Sleep"]),
            (.morning, 4, ["Morning Energy", "Daily Start", "Sunrise Wakeup", "Energize Your Day"])
        ]
        
        var seeded: [Meditation] = []
        for (cat, count, titles) in categories {
            for i in 0..<count {
                let title = titles[i % titles.count]
                seeded.append(Meditation(
                    id: UUID(),
                    title: title,
                    duration: Double(Int.random(in: 5...20) * 60),
                    guideAudioURL: "guide_\(i % 5)", // Placeholder for bundle resource
                    backgroundAudioURL: "bg_\(i % 3)", // Placeholder for bundle resource
                    category: cat,
                    imageName: "img_\(i % 10)",
                    isPremium: i > 2, // First 3 in each category free
                    isFavorite: false
                ))
            }
        }
        self.meditations = seeded
        
        // Seed 14 days of mood history
        let calendar = Calendar.current
        for i in 1...14 {
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                moodEntries.append(MoodEntry(
                    id: UUID(),
                    date: date,
                    mood: MoodType.allCases.randomElement() ?? .happy,
                    note: "Feeling okay today."
                ))
            }
        }
        PersistenceService.shared.saveMoodEntries(moodEntries)
    }
}
