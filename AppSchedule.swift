//
//  App_Schedule.swift
//  Guitar progress
//

import Foundation

struct AppSchedule {
    
    static let fullTrainingPlan: [String: DayScenario] = [
        
        "8. 1.": DayScenario(name: "Rytmický start", tasks: [
            Warmups.chromatika90,
            Warmups.stopAndGoAm90,
            // Pokud je úkol unikátní, klidně ho nech "inline":
            GuitarTask(
                timeRange: "0:05–0:15",
                title: "Stop & Go (90 BPM)",
                description: "Hraj A moll pentatoniku.",
                bpm: 90,
                pattern: MusicTheory.amSurroundingPattern,
                tabSequence: [ /* ... dlouhá tabulatura ... */ ],
                staticTab: [ /* ... dlouhá tabulatura ... */ ]
            )
        ]),
        
        "9. 1.": DayScenario(name: "Hard Rock Fundamentals", tasks: [
            Warmups.chromatika90,
            Songs.backInBlack,
            TheoryDrills.findFSharp_DString
        ]),
        
        "10. 1.": DayScenario(name: "Rytmická příprava", tasks: [
            // Můžeme změnit popisek u existujícího úkolu pomocí Swiftu, aniž bychom ho přepisovali:
            {
                var task = Warmups.chromatika90
                // task.description = "Uvolni zápěstí." // (Vyžadovalo by změnu let na var v modelu)
                return task
            }(),
            
            GuitarTask(timeRange: "0:05–0:15", title: "Stop & Go (Extended)", description: "Dnes zkus hrát pentatoniku přes více poloh.", bpm: 90, pattern: MusicTheory.amSurroundingPattern),
            
            TheoryDrills.findPowerChords
        ]),
        
        "11. 1.": DayScenario(name: "Rytmický start", tasks: [
            Warmups.chromatika90,
            Warmups.stopAndGoAm90,
            TheoryDrills.findFSharp_EString
        ]),
        
        "12. 1.": DayScenario(name: "Slashův styl", tasks: [
            GuitarTask(timeRange: "0:00–0:05", title: "Bend ladění", description: "Na struně G, 7. pražec.", pattern: MusicTheory.bendPattern),
            GuitarTask(timeRange: "0:05–0:15", title: "Sólo Knockin' on Heaven's Door", description: "Hraj první 4 takty sóla.", bpm: 65),
            GuitarTask(timeRange: "0:15–0:20", title: "Hledání tóniky", description: "Najdi základní tón na struně E.")
        ]),
        
        "13. 1.": DayScenario(name: "Riff Master", tasks: [
            GuitarTask(timeRange: "0:00–0:05", title: "Palm Muting (90 BPM)", description: "Na struně E hraj osminy.", bpm: 90),
            GuitarTask(timeRange: "0:05–0:15", title: "Crazy Train Riff (90 BPM)", description: "Hlavní riff.", bpm: 90),
            GuitarTask(timeRange: "0:15–0:20", title: "Akordový rozklad", description: "Power akordy F#5, A5, E5, D5.")
        ]),
        
        "14. 1.": DayScenario(name: "Blues Essentials", tasks: [
            GuitarTask(timeRange: "0:00–0:05", title: "Blues Scale A moll", description: "Nauč se polohu s Blue note.", pattern: MusicTheory.bluesScalePattern),
            GuitarTask(timeRange: "0:05–0:15", title: "Improvizace (3 tóny)", description: "Vyber si jen tóny A, C, D.", pattern: [FretNote(string: 6, fret: 5, color: "root", noteName: "A"), FretNote(string: 6, fret: 8, color: nil, noteName: "C"), FretNote(string: 5, fret: 5, color: nil, noteName: "D")]),
            GuitarTask(timeRange: "0:15–0:20", title: "Poslech", description: "Najdi si na YouTube „B.B. King solo“.")
        ]),
        
        "15. 1.": DayScenario(name: "Bon Jovi / Legato", tasks: [
            GuitarTask(timeRange: "0:00–0:05", title: "Legato Drill", description: "Střídej 5. a 7. pražec na struně G.", pattern: MusicTheory.legatoPattern),
            GuitarTask(timeRange: "0:05–0:15", title: "Livin' on a Prayer", description: "Vyhrávka v refrénu.", bpm: 70),
            GuitarTask(timeRange: "0:15–0:20", title: "Pinch Harmonics", description: "Zkus „písknout“ tón.")
        ]),
        
        "16. 1.": DayScenario(name: "Speed Day (+5 BPM)", tasks: [
            GuitarTask(timeRange: "0:00–0:05", title: "Speed Sprint (95 BPM)", description: "Chromatika 4 tóny a STOP.", bpm: 95, pattern: MusicTheory.chromaticPattern),
            GuitarTask(timeRange: "0:05–0:15", title: "16tinová výdrž (95 BPM)", description: "16tiny na prázdném E.", bpm: 95),
            GuitarTask(timeRange: "0:15–0:20", title: "Zápis progresu", description: "Zapiš si svůj rekord.")
        ]),
        
        "17. 1.": DayScenario(name: "Jam & Relax", tasks: [
            GuitarTask(timeRange: "0:00–0:05", title: "Free Play", description: "Hraj cokoli, co tě napadne."),
            GuitarTask(timeRange: "0:05–0:15", title: "Improvizace Am", description: "Pusť si rockový podklad.", pattern: MusicTheory.amSurroundingPattern),
            GuitarTask(timeRange: "0:15–0:20", title: "Reflexe", description: "Co ti tento týden nešlo?")
        ]),
        "18. 1.": DayScenario(name: "Rytmická kotva", tasks: [
            Warmups.chromatika95,
            Warmups.stopAndGoAm95,
            TheoryDrills.findACDCChords
        ]),
        
        "19. 1.": DayScenario(name: "Slash – Vibrato", tasks: [
            Warmups.bendDrill,
            Songs.sweetChildIntro,
            GuitarTask(timeRange: "0:15–0:20", title: "Rocková balada", description: "Zkus si zabroukat melodii.")
        ]),
        
        "20. 1.": DayScenario(name: "Riff Master II", tasks: [
            GuitarTask(timeRange: "0:00–0:05", title: "Palm Muting (95 BPM)", description: "Zrychlujeme.", bpm: 95),
            Songs.crazyTrainVerse,
            TheoryDrills.findAllFSharp
        ]),
        
        "21. 1.": DayScenario(name: "Blues & Skluzy", tasks: [
            Warmups.bluesScaleOctave,
            GuitarTask(timeRange: "0:05–0:15", title: "Slidy (Skluzy)", description: "Cvič přechod mezi boxy.", pattern: MusicTheory.amSurroundingPattern),
            GuitarTask(timeRange: "0:15–0:20", title: "Blues doprovod", description: "Boogie-woogie v A.")
        ]),
        
        "22. 1.": DayScenario(name: "Bon Jovi II", tasks: [
            Warmups.legatoSpeed,
            Songs.wantedDeadOrAlive,
            GuitarTask(timeRange: "0:15–0:20", title: "Ucho", description: "Poznej Dur vs. Moll.")
        ]),
        
        "23. 1.": DayScenario(name: "Speed Day (100 BPM!)", tasks: [
            Warmups.akcenty100,
            GuitarTask(timeRange: "0:05–0:15", title: "Rychlostní špičky", description: "5 tónů extrémně rychle.", bpm: 100),
            GuitarTask(timeRange: "0:15–0:20", title: "Kontrola uvolnění", description: "Hlídej si uvolněné rameno.", bpm: 100)
        ]),
        
        "24. 1.": DayScenario(name: "LEKCE S UČITELEM", tasks: [
            // Zde recyklujeme existující úkoly s upravenými popisky
            GuitarTask(timeRange: "Focus", title: "Předveď Crazy Train", description: "Na 100 BPM.", bpm: 100),
            GuitarTask(timeRange: "Focus", title: "Stop & Go", description: "Ukaž stabilitu.", bpm: 100, pattern: MusicTheory.amSurroundingPattern),
            GuitarTask(timeRange: "Question", title: "Konzultace", description: "Zeptej se na zápěstí.")
        ])
    ]
}
