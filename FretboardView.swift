import SwiftUI

struct FretboardView: View {
    let notes: [FretNote] // Riff (co se má hrát)
    var showScale: Bool = false // Nyní funguje jako "Zvýraznit Roots"
    
    @State private var selectedNote: ScaleNote? = nil
    
    var body: some View {
        ZStack(alignment: .top) {
            // 1. DŘEVO, STRUNY A PRAŽCE
            GeometryReader { geo in
                // Pozadí (Dřevo)
                RoundedRectangle(cornerRadius: 5)
                    .fill(Color(red: 0.25, green: 0.15, blue: 0.1))
                    .padding(.vertical, 10) // Aby struny nebyly úplně na kraji view
                
                // Vykreslení pražců (čáry)
                ForEach(0...12, id: \.self) { fret in
                    let xPos = getFretLineX(fret: fret, width: geo.size.width)
                    
                    // Nultý pražec (Ořech) - Tlustší a výraznější
                    if fret == 0 {
                        Rectangle()
                            .fill(Color(red: 0.9, green: 0.85, blue: 0.8)) // Slonovina
                            .frame(width: 6)
                            .position(x: xPos, y: 100) // 100 = polovina výšky (200/2)
                            .shadow(radius: 2)
                    } else {
                        // Ostatní kovové pražce
                        Rectangle()
                            .fill(LinearGradient(colors: [.gray, .white, .gray], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 3)
                            .position(x: xPos, y: 100)
                    }
                    
                    // Čísla pražců (pod hmatníkem)
                    if [3, 5, 7, 9, 12].contains(fret) {
                        Text("\(fret)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.gray)
                            .position(x: getNoteCenterX(fret: fret, width: geo.size.width), y: 190)
                    }
                }
                
                // Tečky na hmatníku (orientační body na dřevě)
                // Obvykle jsou na 3, 5, 7, 9, 12. pražci
                ForEach([3, 5, 7, 9, 12], id: \.self) { fret in
                    let noteX = getNoteCenterX(fret: fret, width: geo.size.width)
                    
                    if fret == 12 {
                        // Dvě tečky na 12. pražci
                        HStack(spacing: 8) {
                            Circle().fill(Color.white.opacity(0.2)).frame(width: 12, height: 12)
                            Circle().fill(Color.white.opacity(0.2)).frame(width: 12, height: 12)
                        }
                        .position(x: noteX, y: 100)
                    } else {
                        // Jedna tečka uprostřed
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 16, height: 16)
                            .position(x: noteX, y: 100)
                    }
                }

                // Struny (E, A, D, G, B, E)
                VStack(spacing: 0) {
                    ForEach(0..<6) { i in
                        let stringIndex = 5 - i // 5 je tlusté E (dole), 0 je tenké E (nahoře)
                        // Vykreslíme strunu
                        Rectangle()
                            .fill(LinearGradient(colors: [.gray, .white, .gray], startPoint: .top, endPoint: .bottom))
                            .frame(height: stringThickness(for: i))
                            .shadow(radius: 1)
                            .frame(maxHeight: .infinity) // Roztažení v rámci VStacku
                    }
                }
                .padding(.vertical, 25) // Odsazení strun od okraje dřeva
            }
            
            // 2. VRSTVA RIFFU (NOTY)
            GeometryReader { geo in
                ForEach(notes, id: \.self) { note in
                    let xPos = getNoteCenterX(fret: note.fret, width: geo.size.width)
                    let yPos = getStringY(stringIndex: note.string, totalHeight: 200)
                    let noteName = getNoteName(string: note.string, fret: note.fret)
                    
                    // ROOT LOGIKA: Pokud je tón "A" a je zapnutý přepínač -> ČERVENÁ
                    let isRoot = (noteName == "A")
                    let showAsRoot = showScale && isRoot
                    let bubbleColor = showAsRoot ? Color.red : Color.orange
                    
                    ZStack {
                        Circle()
                            .fill(bubbleColor)
                            .frame(width: 28, height: 28)
                            .shadow(color: bubbleColor.opacity(0.6), radius: 4)
                            .overlay(
                                Circle().stroke(Color.white, lineWidth: showAsRoot ? 2 : 0)
                            )
                        
                        Text(noteName)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .position(x: xPos, y: yPos)
                    .onTapGesture {
                        selectedNote = ScaleNote(
                            string: note.string,
                            fret: note.fret,
                            noteName: noteName,
                            interval: isRoot ? "Root (Základ)" : "Tón",
                            isRoot: isRoot
                        )
                    }
                }
            }
            
            // 3. BUBLINA S INFORMACEMI (POP-UP)
            if let sel = selectedNote {
                VStack {
                    Spacer()
                    HStack {
                        Image(systemName: "music.note")
                        VStack(alignment: .leading) {
                            Text("Tón: \(sel.noteName)").bold()
                            if showScale && sel.noteName == "A" {
                                Text("Root (Základní tón)").font(.caption).foregroundColor(.red)
                            }
                        }
                        Spacer()
                        Button("Zavřít") { selectedNote = nil }
                            .foregroundColor(.orange)
                    }
                    .padding()
                    .background(Color.black.opacity(0.9))
                    .foregroundColor(.white)
                    .cornerRadius(15)
                    .shadow(radius: 10)
                    .padding()
                }
                .transition(.move(edge: .bottom))
                .animation(.spring(), value: selectedNote != nil)
            }
        }
        .frame(height: 200)
    }
    
    // --- POMOCNÉ FUNKCE A MATEMATIKA ---
    
    // 1. Kde leží ČÁRA pražce?
    func getFretLineX(fret: Int, width: CGFloat) -> CGFloat {
        let sideMargin: CGFloat = 25.0 // Odsazení zleva (pro Nultý pražec)
        let availableWidth = width - (sideMargin * 2)
        // Rozdělíme na 12 políček
        let fretWidth = availableWidth / 12.5
        
        // Fret 0 je na začátku (sideMargin)
        return sideMargin + (CGFloat(fret) * fretWidth)
    }
    
    // 2. Kde leží NOTA (střed políčka)?
    func getNoteCenterX(fret: Int, width: CGFloat) -> CGFloat {
        let sideMargin: CGFloat = 25.0
        let availableWidth = width - (sideMargin * 2)
        let fretWidth = availableWidth / 12.5
        
        if fret == 0 {
            // Prázdná struna leží PŘED nultým pražcem (nebo na něm)
            return sideMargin - 10
        } else {
            // Nota leží uprostřed mezi pražcem X-1 a X
            let fretLine = getFretLineX(fret: fret, width: width)
            return fretLine - (fretWidth / 2)
        }
    }
    
    // 3. Výška struny
    func getStringY(stringIndex: Int, totalHeight: CGFloat) -> CGFloat {
        // stringIndex: 1 (High E) ... 6 (Low E)
        // V poli 0..5.
        // Struny kreslíme v poli odshora (0) dolů (5)
        // Ale POZOR: `notes` mají string 1..6.
        // Převedeme:
        
        let availableHeight = totalHeight - 50 // Odečteme paddingy nahoře a dole
        let spacing = availableHeight / 5 // 5 mezer mezi 6 strunami
        
        // Index 0 (nahoře) = String 1 (High E)
        let visualIndex = CGFloat(stringIndex - 1)
        
        return 25 + (visualIndex * spacing) // 25 je horní padding
    }
    
    // Tloušťka strun pro vizuální efekt
    func stringThickness(for index: Int) -> CGFloat {
        // index 0 je nahoře (tenké E), index 5 je dole (tlusté E)
        return index > 2 ? 2.5 : 1.0  // <--- ZMĚNA ZDE: 'i' přepsáno na 'index'
    }
    
    // Získání názvu noty
    func getNoteName(string: Int, fret: Int) -> String {
        let stringIndex = string - 1
        if stringIndex >= 0 && stringIndex < MusicTheory.shared.openStringNotes.count {
            let openNote = MusicTheory.shared.openStringNotes[stringIndex]
            let chromatic = MusicTheory.shared.chromaticScale
            if let openIndex = chromatic.firstIndex(of: openNote) {
                let noteIndex = (openIndex + fret) % 12
                return chromatic[noteIndex]
            }
        }
        return ""
    }
}
