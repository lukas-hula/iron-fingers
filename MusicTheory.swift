//
//  MusicTheory.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//

import Foundation
import SwiftUI

// Pomocná struktura pro tón na hmatníku (pro tvou chytrou logiku)
struct ScaleNote: Identifiable {
    let id = UUID()
    let string: Int // 1-6 (kde 6 je tlusté E)
    let fret: Int
    let noteName: String
    let interval: String // Např. "Root", "b3", "p5"
    let isRoot: Bool
}

class MusicTheory {
    static let shared = MusicTheory()
    
    // MARK: - 1. CHYTRÁ LOGIKA (Dynamický výpočet)
    // Toto tu necháme, je to super pro budoucí funkce
    
    let openStringNotes = ["E", "B", "G", "D", "A", "E"]
    let chromaticScale = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    
    func getAMinorPentatonicNodes() -> [ScaleNote] {
        var notes: [ScaleNote] = []
        for stringIndex in 0..<6 {
            let openNote = openStringNotes[stringIndex]
            let openNoteIndex = chromaticScale.firstIndex(of: openNote)!
            
            for fret in 0...15 {
                let noteIndex = (openNoteIndex + fret) % 12
                let noteName = chromaticScale[noteIndex]
                
                if let intervalInfo = getIntervalInAMinor(note: noteName) {
                    notes.append(ScaleNote(
                        string: stringIndex + 1,
                        fret: fret,
                        noteName: noteName,
                        interval: intervalInfo.0,
                        isRoot: intervalInfo.1
                    ))
                }
            }
        }
        return notes
    }
    
    private func getIntervalInAMinor(note: String) -> (String, Bool)? {
        switch note {
        case "A": return ("Root (Základ)", true)
        case "C": return ("b3 (Malá tercie)", false)
        case "D": return ("4 (Kvarta)", false)
        case "E": return ("5 (Kvinta)", false)
        case "G": return ("b7 (Septima)", false)
        default: return nil
        }
    }
    
    // MARK: - 2. STATICKÉ VZORCE (Pro Katalogy cvičení)
    // Toto přidáváme, aby fungovaly soubory Catalog_Warmups a Catalog_Songs
    // Používáme zde FretNote (definovaný v Models.swift)
    
    // --- Chromatika ---
    static let chromaticPattern = [
        FretNote(string: 6, fret: 1, color: nil, noteName: "F"),
        FretNote(string: 6, fret: 2, color: nil, noteName: "F#"),
        FretNote(string: 6, fret: 3, color: nil, noteName: "G"),
        FretNote(string: 6, fret: 4, color: nil, noteName: "G#")
    ]
    
    // --- A Moll Pentatonika (Boxy) ---
    
    static let amBox1 = [
        FretNote(string: 6, fret: 5, color: "root", noteName: "A"), FretNote(string: 6, fret: 8, color: nil, noteName: "C"),
        FretNote(string: 5, fret: 5, color: nil, noteName: "D"),    FretNote(string: 5, fret: 7, color: nil, noteName: "E"),
        FretNote(string: 4, fret: 5, color: "root", noteName: "G"), FretNote(string: 4, fret: 7, color: nil, noteName: "A"),
        FretNote(string: 3, fret: 5, color: nil, noteName: "C"),    FretNote(string: 3, fret: 7, color: nil, noteName: "D"),
        FretNote(string: 2, fret: 5, color: nil, noteName: "E"),    FretNote(string: 2, fret: 8, color: nil, noteName: "G"),
        FretNote(string: 1, fret: 5, color: "root", noteName: "A"), FretNote(string: 1, fret: 8, color: nil, noteName: "C")
    ]
    
    static let amBox2 = [
        FretNote(string: 6, fret: 8, color: nil, noteName: "C"),     FretNote(string: 6, fret: 10, color: nil, noteName: "D"),
        FretNote(string: 5, fret: 7, color: nil, noteName: "E"),     FretNote(string: 5, fret: 10, color: nil, noteName: "G"),
        FretNote(string: 4, fret: 7, color: "root", noteName: "A"),  FretNote(string: 4, fret: 10, color: nil, noteName: "C"),
        FretNote(string: 3, fret: 7, color: nil, noteName: "D"),     FretNote(string: 3, fret: 9, color: nil, noteName: "E"),
        FretNote(string: 2, fret: 8, color: nil, noteName: "G"),     FretNote(string: 2, fret: 10, color: "root", noteName: "A"),
        FretNote(string: 1, fret: 8, color: nil, noteName: "C"),     FretNote(string: 1, fret: 10, color: nil, noteName: "D")
    ]
    
    static let amBox5_Low = [
        FretNote(string: 6, fret: 3, color: nil, noteName: "G"),     FretNote(string: 6, fret: 5, color: "root", noteName: "A"),
        FretNote(string: 5, fret: 3, color: nil, noteName: "C"),     FretNote(string: 5, fret: 5, color: nil, noteName: "D"),
        FretNote(string: 4, fret: 2, color: nil, noteName: "E"),     FretNote(string: 4, fret: 5, color: "root", noteName: "G"),
        FretNote(string: 3, fret: 2, color: nil, noteName: "A"),     FretNote(string: 3, fret: 5, color: nil, noteName: "C"),
        FretNote(string: 2, fret: 3, color: nil, noteName: "D"),     FretNote(string: 2, fret: 5, color: nil, noteName: "E"),
        FretNote(string: 1, fret: 3, color: nil, noteName: "G"),     FretNote(string: 1, fret: 5, color: "root", noteName: "A")
    ]
    
    static let amHighExtension = [
        FretNote(string: 6, fret: 12, color: nil, noteName: "E"),
        FretNote(string: 5, fret: 12, color: "root", noteName: "A"),
        FretNote(string: 4, fret: 12, color: nil, noteName: "D"),
        FretNote(string: 3, fret: 12, color: nil, noteName: "G"),
        FretNote(string: 1, fret: 12, color: nil, noteName: "E")
    ]
    
    // Kombinace boxů pro "Stop & Go"
    static let amSurroundingPattern = amBox5_Low + amBox1 + amBox2 + amHighExtension
    static let amPentatonicPattern = amBox1 // Default
    
    // --- E Moll Pentatonika (Back In Black) ---
    
    static let eMinorPentatonicPattern: [FretNote] = [
        FretNote(string: 6, fret: 0, color: "root", noteName: "E"),
        FretNote(string: 4, fret: 2, color: "root", noteName: "E"),
        FretNote(string: 1, fret: 0, color: "root", noteName: "E"),
        FretNote(string: 6, fret: 3, color: "scale", noteName: "G"),
        FretNote(string: 5, fret: 0, color: "scale", noteName: "A"),
        FretNote(string: 5, fret: 2, color: "scale", noteName: "B"),
        FretNote(string: 4, fret: 0, color: "scale", noteName: "D"),
        FretNote(string: 3, fret: 0, color: "scale", noteName: "G"),
        FretNote(string: 3, fret: 2, color: "scale", noteName: "A"),
        FretNote(string: 2, fret: 0, color: "scale", noteName: "B"),
        FretNote(string: 2, fret: 3, color: "scale", noteName: "D"),
        FretNote(string: 1, fret: 3, color: "scale", noteName: "G")
    ]
    
    static let eMinorBluesPattern: [FretNote] = eMinorPentatonicPattern + [
        FretNote(string: 5, fret: 1, color: "blue", noteName: "Bb"),
        FretNote(string: 3, fret: 3, color: "blue", noteName: "Bb"),
        FretNote(string: 5, fret: 5, color: "scale", noteName: "D"),
        FretNote(string: 4, fret: 5, color: "scale", noteName: "G"),
        FretNote(string: 3, fret: 4, color: "scale", noteName: "B")
    ]
    
    // --- Další techniky ---
    
    static let fSharpNote = [FretNote(string: 6, fret: 2, color: "root", noteName: "F#")]
    
    static let bendPattern = [
        FretNote(string: 3, fret: 7, color: "root", noteName: "D"),
        FretNote(string: 3, fret: 9, color: nil, noteName: "E")
    ]
    
    static let bluesScalePattern = amPentatonicPattern + [FretNote(string: 5, fret: 6, color: "blue", noteName: "Eb")]
    
    static let legatoPattern = [
        FretNote(string: 3, fret: 5, color: "root", noteName: "C"),
        FretNote(string: 3, fret: 7, color: nil, noteName: "D")
    ]
}
