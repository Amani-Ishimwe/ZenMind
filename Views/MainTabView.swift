import SwiftUI

struct MainTabView: View {
    @StateObject var viewModel = ContentViewModel()
    @StateObject var audioService = AudioService.shared
    @StateObject var subscriptionManager = SubscriptionManager.shared
    
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            LibraryView()
                .tabItem {
                    Label("Library", systemImage: "books.vertical.fill")
                }
            
            TimerView()
                .tabItem {
                    Label("Timer", systemImage: "timer")
                }
            
            MoodTrackerView()
                .tabItem {
                    Label("Tracker", systemImage: "chart.bar.fill")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .environmentObject(viewModel)
        .environmentObject(audioService)
        .environmentObject(subscriptionManager)
        .accentColor(.zenTeal)
    }
}
