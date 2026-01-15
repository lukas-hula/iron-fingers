//
//  Models.swift
//  Guitar progress
//

import Foundation

// MARK: - Core Models

struct CampDay: Identifiable {
    let id = UUID()
    let date: Date
    let scenario: DayScenario
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d. M."
        return formatter.string(from: date)
    }
    
    var isLocked: Bool {
        let limitDate = Calendar.current.date(byAdding: .day, value: 2, to: Date())!
        return date > limitDate
    }
    
    var isPast: Bool {
        return date < Calendar.current.startOfDay(for: Date())
    }
}

struct FretNote: Identifiable, Hashable, Codable {
    let id = UUID()
    let string: Int // 1 = tenké E, 6 = tlusté E
    let fret: Int
    let color: String? // "root" = červená, "blue" = modrá, "scale" = šedá/výchozí
    let noteName: String
}

enum GuitarTechnique: String, CaseIterable, Codable {
    case none = ""
    case slide = "S"
    case hammer = "H"
    case pull = "P"
    case bend = "B"
    case vibrato = "~"
    case slideLegato = "sl."
    case grace = "/"     // Rychlý nájezd (Grace note)
}

struct TabNote: Identifiable, Hashable, Codable {
    let id = UUID()
    let string: Int      // 1-6
    let fret: Int
    let duration: Double // 1.0 = jedna doba (čtvrťová), 0.5 = půl doby (osminová)
    var technique: GuitarTechnique = .none // Výchozí je nic
    
    var displayText: String {
        if fret == -1 { return "X" }
        if fret == -2 { return "" } // Pomlka nemá číslo
        return "\(fret)"
    }

    var isRest: Bool { fret == -2 }
    var isDeadNote: Bool { fret == -1 }
}

struct DayScenario {
    let name: String
    let tasks: [GuitarTask]
}

struct UserProfile: Codable, Equatable {
    var nickname: String
    var avatarSystemName: String // Název SF Symbolu (např. "guitars.fill")
    var level: Int
    var xp: Int // Zkušenostní body za splněné úkoly
    var bio: String // Např. "Hraju na Gibson Les Paul"
    
    // Vypočítaná vlastnost pro název levelu
    var rankTitle: String {
        switch level {
        case 1...5: return "Garage Rookie"
        case 6...15: return "Pub Performer"
        case 16...30: return "Club Headliner"
        case 31...50: return "Festival God"
        default: return "Iron Finger Legend"
        }
    }
}

struct Guitar: Identifiable, Codable {
    var id = UUID()
    var name: String            // Např. "Fender Stratocaster"
    var lastRestringDate: Date  // Kdy jsi naposledy měnil struny
    
    // Vypočítá stáří strun ve dnech
    var daysSinceRestring: Int {
        Calendar.current.dateComponents([.day], from: lastRestringDate, to: Date()).day ?? 0
    }
    
    // Barva podle stáří strun (Zelená = nové, Červená = staré)
    var stringStatusColor: String {
        switch daysSinceRestring {
        case 0...30: return "green"  // Čerstvé
        case 31...90: return "orange" // Ujdou
        default: return "red"        // Mrtvé
        }
    }
}

// MARK: - Pro Tab & New Logic Models

struct TabColumn: Identifiable {
    let id = UUID()
    let notes: [TabNote] // Noty, které znějí v tento jeden moment (akord)
    let duration: Double // Délka trvání tohoto momentu (např. 0.5 pro osminu)
}

// Typ délky noty (pro vykreslení nožiček)
enum NoteDuration: Double, Codable, Hashable {
    case whole = 4.0
    case half = 2.0
    case quarter = 1.0
    case eighth = 0.5
    case sixteenth = 0.25
}

// Speciální artikulace
struct Articulation: Codable, Hashable {
    var accent: Bool = false   // >
    var staccato: Bool = false // .
    var palmMute: Bool = false // P.M.
    var letRing: Bool = false  // let ring
}

// Jedna nota na konkrétní struně (OPRAVENO: var id)
struct NoteString: Identifiable, Codable, Hashable {
    var id = UUID() // Musí být VAR pro Codable
    var string: Int // 1-6
    var fret: Int   // -1 = X (Dead note), -2 = Pomlka
    var bend: BendType? = nil      // Typ šipky
    var bendAmount: String? = nil  // Text: "full", "1/2", "1/4"
    var hammerOn: Bool = false
    var slide: Bool = false
}

// UDÁLOST (OPRAVENO: var id)
struct TabEvent: Identifiable, Codable, Hashable {
    var id = UUID() // Musí být VAR pro Codable
    
    // Kdy se to stane v taktu (0.0 = začátek, 1.5 = druhá doba a půl)
    var position: Double
    
    // Jak dlouho to trvá (pro nožičky)
    var duration: NoteDuration
    
    // Jaké noty hrají (může být prázdné = pomlka)
    var notes: [NoteString]
    
    // Dekorace nad osnovou
    var chordName: String? // "E5", "Am"
    var text: String?      // "full", "sl."
    
    // Artikulace
    var articulation: Articulation = Articulation()
}

// NOVÉ: Pomocná struktura pro taktové označení (náhrada za tuple)
struct TimeSignature: Codable, Hashable {
    var top: Int    // např. 4
    var bottom: Int // např. 4
}

// TAKT (OPRAVENO: var id, TimeSignature)
struct TabMeasure: Identifiable, Codable, Hashable {
    var id = UUID() // Musí být VAR
    var timeSignature: TimeSignature // Struktura místo (Int, Int)
    var events: [TabEvent]
    var measureIndex: Int
}

// MARK: - Main Guitar Task (Universal)

struct GuitarTask: Identifiable, Hashable, Codable {
    var id = UUID() // Změněno na var pro jistotu u Codable
    let timeRange: String
    let title: String
    let description: String
    var bpm: Int? = nil
    
    var pattern: [FretNote]? = nil // Statický hmatník (tečky)
    
    // Data pro starou tabulaturu
    var tabSequence: [TabNote]? = nil
    var staticTab: [[TabNote]]? = nil
    
    // NOVÉ: Data pro PRO tabulaturu (Guitar Pro styl)
    var measures: [TabMeasure]? = nil
    
    var audioFileName: String? = nil
    
    // Automatický výpočet pro AutoScroll (používá stará data, pokud nejsou nová)
    var playbackSequence: [TabNote]? {
        if let staticData = staticTab {
            return staticData.flatMap { $0 }
        }
        return tabSequence
    }
}

// Struktura pro kompatibilitu (můžeš ji nechat, ale doporučuji používat GuitarTask)
struct ProGuitarTask: Identifiable {
    let id = UUID()
    let title: String
    let bpm: Int
    let measures: [TabMeasure]
}

enum BendType: String, Codable, Hashable {
    case normal     // Klasický bend nahoru (Arrow Up)
    case release    // Bend a návrat dolů (Arrow Up & Down)
}
