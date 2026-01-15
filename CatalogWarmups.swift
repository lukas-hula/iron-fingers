// Soubor: Catalog_Warmups.swift
import Foundation

struct Warmups {
    
    // --- Původní ---
    static let chromatika90 = GuitarTask(
        timeRange: "0:00–0:05",
        title: "Chromatika (90 BPM)",
        description: "Prsty 1-2-3-4 na každé struně.",
        bpm: 90,
        pattern: MusicTheory.chromaticPattern,
        tabSequence: [
            TabNote(string: 6, fret: 2, duration: 1.0),
            TabNote(string: 6, fret: 2, duration: 1.0),
            TabNote(string: 5, fret: 4, duration: 1.0),
            TabNote(string: 5, fret: 0, duration: 1.0),
            TabNote(string: 5, fret: 4, duration: 1.0),
            TabNote(string: 5, fret: 2, duration: 1.0),
            TabNote(string: 5, fret: 0, duration: 1.0),
            TabNote(string: 6, fret: 2, duration: 2.0)
        ]
    )
    
    static let stopAndGoAm90 = GuitarTask(
        timeRange: "0:05–0:15",
        title: "Stop & Go (90 BPM)",
        description: "Am Pentatonika - širší rozhled.",
        bpm: 90,
        pattern: MusicTheory.amSurroundingPattern
    )

    // --- NOVÉ (Oprava chyb) ---
    
    static let chromatika95 = GuitarTask(
        timeRange: "0:00–0:05",
        title: "Chromatika (95 BPM)",
        description: "16tiny přes všechny struny.",
        bpm: 95,
        pattern: MusicTheory.chromaticPattern
    )
    
    static let stopAndGoAm95 = GuitarTask(
        timeRange: "0:05–0:15",
        title: "Stop & Go (95 BPM)",
        description: "Těžší verze - stabilita.",
        bpm: 95,
        pattern: MusicTheory.amSurroundingPattern
    )
    
    static let bendDrill = GuitarTask(
        timeRange: "0:00–0:05",
        title: "Bend ladění",
        description: "Na struně G, 7. pražec. Ladit čistě k tónu E.",
        pattern: MusicTheory.bendPattern
    )
    
    static let bluesScaleOctave = GuitarTask(
        timeRange: "0:00–0:05",
        title: "Blues Scale v oktávě",
        description: "Stupnice od 5. a pak od 17. pražce.",
        pattern: MusicTheory.bluesScalePattern
    )
    
    static let legatoSpeed = GuitarTask(
        timeRange: "0:00–0:05",
        title: "Legato Speed",
        description: "Hammer-ony a pull-offy. Střídej 5. a 7. pražec.",
        pattern: MusicTheory.legatoPattern
    )
    
    static let akcenty100 = GuitarTask(
        timeRange: "0:00–0:05",
        title: "Akcenty (100 BPM)",
        description: "Hraj 16tiny. První tón doby zdůrazni.",
        bpm: 100,
        pattern: MusicTheory.chromaticPattern
    )
}
