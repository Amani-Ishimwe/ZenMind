import SwiftUI

struct MeditationPlayerView: View {
    let meditation: Meditation
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var audioService: AudioService
    @EnvironmentObject var viewModel: ContentViewModel
    @State private var selectedBackground: String?
    
    let backgroundOptions = [
        ("None", nil),
        ("Ocean Waves", "ocean"),
        ("Forest Sounds", "forest"),
        ("Soft Rain", "rain")
    ]
    
    var body: some View {
        ZStack {
            // Background Image/Gradient
            Color.zenDarkTeal.ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.down")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Button(action: { viewModel.toggleFavorite(for: meditation) }) {
                        Image(systemName: viewModel.favoriteIds.contains(meditation.id) ? "heart.fill" : "heart")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                }
                .padding()
                
                Spacer()
                
                // Artwork
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 250, height: 250)
                    
                    AsyncImage(url: URL(string: "https://images.unsplash.com/photo-1518199266791-5375a83190b7?ixlib=rb-4.0.3&auto=format&fit=crop&w=600&q=80")) { image in
                        image.resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Color.zenTeal
                    }
                    .frame(width: 200, height: 200)
                    .clipShape(Circle())
                }
                .padding(.bottom, 40)
                
                // Title and Category
                VStack(spacing: 8) {
                    Text(meditation.title)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text(meditation.category.rawValue)
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                // Progress Slider
                VStack(spacing: 10) {
                    Slider(value: Binding(get: { audioService.currentTime }, set: { audioService.seek(to: $0) }), in: 0...audioService.duration)
                        .accentColor(.white)
                    
                    HStack {
                        Text(formatTime(audioService.currentTime))
                        Spacer()
                        Text(formatTime(audioService.duration))
                    }
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                }
                .padding(.horizontal, 30)
                
                // Controls
                HStack(spacing: 50) {
                    Button(action: { audioService.seek(to: audioService.currentTime - 15) }) {
                        Image(systemName: "gobackward.15")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                    
                    Button(action: { audioService.togglePlayPause() }) {
                        Image(systemName: audioService.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white)
                    }
                    
                    Button(action: { audioService.seek(to: audioService.currentTime + 15) }) {
                        Image(systemName: "goforward.15")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                }
                .padding(.vertical, 30)
                
                // Background Selector
                VStack(spacing: 10) {
                    Text("Ambient Sound")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    
                    HStack(spacing: 15) {
                        ForEach(backgroundOptions, id: \.0) { option in
                            Button(action: { 
                                selectedBackground = option.1
                                audioService.playMeditation(guideURL: meditation.guideAudioURL, backgroundURL: option.1)
                            }) {
                                Text(option.0)
                                    .font(.caption2)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedBackground == option.1 ? Color.white.opacity(0.3) : Color.clear)
                                    .overlay(Capsule().stroke(Color.white.opacity(0.3)))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            audioService.playMeditation(guideURL: meditation.guideAudioURL, backgroundURL: selectedBackground)
        }
        .onDisappear {
            audioService.stop()
            viewModel.updateStats(minutes: Int(meditation.duration / 60))
        }
    }
    
    private func formatTime(_ time: Double) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
