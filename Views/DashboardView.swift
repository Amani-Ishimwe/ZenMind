import SwiftUI
import Charts

struct DashboardView: View {
    @EnvironmentObject var viewModel: ContentViewModel
    @State private var showingPlayer = false
    @State private var selectedMeditation: Meditation?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {
                    // Header
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Good Morning,")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        Text("Ready to breathe?")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.zenText)
                    }
                    .padding(.horizontal)
                    
                    // Stats Row
                    HStack(spacing: 15) {
                        StatCard(title: "Streak", value: "\(viewModel.userStats.currentStreak)", unit: "days", icon: "flame.fill", color: .orange)
                        StatCard(title: "Total", value: "\(viewModel.userStats.totalMinutes)", unit: "min", icon: "timer", color: .zenTeal)
                    }
                    .padding(.horizontal)
                    
                    // Mini Mood Chart
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Your Progress")
                            .font(.headline)
                            .foregroundColor(.zenText)
                        
                        Chart {
                            ForEach(viewModel.moodEntries.suffix(7)) { entry in
                                LineMark(
                                    x: .value("Date", entry.date, unit: .day),
                                    y: .value("Score", entry.mood.score)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(Color.zenTeal)
                                
                                AreaMark(
                                    x: .value("Date", entry.date, unit: .day),
                                    y: .value("Score", entry.mood.score)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(Color.zenTeal.opacity(0.1))
                            }
                        }
                        .frame(height: 150)
                        .chartYScale(domain: 1...4)
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .day)) { _ in
                                AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
                    
                    // Suggestions
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Recommended for You")
                            .font(.headline)
                            .foregroundColor(.zenText)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(viewModel.meditations.prefix(5)) { meditation in
                                    MeditationCard(meditation: meditation)
                                        .frame(width: 160)
                                        .onTapGesture {
                                            selectedMeditation = meditation
                                            showingPlayer = true
                                        }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(Color.zenBeige.ignoresSafeArea())
            .sheet(item: $selectedMeditation) { meditation in
                MeditationPlayerView(meditation: meditation)
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.zenText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 5)
    }
}
