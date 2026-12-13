import Foundation
import AVFoundation

final class CatSoundEngine {
    private var engine = AVAudioEngine()
    private var playerNode = AVAudioPlayerNode()
    private var isPlaying = false
    private var targetVolume: Float = 0.0
    private var currentVolume: Float = 0.0
    private var timer: Timer?
    
    init() {
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        
        let frameCount = AVAudioFrameCount(44100 * 3)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount
        
        let data = buffer.floatChannelData![0]
        var b0: Float = 0, b1: Float = 0, b2: Float = 0
        for i in 0..<Int(frameCount) {
            let t = Float(i) / 44100.0
            let white = Float.random(in: -1...1)
            b0 = 0.997 * b0 + white * 0.029
            b1 = 0.985 * b1 + white * 0.032
            b2 = 0.950 * b2 + white * 0.048
            let softNoise = (b0 + b1 + b2) * 0.35
            
            let purrCycle = 0.5 + 0.5 * sin(2.0 * .pi * 24.0 * t)
            let breathCycle = 0.75 + 0.25 * sin(2.0 * .pi * 0.45 * t)
            let warmSub = sin(2.0 * .pi * 48.0 * t) * 0.12
            
            data[i] = (softNoise * pow(purrCycle, 1.8) + warmSub * purrCycle) * breathCycle
        }
        
        playerNode.volume = 0.0
        try? engine.start()
        playerNode.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateVolume()
        }
    }
    
    private func updateVolume() {
        if abs(currentVolume - targetVolume) < 0.005 {
            currentVolume = targetVolume
            if currentVolume == 0 && isPlaying {
                playerNode.pause()
                isPlaying = false
            }
            return
        }
        currentVolume += (targetVolume - currentVolume) * 0.08
        playerNode.volume = currentVolume
    }
    
    func setPurrIntensity(_ intensity: Float) {
        let clamped = max(0.0, min(1.0, intensity))
        targetVolume = clamped * 0.65
        if targetVolume > 0.01 && !isPlaying {
            if !engine.isRunning { try? engine.start() }
            playerNode.play()
            isPlaying = true
        }
    }
}
