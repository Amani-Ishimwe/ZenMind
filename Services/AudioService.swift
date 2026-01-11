import Foundation
import AVFoundation

class AudioService: ObservableObject {
    static let shared = AudioService()
    
    private var guidePlayer: AVPlayer?
    private var backgroundPlayer: AVPlayer?
    private var backgroundLooper: AVPlayerLooper?
    private var queuePlayer: AVQueuePlayer?
    
    @Published var isPlaying = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    
    private var timeObserver: Any?
    
    init() {
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    func playMeditation(guideURL: String, backgroundURL: String?) {
        stop()
        
        guard let gURL = URL(string: guideURL) else { return }
        guidePlayer = AVPlayer(url: gURL)
        
        if let bURLString = backgroundURL, let bURL = Bundle.main.url(forResource: bURLString, withExtension: "mp3") {
            let asset = AVAsset(url: bURL)
            let item = AVPlayerItem(asset: asset)
            queuePlayer = AVQueuePlayer(playerItem: item)
            backgroundLooper = AVPlayerLooper(player: queuePlayer!, templateItem: item)
            queuePlayer?.volume = 0.3
            queuePlayer?.play()
        }
        
        addTimeObserver()
        guidePlayer?.play()
        isPlaying = true
        
        // Set duration
        let asset = AVAsset(url: gURL)
        Task {
            do {
                let duration = try await asset.load(.duration)
                DispatchQueue.main.async {
                    self.duration = CMTimeGetSeconds(duration)
                }
            } catch {
                print("Error loading duration: \(error)")
            }
        }
    }
    
    func togglePlayPause() {
        if isPlaying {
            guidePlayer?.pause()
            queuePlayer?.pause()
        } else {
            guidePlayer?.play()
            queuePlayer?.play()
        }
        isPlaying.toggle()
    }
    
    func seek(to time: Double) {
        let cmTime = CMTime(seconds: time, preferredTimescale: 600)
        guidePlayer?.seek(to: cmTime)
    }
    
    func stop() {
        guidePlayer?.pause()
        queuePlayer?.pause()
        removeTimeObserver()
        guidePlayer = nil
        queuePlayer = nil
        backgroundLooper = nil
        isPlaying = false
        currentTime = 0
    }
    
    private func addTimeObserver() {
        timeObserver = guidePlayer?.addPeriodicTimeObserver(forInterval: CMTime(seconds: 1, preferredTimescale: 600), queue: .main) { [weak self] time in
            self?.currentTime = CMTimeGetSeconds(time)
        }
    }
    
    private func removeTimeObserver() {
        if let observer = timeObserver {
            guidePlayer?.removeTimeObserver(observer)
            timeObserver = nil
        }
    }
}
