// Soubor: Catalog_Theory.swift
import Foundation

struct TheoryDrills {
    
    static let findFSharp_DString = GuitarTask(
        timeRange: "0:15–0:20",
        title: "Analýza tóniny",
        description: "Hledej F# i na struně D (4. pražec).",
        pattern: [FretNote(string: 4, fret: 4, color: "root", noteName: "F#")]
    )
    
    static let findFSharp_EString = GuitarTask(
        timeRange: "0:15–0:20",
        title: "Analýza tóniny",
        description: "F# na tlustém E je tvůj domov.",
        pattern: MusicTheory.fSharpNote
    )
    
    static let findPowerChords = GuitarTask(
        timeRange: "0:15–0:20",
        title: "Analýza tóniny",
        description: "Zkus zahrát F# power chord.",
        pattern: [
            FretNote(string: 6, fret: 2, color: "root", noteName: "F#"),
            FretNote(string: 5, fret: 4, color: nil, noteName: "C#")
        ]
    )

    // --- NOVÉ ---

    static let findACDCChords = GuitarTask(
        timeRange: "0:15–0:20",
        title: "Analýza AC/DC",
        description: "Najdi akordy A, D, G na hmatníku."
    )
    
    static let findAllFSharp = GuitarTask(
        timeRange: "0:15–0:20",
        title: "Teorie - F#",
        description: "Najdi všechny tóny F# v prvních 5 polohách.",
        pattern: [
            FretNote(string: 6, fret: 2, color: "root", noteName: "F#"),
            FretNote(string: 4, fret: 4, color: "root", noteName: "F#"),
            FretNote(string: 1, fret: 2, color: "root", noteName: "F#")
        ]
    )
}
