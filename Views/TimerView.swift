import SwiftUI

struct TimerView: View {
    @EnvironmentObject var viewModel: ContentViewModel
    @State private var timeRemaining: Int = 300 // default 5 mins
    @State private var duration: Int = 300
    @State private var isRunning = false
    @State private var showingPicker = true
    @State private var timer: Timer? = nil
    
    // Breathing animation state
    @State private var breathingScale: CGFloat = 1.0
    @State private var breathingOpacity: Double = 0.5
    
    var body: some View {
        NavigationView {
            VStack {
                Spacer()
                
                ZStack {
                    // Breathing Circles
                    Circle()
                        .fill(Color.zenTeal.opacity(0.1))
                        .frame(width: 300, height: 300)
                        .scaleEffect(breathingScale)
                        .opacity(breathingOpacity)
                    
                    // Progress Ring
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 10)
                        .frame(width: 250, height: 250)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(timeRemaining) / CGFloat(duration))
                        .stroke(Color.zenTeal, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .frame(width: 250, height: 250)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear, value: timeRemaining)
                    
                    // Countdown Text
                    VStack {
                        Text(formatTime(timeRemaining))
                            .font(.system(size: 60, weight: .thin, design: .rounded))
                            .foregroundColor(.zenText)
                        
                        if isRunning {
                            Text("Breathe...")
                                .font(.headline)
                                .foregroundColor(.zenTeal)
                                .transition(.opacity)
                        }
                    }
                }
                .onTapGesture {
                    if !isRunning {
                        showingPicker = true
                    }
                }
                
                Spacer()
                
                // Controls
                HStack(spacing: 30) {
                    Button(action: resetTimer) {
                        Text("Reset")
                            .font(.headline)
                            .foregroundColor(.gray)
                            .frame(width: 100, height: 50)
                            .background(Color.white)
                            .cornerRadius(15)
                            .shadow(color: .black.opacity(0.05), radius: 5)
                    }
                    
                    Button(action: toggleTimer) {
                        Text(isRunning ? "Stop" : "Start")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 150, height: 50)
                            .background(isRunning ? Color.red.opacity(0.7) : Color.zenTeal)
                            .cornerRadius(15)
                            .shadow(color: .black.opacity(0.1), radius: 5)
                    }
                }
                .padding(.bottom, 50)
            }
            .background(Color.zenBeige.ignoresSafeArea())
            .sheet(isPresented: $showingPicker) {
                TimerPickerView(selection: $timeRemaining, duration: $duration, isPresented: $showingPicker)
            }
            .navigationTitle("Silent Timer")
        }
    }
    
    func toggleTimer() {
        if isRunning {
            stopTimer()
        } else {
            startTimer()
        }
    }
    
    func startTimer() {
        duration = timeRemaining
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                stopTimer()
                // Play completion sound/haptic here
                viewModel.updateStats(minutes: duration / 60)
            }
        }
        
        // Start breathing animation
        withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
            breathingScale = 1.2
            breathingOpacity = 0.8
        }
    }
    
    func stopTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        
        // Stop breathing animation
        withAnimation(.easeInOut(duration: 0.5)) {
            breathingScale = 1.0
            breathingOpacity = 0.5
        }
    }
    
    func resetTimer() {
        stopTimer()
        timeRemaining = duration
    }
    
    func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}

struct TimerPickerView: View {
    @Binding var selection: Int
    @Binding var duration: Int
    @Binding var isPresented: Bool
    @State private var minutes: Int = 5
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Select Duration")
                    .font(.headline)
                    .padding()
                
                Picker("Minutes", selection: $minutes) {
                    ForEach(1...60, id: \.self) { min in
                        Text("\(min) minutes").tag(min)
                    }
                }
                .pickerStyle(.wheel)
                
                ZenButton(title: "Set Timer") {
                    selection = minutes * 60
                    duration = minutes * 60
                    isPresented = false
                }
                .padding()
            }
            .navigationBarItems(trailing: Button("Cancel") { isPresented = false })
        }
    }
}
