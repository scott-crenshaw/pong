import AVFoundation

class SoundManager {

    static let shared = SoundManager()

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var format: AVAudioFormat?

    private init() {
        setupAudioEngine()
    }

    private func setupAudioEngine() {
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()
        engine.attach(player)

        let audioFormat = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        engine.connect(player, to: engine.mainMixerNode, format: audioFormat)

        do {
            try engine.start()
        } catch {
            return
        }

        audioEngine = engine
        playerNode = player
        format = audioFormat
        player.play()
    }

    func playPaddleHit() {
        playTone(frequency: 480, duration: 0.05)
    }

    func playWallHit() {
        playTone(frequency: 320, duration: 0.05)
    }

    func playScore() {
        playTone(frequency: 160, duration: 0.2)
    }

    private func playTone(frequency: Double, duration: Double) {
        guard let format = format, let player = playerNode else { return }

        let sampleRate = format.sampleRate
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount

        let data = buffer.floatChannelData![0]
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            // Square-ish wave for retro feel (mix of sine + clipped harmonic)
            let sample = sin(2.0 * .pi * frequency * t)
            data[i] = Float(max(-0.5, min(0.5, sample * 0.8)))
        }

        // Apply fade-out on last 10% to avoid click
        let fadeStart = Int(Double(frameCount) * 0.9)
        for i in fadeStart..<Int(frameCount) {
            let fadeRatio = Float(Int(frameCount) - i) / Float(Int(frameCount) - fadeStart)
            data[i] *= fadeRatio
        }

        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }
}
