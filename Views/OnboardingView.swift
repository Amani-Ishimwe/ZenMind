import SwiftUI

struct OnboardingView: View {
    @Binding var shouldShowOnboarding: Bool
    @State private var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(title: "Welcome to ZenMind", description: "Find your inner peace with our guided meditations and breathing exercises.", image: "person.and.background.dotted"),
        OnboardingPage(title: "Track Your Mood", description: "Understand your mental well-being by logging your stress and emotions daily.", image: "chart.bar.xaxis"),
        OnboardingPage(title: "Build a Habit", description: "Set daily reminders to stay consistent and track your progress with streaks.", image: "clock.badge.checkmark")
    ]
    
    var body: some View {
        ZStack {
            Color.zenBeige.ignoresSafeArea()
            
            VStack {
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        VStack(spacing: 30) {
                            Image(systemName: pages[index].image)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(height: 200)
                                .foregroundColor(.zenTeal)
                                .padding()
                            
                            VStack(spacing: 15) {
                                Text(pages[index].title)
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.zenText)
                                    .multilineTextAlignment(.center)
                                
                                Text(pages[index].description)
                                    .font(.body)
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle())
                
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color.zenTeal : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 30)
                
                ZenButton(title: currentPage == pages.count - 1 ? "Start Meditating" : "Next") {
                    if currentPage == pages.count - 1 {
                        shouldShowOnboarding = false
                    } else {
                        withAnimation {
                            currentPage += 1
                        }
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let image: String
}
