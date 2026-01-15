import SwiftUI
import AVFoundation

struct AutoScrollView: View {
    let notes: [TabNote]
    let bpm: Int
    
    @State private var offset: CGFloat = 0.0
    @State private var isPlaying = false
    @State private var timer: Timer?
    
    // Stavy pro audio
    @State private var isLooping = false
    @State private var isMetronomeOn = true
    @State private var clickPlayer: AVAudioPlayer?
    @State private var timeAccumulator: TimeInterval = 0.0
    
    // KONFIGURACE VZHLEDU
    let pixelsPerBeat: CGFloat = 120.0 // Šířka jedné doby (čtvrťové noty) v pixelech
    
    // Rychlost posunu (pixely za sekundu)
    var scrollSpeed: CGFloat {
        // BPM = Beates Per Minute.
        // Počet pixelů za minutu = BPM * pixelsPerBeat
        // Počet pixelů za sekundu = (BPM * pixelsPerBeat) / 60
        return (CGFloat(bpm) * pixelsPerBeat) / 60.0
    }
    
    var beatInterval: TimeInterval {
        return 60.0 / Double(bpm)
    }
    
    // Celková délka skladby v pixelech (počítáno podle délek not)
    var totalContentWidth: CGFloat {
        let totalDuration = notes.reduce(0) { $0 + $1.duration }
        return (totalDuration * pixelsPerBeat) + 400.0 // + rezerva na konci
    }
    
    var body: some View {
        VStack(spacing: 20) {
            
            // --- OVLÁDACÍ PANEL ---
            HStack(alignment: .center) {
                HStack(spacing: 20) {
                    Button(action: togglePlay) {
                        Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                            .shadow(color: .orange.opacity(0.3), radius: 5)
                    }
                    Button(action: resetTab) {
                        Image(systemName: "backward.end.alt.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                }
                Spacer()
                HStack(spacing: 20) {
                    toggleWidget(title: "Smyčka", isOn: $isLooping, color: .orange)
                    toggleWidget(title: "Klik", isOn: $isMetronomeOn, color: .blue)
                }
            }
            .padding(.horizontal)
            
            // --- BĚŽÍCÍ PÁS ---
            ZStack(alignment: .leading) {
                // Pozadí
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.black.opacity(0.3))
                    .frame(height: 220) // Trochu vyšší kvůli značkám technik
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        // OBSAH (hýbe se)
                        ZStack(alignment: .leading) {
                            
                            // 1. Linky osnovy
                            VStack(spacing: 0) {
                                ForEach(0..<6) { _ in
                                    Rectangle().fill(Color.gray.opacity(0.5)).frame(height: 1).frame(maxWidth: .infinity)
                                    Spacer().frame(height: 30)
                                }
                            }
                            .frame(width: max(geo.size.width, totalContentWidth))
                            
                            // 2. Taktové čáry (Svislé)
                            // Předpokládáme 4/4 takt -> čára každé 4 doby
                            // Celkový počet dob
                            let totalBeats = Int(notes.reduce(0) { $0 + $1.duration }) + 4
                            ForEach(0..<(totalBeats/4 + 1), id: \.self) { barIndex in
                                let barX = (geo.size.width / 2) + (CGFloat(barIndex * 4) * pixelsPerBeat)
                                Rectangle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 2, height: 190)
                                    .position(x: barX, y: 100) // Střed výšky
                            }

                            // 3. Noty (Vypočítané podle času)
                            ForEach(Array(notes.enumerated()), id: \.element.id) { index, note in
                                // Spočítáme pozici podle součtu délek PŘEDCHOZÍCH not
                                let previousDuration = notes.prefix(index).reduce(0) { $0 + $1.duration }
                                
                                // Startujeme v polovině obrazovky (aby Playhead byla na začátku)
                                let xPos = (geo.size.width / 2) + (previousDuration * pixelsPerBeat)
                                let yPos = calculateY(string: note.string)
                                
                                ZStack {
                                    // Kulička
                                    Circle()
                                        .fill(Color.orange)
                                        .frame(width: 30, height: 30)
                                        .shadow(color: .orange.opacity(0.5), radius: 5)
                                    
                                    // Číslo pražce
                                    Text("\(note.fret)")
                                        .font(.headline).bold()
                                        .foregroundColor(.white)
                                    
                                    // Značka techniky (nad notou)
                                    if note.technique != .none {
                                        Text(note.technique.rawValue)
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.yellow)
                                            .offset(y: -22) // Posun nad kuličku
                                    }
                                }
                                .position(x: xPos, y: yPos)
                            }
                        }
                        .offset(x: offset)
                    }
                    
                    // PLAYHEAD (Červená čára - stojí na místě)
                    Rectangle()
                        .fill(Color.red.opacity(0.8))
                        .frame(width: 2, height: 220)
                        .position(x: geo.size.width / 2, y: 110)
                        .shadow(color: .red, radius: 5)
                    
                    // Gradienty na krajích
                    HStack {
                        LinearGradient(colors: [Color(red: 0.05, green: 0.05, blue: 0.07), .clear], startPoint: .leading, endPoint: .trailing).frame(width: 50)
                        Spacer()
                        LinearGradient(colors: [.clear, Color(red: 0.05, green: 0.05, blue: 0.07)], startPoint: .leading, endPoint: .trailing).frame(width: 50)
                    }
                }
                .frame(height: 220)
                .clipped()
            }
        }
        .onAppear { prepareAudioPlayer() }
        .onDisappear { stopTimer() }
    }
    
    // Pomocná view pro toggle
    func toggleWidget(title: String, isOn: Binding<Bool>, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(isOn.wrappedValue ? color : .gray)
                .textCase(.uppercase)
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: color))
        }
    }
    
    // Vycentrování na lince
    func calculateY(string: Int) -> CGFloat {
        let index = CGFloat(string - 1)
        return (index * 31) + 20 // +20 kvůli větší výšce celého okna
    }
    
    // --- LOGIKA (Beze změny, jen scrollSpeed se počítá jinak) ---
    
    func togglePlay() {
        if isPlaying { stopTimer() } else { startTimer() }
        isPlaying.toggle()
    }
    
    func resetTab() {
        stopTimer()
        isPlaying = false
        withAnimation(.spring()) { offset = 0 }
        timeAccumulator = 0.0
    }
    
    func prepareAudioPlayer() {
        if let soundURL = Bundle.main.url(forResource: "click", withExtension: "mp3") {
            do {
                clickPlayer = try AVAudioPlayer(contentsOf: soundURL)
                clickPlayer?.prepareToPlay()
            } catch { print("Chyba zvuku") }
        }
    }
    
    func playClick() {
        if isMetronomeOn {
            if let player = clickPlayer {
                if player.isPlaying { player.stop(); player.currentTime = 0 }
                player.play()
            } else { AudioServicesPlaySystemSound(1104) }
        }
    }
    
    func startTimer() {
        playClick()
        timeAccumulator = 0.0
        
        let refreshRate = 0.016
        timer = Timer.scheduledTimer(withTimeInterval: refreshRate, repeats: true) { _ in
            self.offset -= (scrollSpeed * refreshRate)
            
            self.timeAccumulator += refreshRate
            if self.timeAccumulator >= beatInterval {
                self.playClick()
                self.timeAccumulator -= beatInterval
            }
            
            if abs(self.offset) > totalContentWidth {
                if isLooping {
                    self.offset = 0
                    self.playClick()
                    self.timeAccumulator = 0.0
                } else {
                    resetTab()
                }
            }
        }
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
