//
//  AudioRecorder.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//
import Foundation
import SwiftUI
import AVFoundation // Opravuje chybu "AVFAudio"
import Combine      // Opravuje chybu "ObservableObject" a "wrappedValue"

class AudioRecorder: NSObject, ObservableObject, AVAudioPlayerDelegate {
    var audioRecorder: AVAudioRecorder?
    var audioPlayer: AVAudioPlayer?
    
    @Published var isRecording = false
    @Published var isPlaying = false
    @Published var recordingURL: URL?
    
    // Zapne nahrávání
    func startRecording(taskID: String) {
        // 1. Nastavení cesty k souboru
        let fileName = "recording-\(taskID).m4a"
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(fileName)
        
        // 2. Nastavení kvality
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            // 3. Aktivace audio session
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default)
            try session.setActive(true)
            
            // 4. Start
            audioRecorder = try AVAudioRecorder(url: path, settings: settings)
            audioRecorder?.record()
            isRecording = true
            recordingURL = nil
        } catch {
            print("Chyba při startu nahrávání: \(error)")
        }
    }
    
    // Vypne nahrávání
    func stopRecording() {
        audioRecorder?.stop()
        isRecording = false
        recordingURL = audioRecorder?.url
    }
    
    // Přehraje nahrávku
    func playRecording() {
        guard let url = recordingURL else { return }
        
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback)
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.play()
            isPlaying = true
        } catch {
            print("Chyba při přehrávání: \(error)")
        }
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = false
    }
}
