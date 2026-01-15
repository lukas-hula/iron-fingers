//
//  ToneGenerator.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//
import AVFoundation
import SwiftUI
import Combine

class ToneGenerator: ObservableObject {
    private var engine = AVAudioEngine()
    private var player = AVAudioPlayerNode()
    
    // ZMĚNA ZDE: Přidáno @Published, aby byl splněn protokol ObservableObject
    @Published var isPlaying = false
    
    // Frekvence strun (Standard E ladění)
    let tuningFrequencies: [String: Double] = [
        "E2": 82.41,  // Tlusté E
        "A2": 110.00, // A
        "D3": 146.83, // D
        "G3": 196.00, // G
        "B3": 246.94, // H (B)
        "E4": 329.63  // Tenké E
    ]
    
    func play(frequency: Double) {
        // Pokud už hraje, zastavíme
        stop()
        
        // Nastavení formátu audia
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100.0, channels: 1)!
        
        // Vytvoření tónu (Sinusoida)
        let buffer = generateSineWave(frequency: frequency, format: format)
        
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        
        // Nastartování motoru
        try? engine.start()
        player.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        player.play()
        isPlaying = true
    }
    
    func stop() {
        if isPlaying {
            player.stop()
            engine.stop()
            isPlaying = false
        }
    }
    
    // Matematický výpočet zvukové vlny
    private func generateSineWave(frequency: Double, format: AVAudioFormat) -> AVAudioPCMBuffer {
        let sampleRate = format.sampleRate
        let frameCount = AVAudioFrameCount(sampleRate) // 1 sekunda bufferu
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        
        let channelCount = Int(format.channelCount)
        let angularFrequency = 2.0 * .pi * frequency
        
        for channel in 0..<channelCount {
            let samples = buffer.floatChannelData![channel]
            for frame in 0..<Int(frameCount) {
                let time = Double(frame) / sampleRate
                // Sinusoida: sin(2 * pi * f * t)
                samples[frame] = Float(sin(angularFrequency * time)) * 0.5 // 0.5 je hlasitost
            }
        }
        buffer.frameLength = frameCount
        return buffer
    }
}
