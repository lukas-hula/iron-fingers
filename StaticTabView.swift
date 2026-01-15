//
//  StaticTabView.swift
//  Guitar progress
//

import SwiftUI

struct StaticTabView: View {
    let measures: [[TabNote]]
    
    // Konfigurace vzhledu (Guitar Pro styl)
    let stringSpacing: CGFloat = 16   // Rozestup strun
    let beatWidth: CGFloat = 60       // Šířka jedné doby (čtvrťové noty)
    let topMargin: CGFloat = 40       // Místo pro nožičky nahoře
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: true) {
            HStack(spacing: 0) {
                // 1. Panel "TAB" a "4/4"
                TabHeaderView(spacing: stringSpacing)
                
                // 2. Jednotlivé takty
                ForEach(0..<measures.count, id: \.self) { i in
                    MeasureRenderer(
                        notes: measures[i],
                        measureIndex: i + 1,
                        stringSpacing: stringSpacing,
                        beatWidth: beatWidth,
                        topMargin: topMargin
                    )
                }
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 10)
            .background(Color(red: 0.1, green: 0.1, blue: 0.12)) // Dark mode pozadí
            .cornerRadius(8)
        }
    }
}

// --- Vykreslovač jednoho taktu ---
struct MeasureRenderer: View {
    let notes: [TabNote]
    let measureIndex: Int
    let stringSpacing: CGFloat
    let beatWidth: CGFloat
    let topMargin: CGFloat
    
    // Převod plochého seznamu not na "sloupce" (akordy)
    var columns: [TabColumn] {
        var result: [TabColumn] = []
        var currentIndex = 0
        
        while currentIndex < notes.count {
            let currentNote = notes[currentIndex]
            
            // Pokud má nota duration 0, je to součást akordu -> hledáme další s 0
            // Pokud má duration > 0, je to nositel rytmu
            
            var chordNotes: [TabNote] = [currentNote]
            var rhythmDuration = currentNote.duration
            
            // Podíváme se dopředu, jestli následují další tóny se stejným časem (duration 0 v našem modelu)
            // POZNÁMKA: V datech musíme mít logiku: První nota akordu nese rytmus, ostatní mají 0.0
            // NEBO: Všechny mají stejný rytmus, ale my je musíme sloučit.
            
            // Zjednodušená logika pro naše data:
            // Seskupíme noty, které jdou po sobě a mají duration 0.0 (kromě poslední v akordu)
            // Pro účely tohoto rendereru předpokládejme, že data jsou zadána sekvenčně.
            
            // Lepší přístup pro vizualizaci:
            // Prostě vezmeme notu, vykreslíme ji.
            // Ale musíme vědět X pozici.
            
            // ZMĚNA STRATEGIE: Vykreslíme to "nota po notě", ale X pozici budeme posouvat
            // jen když nota má trvání.
            
            currentIndex += 1
        }
        return result
    }
    
    var body: some View {
        // Spočítáme šířku taktu (součet trvání všech not)
        // Pozor: Počítáme jen ty noty, které posouvají čas (duration > 0)
        let totalDuration = notes.filter { $0.duration > 0 }.reduce(0) { $0 + $1.duration }
        // Minimální šířka taktu (aby se vešly 4 doby)
        let measureWidth = max(totalDuration * beatWidth, 4 * beatWidth)
        
        ZStack(alignment: .topLeading) {
            
            // 1. Číslo taktu
            Text("\(measureIndex)")
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(.gray)
                .padding(.leading, 5)
            
            // 2. Struny (Linky)
            VStack(spacing: stringSpacing) {
                ForEach(0..<6) { _ in
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 1)
                }
            }
            .frame(width: measureWidth)
            .padding(.top, topMargin) // Posun dolů, aby bylo místo pro nožičky
            
            // 3. Svislá čára na konci taktu
            Rectangle()
                .fill(Color.white.opacity(0.5))
                .frame(width: 1, height: stringSpacing * 5 + 1)
                .offset(x: measureWidth, y: topMargin)
            
            // 4. Noty
            // Tady je klíč k úspěchu: Manualní výpočet X pozice
            NoteLayer(notes: notes, beatWidth: beatWidth, stringSpacing: stringSpacing, topMargin: topMargin)
        }
        .frame(width: measureWidth, height: (stringSpacing * 5) + topMargin + 20)
    }
}

// --- Vrstva s notami (Logika pozicování) ---
struct NoteLayer: View {
    let notes: [TabNote]
    let beatWidth: CGFloat
    let stringSpacing: CGFloat
    let topMargin: CGFloat
    
    var body: some View {
        GeometryReader { geo in
            // Vypočítáme pozice
            let positions = calculatePositions()
            
            ForEach(0..<notes.count, id: \.self) { i in
                let note = notes[i]
                let pos = positions[i]
                
                // Vykreslení elementu
                TabElementView(note: note)
                    .position(x: pos.x, y: topMargin + (CGFloat(note.string - 1) * stringSpacing))
                
                // Vykreslení nožičky (Stem) - jen pokud nese rytmus
                if note.duration > 0 && !note.isRest {
                    StemView(duration: note.duration)
                        .position(x: pos.x, y: topMargin - 15) // Nad osnovu
                }
            }
        }
    }
    
    // Funkce, která vrátí X souřadnici pro každou notu
    func calculatePositions() -> [CGPoint] {
        var result: [CGPoint] = []
        var currentX: CGFloat = 20 // Odsazení od začátku taktu
        
        for note in notes {
            // Přidáme pozici pro aktuální notu
            result.append(CGPoint(x: currentX, y: 0)) // Y řešíme ve View
            
            // Pokud nota má trvání, posuneme kurzor pro další notu.
            // Pokud má duration 0.0 (je součástí akordu), kurzor se NEPOSOUVÁ -> vykreslí se pod sebe
            if note.duration > 0 {
                currentX += CGFloat(note.duration) * beatWidth
            }
        }
        return result
    }
}

// --- Vzhled jedné noty / znaku ---
struct TabElementView: View {
    let note: TabNote
    
    var body: some View {
        ZStack {
            // Černé pozadí za číslem, aby nebyla vidět linka struny
            Color(red: 0.1, green: 0.1, blue: 0.12)
                .frame(width: 20, height: 14)
            
            if note.isRest {
                // Pomlka (uprostřed osnovy, ignorujeme string)
                Image(systemName: getRestIcon(duration: note.duration))
                    .foregroundColor(.gray)
                    .font(.system(size: 18))
                    .offset(y: -30) // Hack: Pomlky dáme doprostřed osnovy vizuálně
            } else {
                // Text noty (Číslo nebo X)
                Text(note.displayText)
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(note.isDeadNote ? Color.gray : Color.white)
                
                // Techniky (Bend, Slide)
                if note.technique == .bend {
                    Text("⤴")
                        .font(.caption2).foregroundColor(.blue)
                        .offset(y: -12)
                } else if note.technique == .slide {
                    Rectangle().fill(Color.white).frame(width: 15, height: 1)
                        .rotationEffect(.degrees(-45))
                        .offset(x: -10) // Spojnice zleva
                }
            }
        }
    }
    
    func getRestIcon(duration: Double) -> String {
        if duration >= 1.0 { return "music.quarternote.3" } // Symbol pro čtvrťovou
        return "music.note" // Symbol pro osminovou
    }
}

// --- Nožička noty (Rytmus) ---
struct StemView: View {
    let duration: Double
    
    var body: some View {
        VStack(spacing: 0) {
            // Svislá čára
            Rectangle()
                .fill(Color.gray)
                .frame(width: 1, height: 25)
            
            // Praporek pro osminy (pokud je duration 0.5 a méně)
            if duration <= 0.5 {
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: 8, height: 2)
                    .offset(x: 4, y: -25) // Praporek doprava
            }
        }
    }
}

// --- Levý panel (TAB + 4/4) ---
struct TabHeaderView: View {
    let spacing: CGFloat
    
    var body: some View {
        ZStack {
            // Linky
            VStack(spacing: spacing) {
                ForEach(0..<6) { _ in Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1) }
            }
            .frame(width: 40)
            .offset(y: 20) // Zarovnání s takty
            
            // Svislá tlustá čára
            Rectangle().fill(Color.white).frame(width: 2, height: spacing * 5 + 2)
                .offset(x: -18, y: 20)
            
            // Nápis TAB
            VStack(spacing: 2) {
                Text("T").font(.system(size: 12, weight: .bold, design: .serif))
                Text("A").font(.system(size: 12, weight: .bold, design: .serif))
                Text("B").font(.system(size: 12, weight: .bold, design: .serif))
            }
            .foregroundColor(.orange)
            .background(Color(red: 0.1, green: 0.1, blue: 0.12))
            .offset(y: 20)
            
            // 4/4
            VStack(spacing: -2) {
                Text("4").font(.system(size: 18, weight: .bold))
                Text("4").font(.system(size: 18, weight: .bold))
            }
            .foregroundColor(.white)
            .offset(x: 25, y: 20)
        }
        .frame(width: 60)
        .padding(.trailing, 10)
        .zIndex(1) // Aby byl vždy nahoře
    }
}
