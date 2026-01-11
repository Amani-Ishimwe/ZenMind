import SwiftUI
import Charts

struct MoodTrackerView: View {
    @EnvironmentObject var viewModel: ContentViewModel
    @State private var selectedMood: MoodType?
    @State private var note: String = ""
    @State private var showingHistory = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("How are you feeling?")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.zenText)
                        Text("Take a moment to check in with yourself.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                    
                    // Mood Selector
                    HStack(spacing: 20) {
                        ForEach(MoodType.allCases, id: \.self) { mood in
                            Button(action: { selectedMood = mood }) {
                                VStack(spacing: 10) {
                                    Text(mood.rawValue)
                                        .font(.system(size: 40))
                                    Text(mood.name)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundColor(selectedMood == mood ? .white : .zenText)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(selectedMood == mood ? Color.zenTeal : Color.white)
                                .cornerRadius(15)
                                .shadow(color: .black.opacity(0.05), radius: 5)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Notes
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Notes (Optional)")
                            .font(.headline)
                        
                        TextEditor(text: $note)
                            .frame(height: 100)
                            .padding(10)
                            .background(Color.white)
                            .cornerRadius(15)
                            .shadow(color: .black.opacity(0.05), radius: 5)
                    }
                    .padding(.horizontal)
                    
                    ZenButton(title: "Save Mood") {
                        if let mood = selectedMood {
                            viewModel.saveMood(mood, note: note)
                            selectedMood = nil
                            note = ""
                        }
                    }
                    .disabled(selectedMood == nil)
                    .padding(.horizontal)
                    .opacity(selectedMood == nil ? 0.5 : 1.0)
                    
                    // Analytics Section
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Text("Your Mood Trends")
                                .font(.headline)
                            Spacer()
                            Button("View History") { showingHistory = true }
                                .font(.subheadline)
                                .foregroundColor(.zenTeal)
                        }
                        
                        Chart {
                            ForEach(viewModel.moodEntries.suffix(14)) { entry in
                                BarMark(
                                    x: .value("Date", entry.date, unit: .day),
                                    y: .value("Score", entry.mood.score)
                                )
                                .foregroundStyle(by: .value("Mood", entry.mood.name))
                                .cornerRadius(4)
                            }
                        }
                        .frame(height: 200)
                        .chartYScale(domain: 1...4)
                        .chartForegroundStyleScale([
                            "Happy": Color.green.opacity(0.7),
                            "Neutral": Color.blue.opacity(0.7),
                            "Stressed": Color.orange.opacity(0.7),
                            "Anxious": Color.red.opacity(0.7)
                        ])
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.05), radius: 10)
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(Color.zenBeige.ignoresSafeArea())
            .navigationTitle("Mood Tracker")
            .sheet(isPresented: $showingHistory) {
                MoodHistoryView()
            }
        }
    }
}

struct MoodHistoryView: View {
    @EnvironmentObject var viewModel: ContentViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.moodEntries.sorted(by: { $0.date > $1.date })) { entry in
                    HStack(spacing: 15) {
                        Text(entry.mood.rawValue)
                            .font(.title)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.mood.name)
                                .font(.headline)
                            if !entry.note.isEmpty {
                                Text(entry.note)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            Text(entry.date, style: .date)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 5)
                }
            }
            .navigationTitle("History")
            .navigationBarItems(trailing: Button("Done") { dismiss() })
        }
    }
}
