import Foundation
import AVFoundation

final class CatSoundEngine {
    private var engine = AVAudioEngine()
    private var playerNode = AVAudioPlayerNode()
    private var isPlaying = false
    
    init() {
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        
        let frameCount = AVAudioFrameCount(44100 * 2)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount
        
        let data = buffer.floatChannelData![0]
        for i in 0..<Int(frameCount) {
            let t = Float(i) / 44100.0
            let pulse = 0.5 + 0.5 * sin(2.0 * .pi * 26.0 * t)
            let carrier = sin(2.0 * .pi * 52.0 * t) + 0.4 * sin(2.0 * .pi * 104.0 * t)
            data[i] = carrier * pulse * 0.25
        }
        try? engine.start()
        playerNode.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
    }
    
    func startPurr() {
        guard !isPlaying else { return }
        if !engine.isRunning { try? engine.start() }
        playerNode.play()
        isPlaying = true
    }
    
    func stopPurr() {
        guard isPlaying else { return }
        playerNode.pause()
        isPlaying = false
    }
}
