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
        
        let frameCount = AVAudioFrameCount(44100 * 4)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount
        
        let data = buffer.floatChannelData![0]
        var lpState: Float = 0.0
        for i in 0..<Int(frameCount) {
            let t = Float(i) / 44100.0
            // Дыхательный цикл кота (вдох-выдох каждые 2 секунды)
            let breath = 0.65 + 0.35 * sin(2.0 * .pi * 0.5 * t)
            // Мягкая пульсация горла (25 Гц)
            let rumbleLFO = pow(0.5 + 0.5 * sin(2.0 * .pi * 25.0 * t), 2.2)
            // Низкие бархатные обертоны без резких пиков
            let tone = sin(2.0 * .pi * 50.0 * t) * 0.55
                     + sin(2.0 * .pi * 75.0 * t) * 0.30
                     + sin(2.0 * .pi * 100.0 * t) * 0.15
            // Лёгкий естественный тембр с сильным сглаживанием
            let raw = (tone + Float.random(in: -0.08...0.08)) * rumbleLFO * breath
            lpState += 0.06 * (raw - lpState)
            data[i] = lpState * 0.75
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
        currentVolume += (targetVolume - currentVolume) * 0.07
        playerNode.volume = currentVolume
    }
    
    func setPurrIntensity(_ intensity: Float) {
        let clamped = max(0.0, min(1.0, intensity))
        targetVolume = clamped * 0.85
        if targetVolume > 0.01 && !isPlaying {
            if !engine.isRunning { try? engine.start() }
            playerNode.play()
            isPlaying = true
        }
    }
}
