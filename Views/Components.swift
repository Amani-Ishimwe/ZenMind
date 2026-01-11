import SwiftUI

struct ZenButton: View {
    let title: String
    let action: () -> Void
    var isPrimary: Bool = true
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(isPrimary ? .white : .zenTeal)
                .padding()
                .frame(maxWidth: .infinity)
                .background(isPrimary ? Color.zenTeal : Color.white)
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.zenTeal, lineWidth: isPrimary ? 0 : 2)
                )
        }
    }
}

struct MeditationCard: View {
    let meditation: Meditation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                AsyncImage(url: URL(string: "https://images.unsplash.com/photo-1506126613408-eca07ce68773?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80")) { image in
                    image.resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.zenLightBlue
                }
                .frame(height: 120)
                .clipped()
                .cornerRadius(15)
                
                if meditation.isPremium {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                        .padding(8)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .padding(8)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(meditation.title)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.zenText)
                    .lineLimit(1)
                
                Text("\(meditation.durationString) • \(meditation.category.rawValue)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 4)
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 5)
    }
}
