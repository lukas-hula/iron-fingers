//
//  PracticeDetailView.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//

import SwiftUI

struct PracticeDetailView: View {
    let taskName: String
    @Environment(\.dismiss) var dismiss
    
    var instruction: String {
        switch taskName {
        case "Stop & Go": return "Play 8th notes for 3 beats, then a 16th note burst on the 4th beat. Land perfectly on the 1st beat of the next bar."
        case "Slash Bends": return "Focus on intonation. Target a pitch (e.g., 9th fret) and bend the 7th fret until it matches perfectly."
        case "Palm Muting": return "Rest the edge of your palm on the bridge strings. Aim for a chunky, percussive 'chug' sound."
        default: return "Focus on your technique and timing. Keep the metronome steady."
        }
    }

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 20) {
                Text(taskName).font(.largeTitle).bold()
                Text(instruction).font(.body).multilineTextAlignment(.center).padding()
                Button("Got it!") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
            }
        }
    }
}
