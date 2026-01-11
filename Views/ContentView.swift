import SwiftUI

struct ContentView: View {
    @AppStorage("shouldShowOnboarding") var shouldShowOnboarding: Bool = true
    
    var body: some View {
        if shouldShowOnboarding {
            OnboardingView(shouldShowOnboarding: $shouldShowOnboarding)
        } else {
            MainTabView()
        }
    }
}
