//
//  ProTabRenderer.swift
//  Guitar progress
//

import SwiftUI

struct ProTabRenderer: View {
    let measures: [TabMeasure]
    
    // Designové konstanty
    let stringSpacing: CGFloat = 13
    let topMargin: CGFloat = 35
    let measuresPerPage = 4
    
    var body: some View {
        // Získáme rozměry obrazovky
        GeometryReader { screenGeo in
            let screenWidth = screenGeo.size.width
            // Vypočítáme šířku pro noty (Odečteme levý panel 55 a paddingy)
            let noteContentWidth = screenWidth - 55 - 20
            
            ZStack {
                // Tmavé pozadí všude
                Color(red: 0.1, green: 0.1, blue: 0.12).ignoresSafeArea()
                
                // Hlavní stránkovač
                TabView {
                    ForEach(0..<totalPages, id: \.self) { pageIndex in
                        // Zde je ten trik: ScrollView uvnitř stránky
                        // Zajistí, že obsah začne nahoře a půjde posouvat, pokud se nevejde
                        ScrollView(.vertical, showsIndicators: false) {
                            
                            VStack(spacing: 0) {
                                // Načteme takty pro tuto stránku
                                let pageMeasures = getMeasures(for: pageIndex)
                                
                                ForEach(pageMeasures) { measure in
                                    MeasureRow(
                                        measure: measure,
                                        contentWidth: noteContentWidth,
                                        stringSpacing: stringSpacing,
                                        topMargin: topMargin
                                    )
                                }
                                
                                // Mezera dole
                                Spacer(minLength: 40)
                                
                                // Číslování stránek
                                if totalPages > 1 {
                                    Text("Strana \(pageIndex + 1) / \(totalPages)")
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                        .padding(.bottom, 20)
                                }
                            }
                            .padding(.top, 20)
                            .padding(.horizontal, 10)
                            // Toto zajistí, že VStack roztáhne ScrollView na šířku
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
    }
    
    // --- Logika stránkování ---
    var totalPages: Int {
        if measures.isEmpty { return 1 }
        let count = Double(measures.count)
        let perPage = Double(measuresPerPage)
        return Int(ceil(count / perPage))
    }
    
    func getMeasures(for pageIndex: Int) -> [TabMeasure] {
        let startIndex = pageIndex * measuresPerPage
        // Ochrana proti indexu mimo pole
        if startIndex >= measures.count { return [] }
        
        let endIndex = min(startIndex + measuresPerPage, measures.count)
        return Array(measures[startIndex..<endIndex])
    }
}

// --- ZBYTEK KÓDU (Komponenty) ---
// (Zde se nic nemění, ale pro jistotu přikládám, aby to fungovalo copy-paste)

struct MeasureRow: View {
    let measure: TabMeasure
    let contentWidth: CGFloat
    let stringSpacing: CGFloat
    let topMargin: CGFloat
    
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            if measure.measureIndex == 1 {
                FullHeaderPanel(spacing: stringSpacing, topMargin: topMargin)
            } else {
                SimpleStartBar(spacing: stringSpacing, topMargin: topMargin, measureIndex: measure.measureIndex)
            }
            
            MeasureContent(
                measure: measure,
                width: contentWidth,
                stringSpacing: stringSpacing,
                topMargin: topMargin
            )
            .frame(width: contentWidth, height: topMargin + (stringSpacing * 5) + 35)
        }
    }
}

struct MeasureContent: View {
    let measure: TabMeasure
    let width: CGFloat
    let stringSpacing: CGFloat
    let topMargin: CGFloat
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            
            // 1. Linky (Zůstává stejné)
            VStack(spacing: stringSpacing) {
                ForEach(0..<6) { _ in Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1) }
            }
            .frame(width: width).offset(y: topMargin)
            
            // 2. Grid (Zůstává stejné)
            ForEach(0..<4) { i in
                Rectangle().fill(Color.white.opacity(0.05))
                    .frame(width: 1, height: stringSpacing * 5)
                    .offset(x: (CGFloat(i) / 4.0) * (width - 30) + 15, y: topMargin)
            }
            
            // 3. Konec taktu (Zůstává stejné)
            Rectangle().fill(Color.white.opacity(0.5))
                .frame(width: 1, height: stringSpacing * 5 + 1)
                .offset(x: width - 1, y: topMargin)
            
            // 4. Události (Noty, čísla, bendy)
            ForEach(measure.events) { event in
                let xPosition = (CGFloat(event.position) / 4.0) * (width - 30) + 15
                EventView(
                    event: event,
                    x: xPosition,
                    stringSpacing: stringSpacing,
                    topMargin: topMargin
                )
            }
            LegatoView(
                measure: measure,
                width: width,
                stringSpacing: stringSpacing,
                topMargin: topMargin
            )
            SlideView(
                measure: measure,
                width: width,
                stringSpacing: stringSpacing,
                topMargin: topMargin
            )
            RhythmBeamView(
                measuresEvents: measure.events,
                width: width,
                stringSpacing: stringSpacing,
                topMargin: topMargin
            )
        }
    }
}

struct EventView: View {
    let event: TabEvent
    let x: CGFloat
    let stringSpacing: CGFloat
    let topMargin: CGFloat
    
    var body: some View {
        ZStack {
            // A. Dekorace NAD osnovou
            Group {
                if let chord = event.chordName {
                    Text(chord)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .position(x: x, y: topMargin - 25)
                }
                
                if event.articulation.accent {
                    Text(">")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .position(x: x, y: topMargin - 10)
                }
                
                if let text = event.text {
                    Text(text)
                        .font(.caption2).italic()
                        .foregroundColor(.white)
                        .position(x: x, y: topMargin - 18)
                }
            }
            
            // B. NOTY a POMLKY
            if event.notes.isEmpty {
                // --- POMLKY (Nová logika) ---
                RestView(duration: event.duration)
                    .position(x: x, y: topMargin + (stringSpacing * 2.5)) // Výchozí střed
            } else {
                // --- NOTY ---
                ForEach(event.notes) { note in
                    let y = topMargin + CGFloat(note.string - 1) * stringSpacing
                    
                    Rectangle()
                        .fill(Color(red: 0.1, green: 0.1, blue: 0.12))
                        .frame(width: 18, height: 12)
                        .position(x: x, y: y)
                    
                    Text(note.fret == -1 ? "X" : "\(note.fret)")
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(note.fret == -1 ? .gray : .white)
                        .position(x: x, y: y)
                    
                    if let bendType = note.bend {
                        BendArrowView(type: bendType, label: note.bendAmount)
                            .offset(x: 14, y: -16)
                            .position(x: x, y: y)
                    }
                }
            }
            
            // C. RYTMUS (Nožičky)
            if event.duration.rawValue <= 1.0 {
                let stemHeight: CGFloat = 22 // Jednotná výška nožičky
                let gap: CGFloat = 6         // Jednotná mezera od spodní linky (vše v řadě)
                let stemYStart = topMargin + (stringSpacing * 5) + gap
                
                // Hlavní nožička (svislá čára)
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: 1, height: stemHeight)
                    .position(x: x, y: stemYStart + (stemHeight/2))
            }
        }
    }
}

// --- Bend Arrow ---
struct BendArrowView: View {
    let type: BendType
    let label: String?
    let peakPoint = CGPoint(x: 25, y: 0)
    let endPoint = CGPoint(x: 35, y: 15)
    let arrowColor = Color.gray
    let lineWidth: CGFloat = 1.5
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            ZStack {
                BendUpShape(endPoint: peakPoint).stroke(arrowColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                ArrowHeadShape(pointingUp: true).fill(arrowColor).frame(width: 6, height: 5).position(peakPoint).offset(y: -0.5)
            }
            if type == .release {
                ZStack {
                    BendReleaseShape(startPoint: peakPoint, endPoint: endPoint).stroke(arrowColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    ArrowHeadShape(pointingUp: false).fill(arrowColor).frame(width: 6, height: 5).position(endPoint).offset(y: 0.5)
                }
            }
            if let text = label {
                Text(text).font(.system(size: 8, weight: .bold)).foregroundColor(.white).position(x: peakPoint.x, y: peakPoint.y - 10)
            }
        }
        .frame(width: 40, height: 25)
    }
}

struct BendUpShape: Shape {
    let endPoint: CGPoint
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let startPoint = CGPoint(x: 0, y: 25)
        path.move(to: startPoint)
        path.addQuadCurve(to: endPoint, control: CGPoint(x: endPoint.x, y: startPoint.y))
        return path
    }
}

struct BendReleaseShape: Shape {
    let startPoint: CGPoint
    let endPoint: CGPoint
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: startPoint)
        path.addQuadCurve(to: endPoint, control: CGPoint(x: endPoint.x + 4, y: startPoint.y))
        return path
    }
}

struct ArrowHeadShape: Shape {
    let pointingUp: Bool
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width; let h = rect.height
        if pointingUp {
            path.move(to: CGPoint(x: w/2, y: 0)); path.addLine(to: CGPoint(x: w, y: h)); path.addLine(to: CGPoint(x: 0, y: h))
        } else {
            path.move(to: CGPoint(x: 0, y: 0)); path.addLine(to: CGPoint(x: w, y: 0)); path.addLine(to: CGPoint(x: w/2, y: h))
        }
        path.closeSubpath()
        return path
    }
}

// --- Headers ---
struct FullHeaderPanel: View {
    let spacing: CGFloat
    let topMargin: CGFloat
    var body: some View {
        ZStack(alignment: .topLeading) {
            VStack(spacing: spacing) { ForEach(0..<6) { _ in Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1) } }
                .frame(width: 50).offset(y: topMargin)
            Rectangle().fill(Color.white).frame(width: 2, height: spacing * 5 + 2).offset(x: 2, y: topMargin)
            let centerOfStaff = topMargin + (spacing * 2.5)
            VStack(spacing: 2) {
                Text("T").font(.system(size: 11, weight: .bold, design: .serif))
                Text("A").font(.system(size: 11, weight: .bold, design: .serif))
                Text("B").font(.system(size: 11, weight: .bold, design: .serif))
            }.foregroundColor(.orange).background(Color(red: 0.1, green: 0.1, blue: 0.12)).position(x: 25, y: centerOfStaff)
            VStack(spacing: -2) {
                Text("4").font(.system(size: 16, weight: .bold))
                Text("4").font(.system(size: 16, weight: .bold))
            }.foregroundColor(.white).position(x: 42, y: centerOfStaff)
        }.frame(width: 55)
    }
}

struct SimpleStartBar: View {
    let spacing: CGFloat
    let topMargin: CGFloat
    let measureIndex: Int
    var body: some View {
        ZStack(alignment: .topLeading) {
            VStack(spacing: spacing) { ForEach(0..<6) { _ in Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1) } }
                .frame(width: 20).offset(y: topMargin)
            Rectangle().fill(Color.white).frame(width: 2, height: spacing * 5 + 2).offset(x: 10, y: topMargin)
            Text("\(measureIndex)").font(.caption2).foregroundColor(.gray).position(x: 10, y: topMargin - 12)
        }.frame(width: 30)
    }
}

struct RestView: View {
    let duration: NoteDuration
    
    var body: some View {
        Group {
            switch duration {
            case .half:
                // PŮLOVÁ: Obdélníček ležící na lince
                // Tento tvar se vkládá do středu, ale opticky musí "ležet" na lince pod středem
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: 14, height: 6)
                    .offset(y: -3) // Posun nahoru, aby ležel na lince pod ním
                
            case .quarter:
                // ČTVRŤOVÁ (Squada): Ten "klikyhák"
                // Podle vašeho screenu má být přesně uprostřed osnovy.
                Image(systemName: "music.note")
                    .font(.system(size: 28)) // Větší velikost, aby byla výrazná
                    .foregroundColor(.gray)
                    // ZDE JSME ODSTRANILI OFFSET.
                    // Protože rodič (EventView) tuto komponentu pozicuje přesně na střed
                    // (topMargin + 2.5 * spacing), bude teď perfektně vycentrovaná.
                
            case .eighth:
                // OSMINOVÁ: Symbol s jedním praporkem
                Image(systemName: "music.note")
                    .font(.title3)
                    .foregroundColor(.gray)
                    
            case .sixteenth:
                 // ŠESTNÁCTINOVÁ: Symbol se dvěma praporky
                Image(systemName: "music.note")
                    .font(.system(size: 18))
                    .foregroundColor(.gray)

            default:
                // Ostatní (celá atd.)
                Image(systemName: "music.note")
                    .font(.title3)
                    .foregroundColor(.gray)
            }
        }
    }
}

struct RhythmBeamView: View {
    let measuresEvents: [TabEvent]
    let width: CGFloat
    let stringSpacing: CGFloat
    let topMargin: CGFloat
    
    var body: some View {
        let relevantEvents = measuresEvents.filter {
            $0.duration == .eighth || $0.duration == .sixteenth
        }
        
        let groupedEvents = Dictionary(grouping: relevantEvents) { event in
            Int(floor(event.position))
        }
        
        ZStack {
            ForEach(groupedEvents.keys.sorted(), id: \.self) { beatIndex in
                if let eventsInBeat = groupedEvents[beatIndex], eventsInBeat.count > 1 {
                    drawBeam(for: eventsInBeat)
                }
            }
        }
    }
    
    @ViewBuilder
    func drawBeam(for events: [TabEvent]) -> some View {
        let sortedEvents = events.sorted { $0.position < $1.position }
        
        if let first = sortedEvents.first, let last = sortedEvents.last {
            
            // Souřadnice X
            let startX = (CGFloat(first.position) / 4.0) * (width - 30) + 15
            let endX = (CGFloat(last.position) / 4.0) * (width - 30) + 15
            
            // Konfigurace výšky
            let stemHeight: CGFloat = 22
            let gap: CGFloat = 6
            // beamY je spodní hrana nožiček (tam kde leží hlavní trámec)
            let beamY = topMargin + (stringSpacing * 5) + gap + stemHeight
            
            ZStack {
                // 1. HLAVNÍ TRÁMEC (Osminový - ten dlouhý)
                // Leží úplně dole (na konci nožiček)
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: (endX - startX) + 2, height: 4)
                    .position(x: startX + (endX - startX)/2, y: beamY)
                
                // 2. DRUHÝ TRÁMEC (Šestnáctinový - ten kratší)
                if containsSixteenths(events: sortedEvents) {
                    let sixteenths = sortedEvents.filter { $0.duration == .sixteenth }
                    
                    if let first16 = sixteenths.first, let last16 = sixteenths.last {
                        let start16X = (CGFloat(first16.position) / 4.0) * (width - 30) + 15
                        let end16X = (CGFloat(last16.position) / 4.0) * (width - 30) + 15
                        let beamWidth = max(8, (end16X - start16X) + 2)
                        
                        // ZMĚNA ZDE: beamY - 6 (Mínus znamená nahoru, směrem k číslům)
                        // Tím se dostane "dovnitř" nad hlavní trámec
                        Rectangle()
                            .fill(Color.gray)
                            .frame(width: beamWidth, height: 4)
                            .position(x: start16X + (end16X - start16X)/2, y: beamY - 6)
                    }
                    
                    // Nožičky už není třeba prodlužovat/upravovat, protože
                    // hlavní kmen (stem) v EventView je dost dlouhý (jde až dolů k beamY),
                    // takže automaticky "protnou" tento vnitřní trámec.
                }
            }
        }
    }
    
    func containsSixteenths(events: [TabEvent]) -> Bool {
        return events.contains { $0.duration == .sixteenth }
    }
}

struct LegatoView: View {
    let measure: TabMeasure
    let width: CGFloat
    let stringSpacing: CGFloat
    let topMargin: CGFloat
    
    var body: some View {
        ZStack {
            ForEach(measure.events) { event in
                ForEach(event.notes) { note in
                    if note.hammerOn {
                        if let endEvent = findNextNoteOnString(startEvent: event, string: note.string) {
                            drawArc(startEvent: event, endEvent: endEvent, string: note.string)
                        }
                    }
                }
            }
        }
    }
    
    func drawArc(startEvent: TabEvent, endEvent: TabEvent, string: Int) -> some View {
        // Výpočet pozic X
        let startX = (CGFloat(startEvent.position) / 4.0) * (width - 30) + 15
        let endX = (CGFloat(endEvent.position) / 4.0) * (width - 30) + 15
        
        // Výpočet pozice Y (podle struny)
        // Odsadíme trochu nahoru (-12), aby oblouček nebyl přímo přes číslo, ale nad ním
        let yPos = topMargin + CGFloat(string - 1) * stringSpacing - 12
        
        return HammerOnShape(startPoint: CGPoint(x: startX, y: yPos), endPoint: CGPoint(x: endX, y: yPos))
            .stroke(Color.gray, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            .frame(width: width, height: topMargin + (stringSpacing * 6)) // Rámec přes celý takt
    }
    
    // Pomocná funkce: Najde následující notu na stejné struně
    func findNextNoteOnString(startEvent: TabEvent, string: Int) -> TabEvent? {
        // Seřadíme události podle času
        let sortedEvents = measure.events.sorted { $0.position < $1.position }
        
        // Hledáme až ZA aktuální pozicí
        let futureEvents = sortedEvents.filter { $0.position > startEvent.position }
        
        // Najdeme první událost, která má notu na naší struně
        return futureEvents.first { event in
            event.notes.contains { $0.string == string }
        }
    }
}

// Tvar obloučku (QuadCurve - Kvadratická Bézierova křivka)
struct HammerOnShape: Shape {
    let startPoint: CGPoint
    let endPoint: CGPoint
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: startPoint)
        
        // Kontrolní bod je uprostřed mezi X a trochu výš nad Y
        let midX = startPoint.x + (endPoint.x - startPoint.x) / 2
        // Čím menší číslo (např. -15), tím vyšší oblouček
        let controlPoint = CGPoint(x: midX, y: startPoint.y - 10)
        
        path.addQuadCurve(to: endPoint, control: controlPoint)
        return path
    }
}

struct SlideView: View {
    let measure: TabMeasure
    let width: CGFloat
    let stringSpacing: CGFloat
    let topMargin: CGFloat
    
    var body: some View {
        ZStack {
            ForEach(measure.events) { event in
                ForEach(event.notes) { note in
                    // Pokud je nota označena jako začátek slidu
                    if note.slide {
                        // Najdeme konec slidu (další notu na stejné struně)
                        if let endEvent = findNextNoteOnString(startEvent: event, string: note.string) {
                            drawSlide(startEvent: event, endEvent: endEvent, string: note.string)
                        }
                    }
                }
            }
        }
    }
    
    func drawSlide(startEvent: TabEvent, endEvent: TabEvent, string: Int) -> some View {
        // Výpočet Y pozice (střed dané struny)
        let yPos = topMargin + CGFloat(string - 1) * stringSpacing
        
        // Výpočet X pozic
        // Přidáme malé odsazení (+8 a -8), aby čára nezačínala přímo ve středu čísla,
        // ale hezky mezi nimi, jak je to na vašem obrázku.
        let startX = (CGFloat(startEvent.position) / 4.0) * (width - 30) + 15 + 8
        let endX = (CGFloat(endEvent.position) / 4.0) * (width - 30) + 15 - 8
        
        // Vykreslení samotné čáry pomocí Path
        return Path { path in
            path.move(to: CGPoint(x: startX, y: yPos + 1)) // Začátek (+1 pro jemné doladění)
            path.addLine(to: CGPoint(x: endX, y: yPos - 1))   // Konec (-1 vytvoří mírný sklon)
        }
        .stroke(Color.gray, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
    }
    
    // Pomocná funkce (stejná jako u LegatoView) - najde další notu na struně
    func findNextNoteOnString(startEvent: TabEvent, string: Int) -> TabEvent? {
        let sortedEvents = measure.events.sorted { $0.position < $1.position }
        let futureEvents = sortedEvents.filter { $0.position > startEvent.position }
        return futureEvents.first { event in
            event.notes.contains { $0.string == string }
        }
    }
}
