//
//  TunerView.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//

import SwiftUI

struct TunerView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var toneGenerator = ToneGenerator()
    @State private var activeString: String? = nil // Která struna zrovna hraje
    
    // Data pro tlačítka (Název tónu + Hz klíč)
    let strings = [
        ("E", "E4", Color.purple), // Tenké E
        ("B", "B3", Color.pink),
        ("G", "G3", Color.orange),
        ("D", "D3", Color.yellow),
        ("A", "A2", Color.green),
        ("E", "E2", Color.red)     // Tlusté E
    ]
    
    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()
            
            VStack(spacing: 40) {
                // Hlavička
                HStack {
                    Text("Ladička")
                        .font(.largeTitle).bold()
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { stopAndDismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                
                Spacer()
                
                // Vizualizace hlavy kytary
                HStack(spacing: 40) {
                    // Levá strana kolíků (E, A, D) - Pro leváky/praváky to je jedno, jde o design
                    VStack(spacing: 30) {
                        TunerButton(note: "E", octave: "(Low)", color: .red, isActive: activeString == "E2") {
                            toggleTone(note: "E2")
                        }
                        TunerButton(note: "A", octave: "", color: .green, isActive: activeString == "A2") {
                            toggleTone(note: "A2")
                        }
                        TunerButton(note: "D", octave: "", color: .yellow, isActive: activeString == "D3") {
                            toggleTone(note: "D3")
                        }
                    }
                    
                    // Středová "hlava" kytary (dekorace)
                    Rectangle()
                        .fill(LinearGradient(colors: [Color(red: 0.2, green: 0.1, blue: 0.05), Color.black], startPoint: .top, endPoint: .bottom))
                        .frame(width: 60, height: 400)
                        .cornerRadius(10)
                        .overlay(
                            VStack {
                                Text("Gibs").font(.custom("Zapfino", size: 20)).foregroundColor(.white.opacity(0.5))
                                Spacer()
                            }.padding(.top, 40)
                        )
                    
                    // Pravá strana kolíků (G, B, E)
                    VStack(spacing: 30) {
                        TunerButton(note: "G", octave: "", color: .orange, isActive: activeString == "G3") {
                            toggleTone(note: "G3")
                        }
                        TunerButton(note: "B", octave: "", color: .pink, isActive: activeString == "B3") {
                            toggleTone(note: "B3")
                        }
                        TunerButton(note: "E", octave: "(High)", color: .purple, isActive: activeString == "E4") {
                            toggleTone(note: "E4")
                        }
                    }
                }
                
                Spacer()
                
                Text("Klikni na kolík pro tón")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
        }
        .onDisappear {
            toneGenerator.stop()
        }
    }
    
    func toggleTone(note: String) {
        if activeString == note {
            // Pokud už hraje, vypneme
            toneGenerator.stop()
            activeString = nil
        } else {
            // Jinak zapneme nový
            if let frequency = toneGenerator.tuningFrequencies[note] {
                toneGenerator.play(frequency: frequency)
                activeString = note
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        }
    }
    
    func stopAndDismiss() {
        toneGenerator.stop()
        dismiss()
    }
}

// Komponenta pro jedno tlačítko (Kolík)
struct TunerButton: View {
    let note: String
    let octave: String
    let color: Color
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                ZStack {
                    Circle()
                        .fill(isActive ? color : Color.gray.opacity(0.2))
                        .frame(width: 60, height: 60)
                        .shadow(color: isActive ? color.opacity(0.8) : .clear, radius: 15)
                    
                    VStack(spacing: 0) {
                        Text(note)
                            .font(.title).bold()
                            .foregroundColor(isActive ? .white : .gray)
                        if !octave.isEmpty {
                            Text(octave).font(.system(size: 8)).foregroundColor(isActive ? .white.opacity(0.8) : .gray)
                        }
                    }
                }
            }
        }
        .scaleEffect(isActive ? 1.1 : 1.0)
        .animation(.spring(), value: isActive)
    }
}
