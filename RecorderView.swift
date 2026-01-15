//
//  RecorderView.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//
import SwiftUI
import AVFoundation
import Combine // Důležitý import

struct RecorderView: View {
    let taskId: UUID
    @StateObject private var audioManager = AudioRecorder()
    @State private var feedback: String? = nil
    
    var body: some View {
        VStack(spacing: 15) {
            Divider().background(Color.white.opacity(0.1))
            
            HStack {
                Text("Self-Check")
                    .font(.caption).bold()
                    .foregroundColor(.gray)
                Spacer()
            }
            
            HStack(spacing: 20) {
                // TLAČÍTKO NAHRÁVÁNÍ / STOP
                Button(action: {
                    if audioManager.isRecording {
                        audioManager.stopRecording()
                    } else {
                        audioManager.startRecording(taskID: taskId.uuidString)
                        feedback = nil
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(audioManager.isRecording ? Color.red.opacity(0.2) : Color.white.opacity(0.05))
                            .frame(width: 50, height: 50)
                        
                        if audioManager.isRecording {
                            RoundedRectangle(cornerRadius: 4).fill(Color.red).frame(width: 20, height: 20)
                        } else {
                            Image(systemName: "mic.fill")
                                .font(.title2)
                                .foregroundColor(.red)
                        }
                    }
                }
                
                // TLAČÍTKO PŘEHRÁT
                if let _ = audioManager.recordingURL, !audioManager.isRecording {
                    Button(action: {
                        if audioManager.isPlaying {
                            audioManager.audioPlayer?.stop()
                            audioManager.isPlaying = false
                        } else {
                            audioManager.playRecording()
                        }
                    }) {
                        HStack {
                            Image(systemName: audioManager.isPlaying ? "stop.fill" : "play.fill")
                            Text(audioManager.isPlaying ? "Hraje..." : "Pustit záznam")
                                .font(.caption).bold()
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                    }
                }
                
                Spacer()
            }
            
            // HODNOCENÍ
            if audioManager.recordingURL != nil && !audioManager.isRecording {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Jak ti to šlo?").font(.caption).foregroundColor(.gray)
                    HStack {
                        FeedbackButton(icon: "tortoise", text: "Těžké", current: feedback) { feedback = "Těžké" }
                        FeedbackButton(icon: "hand.thumbsup", text: "Ujde", current: feedback) { feedback = "Ujde" }
                        FeedbackButton(icon: "star.fill", text: "Čisté!", current: feedback) { feedback = "Čisté!" }
                    }
                }
                .transition(.opacity)
            }
        }
        .padding(.top, 5)
    }
}

struct FeedbackButton: View {
    let icon: String
    let text: String
    let current: String?
    let action: () -> Void
    
    var isSelected: Bool { current == text }
    
    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: icon)
                Text(text).font(.caption2)
            }
            .padding(8)
            .background(isSelected ? Color.green.opacity(0.2) : Color.white.opacity(0.05))
            .foregroundColor(isSelected ? .green : .gray)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.green : Color.clear, lineWidth: 1)
            )
        }
    }
}
