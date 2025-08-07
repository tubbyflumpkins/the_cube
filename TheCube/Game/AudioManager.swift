import AVFoundation
import AudioToolbox

class AudioManager {
    static let shared = AudioManager()
    private var audioEngine: AVAudioEngine
    private var playerNode: AVAudioPlayerNode
    private var audioFormat: AVAudioFormat?
    
    private init() {
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()
        
        audioEngine.attach(playerNode)
        
        // Get the main mixer's format and use it for the connection
        let mainMixer = audioEngine.mainMixerNode
        let format = mainMixer.outputFormat(forBus: 0)
        audioFormat = AVAudioFormat(standardFormatWithSampleRate: format.sampleRate, channels: 2)
        
        audioEngine.connect(playerNode, to: mainMixer, format: audioFormat)
        
        do {
            try audioEngine.start()
            playerNode.play()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }
    
    func playBreakSound(frequency: Int) {
        guard let audioFormat = audioFormat else { return }
        
        let sampleRate = audioFormat.sampleRate
        let duration: Double = 0.1
        let frameCount = Int(sampleRate * duration)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: AVAudioFrameCount(frameCount)) else { return }
        buffer.frameLength = buffer.frameCapacity
        
        let channelCount = Int(audioFormat.channelCount)
        let frequencyFloat = Double(frequency)
        
        for channel in 0..<channelCount {
            if let floatData = buffer.floatChannelData?[channel] {
                for frame in 0..<frameCount {
                    let time = Double(frame) / sampleRate
                    let amplitude = exp(-time * 10)
                    floatData[frame] = Float(sin(2.0 * .pi * frequencyFloat * time) * amplitude * 0.3)
                }
            }
        }
        
        playerNode.scheduleBuffer(buffer, at: nil, options: []) {
            DispatchQueue.main.async {
                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
            }
        }
    }
}