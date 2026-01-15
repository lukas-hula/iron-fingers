// Soubor: Catalog_Songs.swift
import Foundation

struct Songs {
    
    static let backInBlack = GuitarTask(
            timeRange: "0:00–0:15",
            title: "Back in Black (Intro)",
            description: "Legenda. Pozor na 'mute' údery a přesný rytmus.",
            bpm: 92,
            measures: [
                // --- TAKT 1 ---
                // X, Pomlka, X, Pomlka, E5, D5
                TabMeasure(timeSignature: TimeSignature(top: 4, bottom: 4), events: [
                    // 1. Doba: X (Osmina)
                    TabEvent(position: 0.0, duration: .quarter, notes: [
                        NoteString(string: 1, fret: -1),
                        NoteString(string: 2, fret: -1),
                        NoteString(string: 3, fret: -1),
                        NoteString(string: 4, fret: -1)
                    ]),
                    TabEvent(position: 1.0, duration: .quarter, notes: [
                        NoteString(string: 6, fret: -1),
                        NoteString(string: 5, fret: -1),
                        NoteString(string: 4, fret: -1),
                        NoteString(string: 3, fret: -1)
                    ]),
                    TabEvent(position: 2.0, duration: .quarter, notes: [
                        NoteString(string: 1, fret: -1),
                        NoteString(string: 2, fret: -1),
                        NoteString(string: 3, fret: -1),
                        NoteString(string: 4, fret: -1)
                    ]),
                    TabEvent(position: 3.0, duration: .quarter, notes: [
                        NoteString(string: 6, fret: -1),
                        NoteString(string: 5, fret: -1),
                        NoteString(string: 4, fret: -1),
                        NoteString(string: 3, fret: -1)
                    ])
                ], measureIndex: 1),
                // --- TAKT 2 ---
                // X, Pomlka, X, Pomlka, E5, D5
                TabMeasure(timeSignature: TimeSignature(top: 4, bottom: 4), events: [
                    // 1. Doba: X (Osmina)
                    TabEvent(position: 0.0, duration: .quarter, notes: [
                        NoteString(string: 1, fret: -1),
                        NoteString(string: 2, fret: -1),
                        NoteString(string: 3, fret: -1),
                        NoteString(string: 4, fret: -1)
                    ]),
                    TabEvent(position: 1.0, duration: .quarter, notes: [
                        NoteString(string: 6, fret: -1),
                        NoteString(string: 5, fret: -1),
                        NoteString(string: 4, fret: -1),
                        NoteString(string: 3, fret: -1)
                    ]),
                    // 3. Doba: E5 Akord (Akcent) - Čtvrťová
                    TabEvent(position: 2.0, duration: .half, notes: [])
                ], measureIndex: 2),
                
                // --- TAKT 3 ---
                TabMeasure(timeSignature: TimeSignature(top: 4, bottom: 4), events: [
                    // 1. Doba: Akord E5 (čtvrťová nota s akcentem)
                    TabEvent(position: 0.0, duration: .quarter, notes: [
                        NoteString(string: 6, fret: 0),
                        NoteString(string: 5, fret: 2),
                        NoteString(string: 4, fret: 2)
                    ], chordName: "E5", articulation: Articulation(accent: true)),
                    
                    // 2. Doba: Osminová pomlka (vytvoří mezeru před dalším akordem)
                    TabEvent(position: 1.0, duration: .eighth, notes: []),
                    
                    // 2.5 Doba: První úder D5 (osmina)
                    TabEvent(position: 1.5, duration: .sixteenth, notes: [
                        NoteString(string: 4, fret: 0),
                        NoteString(string: 3, fret: 2),
                        NoteString(string: 2, fret: 3)
                    ], chordName: "D5"),
                    
                    // 3. Doba: Dva rychlé údery D5 (šestnáctiny)
                    TabEvent(position: 1.75, duration: .sixteenth, notes: [
                        NoteString(string: 4, fret: 0), NoteString(string: 3, fret: 2), NoteString(string: 2, fret: 3)
                    ]),
                    TabEvent(position: 2.0, duration: .quarter, notes: [
                        NoteString(string: 4, fret: 0), NoteString(string: 3, fret: 2), NoteString(string: 2, fret: 3)
                    ], articulation: Articulation(accent: true)),
                    
                    // 3.5 Doba: Osminová pomlka před A5
                    TabEvent(position: 3.0, duration: .eighth, notes: []),
                    
                    // 4. Doba: Dva údery A5 (osminy)
                    TabEvent(position: 3.5, duration: .sixteenth, notes: [
                        NoteString(string: 5, fret: 0), NoteString(string: 4, fret: 2), NoteString(string: 3, fret: 2)
                    ], chordName: "A5"),
                    TabEvent(position: 3.75, duration: .sixteenth, notes: [
                        NoteString(string: 5, fret: 0), NoteString(string: 4, fret: 2), NoteString(string: 3, fret: 2)
                    ])
                ], measureIndex: 3),
                
                // --- TAKT 4 ---
                // E5, D5, A5 (Riff)
                TabMeasure(timeSignature: TimeSignature(top: 4, bottom: 4), events: [
                    // 1. Doba: Čtvrťová pomlka (svislá čára pod osnovou)
                    TabEvent(position: 0.0, duration: .quarter, notes: [
                        NoteString(string: 5, fret: 0),
                        NoteString(string: 4, fret: 2),
                        NoteString(string: 3, fret: 2)
                    ], chordName: "A5"),
                    
                    // 2. Doba: Osminová pomlka (tvar "L" s jedním praporkem)
                    TabEvent(position: 1.0, duration: .quarter, notes: []),
                    
                    // 2. Doba: Osminová pomlka (tvar "L" s jedním praporkem)
                    TabEvent(position: 2.0, duration: .sixteenth, notes: []),
                    
                    // 2.25 Doba: Začátek vyhrávky - tón G na 3. pražci (tenká e struna)
                    TabEvent(position: 2.25, duration: .sixteenth, notes: [
                        NoteString(string: 1, fret: 3)
                    ]),
                    
                    // 2.5 Doba: Prázdná struna e (0)
                    TabEvent(position: 2.5, duration: .sixteenth, notes: [
                        NoteString(string: 1, fret: 0)
                    ]),
                    
                    // 2.75 Doba: Tón D na 3. pražci (struna B)
                    TabEvent(position: 2.75, duration: .sixteenth, notes: [
                        NoteString(string: 2, fret: 3)
                    ]),
                    
                    // 3.0 Doba: Prázdná struna B (0)
                    TabEvent(position: 3.0, duration: .sixteenth, notes: [
                        NoteString(string: 2, fret: 0)
                    ]),
                    
                    // 3.25 Doba: Tón A na 2. pražci (struna G) s vytažením (bend)
                    TabEvent(position: 3.25, duration: .eighth, notes: [
                        NoteString(string: 3, fret: 2, bend: .release, bendAmount: "full")
                    ]),
                    
                    // 3.75 Doba: Uvolnění a prázdná struna G (0)
                    TabEvent(position: 3.75, duration: .sixteenth, notes: [
                        NoteString(string: 3, fret: 0)
                    ])
                ], measureIndex: 4),
                
                 // --- TAKT 5 ---
                 // Opakování riffu s jiným koncem
                 TabMeasure(timeSignature: TimeSignature(top: 4, bottom: 4), events: [
                     // E5
                     TabEvent(position: 0.0, duration: .quarter, notes: [
                         NoteString(string: 6, fret: 0), NoteString(string: 5, fret: 2), NoteString(string: 4, fret: 2)
                     ], chordName: "E5", articulation: Articulation(accent: true)),
                     
                     // D5
                     TabEvent(position: 1.5, duration: .quarter, notes: [
                          NoteString(string: 4, fret: 0), NoteString(string: 3, fret: 2), NoteString(string: 2, fret: 3)
                     ], chordName: "D5", articulation: Articulation(accent: true)),
                     
                     // A5
                     TabEvent(position: 2.5, duration: .quarter, notes: [
                         NoteString(string: 5, fret: 0), NoteString(string: 4, fret: 2), NoteString(string: 3, fret: 2)
                     ], chordName: "A5", articulation: Articulation(accent: true))
                 ], measureIndex: 5)
            ]
        )
    
    // --- NOVÉ ---
    
    static let sweetChildIntro = GuitarTask(
        timeRange: "0:05–0:15",
        title: "Intro Sweet Child O' Mine",
        description: "Pomalu, čistě. Pozor na přeskoky strun.",
        bpm: 80
    )
    
    static let crazyTrainVerse = GuitarTask(
        timeRange: "0:05–0:15",
        title: "Crazy Train Sloka",
        description: "Riff pod slokou (Palm Muting na A struně).",
        bpm: 95
    )
    
    static let wantedDeadOrAlive = GuitarTask(
        timeRange: "0:05–0:15",
        title: "Wanted Dead or Alive",
        description: "Úvodní vybrnkávání. Nech tóny znít přes sebe (Let ring)."
    )
}
