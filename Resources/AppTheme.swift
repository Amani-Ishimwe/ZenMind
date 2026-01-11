import SwiftUI

extension Color {
    static let zenTeal = Color(red: 94/255, green: 156/255, blue: 158/255)
    static let zenLightBlue = Color(red: 168/255, green: 218/255, blue: 220/255)
    static let zenBeige = Color(red: 240/255, green: 244/255, blue: 248/255)
    static let zenDarkTeal = Color(red: 69/255, green: 123/255, blue: 124/255)
    static let zenText = Color(red: 29/255, green: 53/255, blue: 87/255)
    
    static let zenGradient = LinearGradient(
        colors: [.zenLightBlue, .zenTeal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let zenBackgroundGradient = LinearGradient(
        colors: [Color.white, Color.zenBeige],
        startPoint: .top,
        endPoint: .bottom
    )
}

struct AppTheme {
    static let cornerRadius: CGFloat = 20
    static let padding: CGFloat = 20
}
