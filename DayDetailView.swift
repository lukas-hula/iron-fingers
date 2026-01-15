import SwiftUI
import AVFoundation
import Combine

struct DayDetailView: View {
    let day: CampDay
    @EnvironmentObject var manager: DataManager
    @Environment(\.dismiss) var dismiss
    
    @State private var expandedTaskId: UUID? = nil
    
    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 20) {
                // HLAVIČKA
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "arrow.left")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    Spacer()
                    Text(day.formattedDate).font(.headline).foregroundColor(.orange)
                }
                .padding(.horizontal)
                
                Text(day.scenario.name)
                    .font(.largeTitle).bold()
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                
                // SEZNAM ÚKOLŮ
                ScrollView {
                    VStack(spacing: 15) {
                        ForEach(day.scenario.tasks) { task in
                            ExpandableTaskRow(
                                task: task,
                                isCompleted: manager.completedTasks.contains(task.id.uuidString),
                                isExpanded: expandedTaskId == task.id,
                                isLocked: day.isLocked
                            ) {
                                manager.toggleTask(task.id.uuidString)
                            } onToggleExpansion: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    if expandedTaskId == task.id {
                                        expandedTaskId = nil
                                    } else {
                                        expandedTaskId = task.id
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// --- ROW COMPONENT ---
struct ExpandableTaskRow: View {
    let task: GuitarTask
    let isCompleted: Bool
    let isExpanded: Bool
    let isLocked: Bool
    let onToggleCompletion: () -> Void
    let onToggleExpansion: () -> Void
    
    // NOVÉ: Stav pro přepínač stupnice
    @State private var showScaleOverlay = false
    
    var extractedBpm: Int? {
        if let explicitBpm = task.bpm { return explicitBpm }
        let string = task.title
        if let range = string.range(of: "\\d+(?=\\s*BPM)", options: .regularExpression) {
            return Int(string[range])
        }
        return nil
    }
    
    var calculatedDuration: Int {
        let cleanRange = task.timeRange.replacingOccurrences(of: " ", with: "")
                                       .replacingOccurrences(of: "–", with: "-")
        
        let components = cleanRange.split(separator: "-")
        if components.count == 2 {
            let start = parseToMinutes(String(components[0]))
            let end = parseToMinutes(String(components[1]))
            let diff = end - start
            if diff > 0 { return diff * 60 }
        }
        return 300
    }
    
    func parseToMinutes(_ timeString: String) -> Int {
        let parts = timeString.split(separator: ":")
        if parts.count == 2 {
            return (Int(parts[0]) ?? 0) * 60 + (Int(parts[1]) ?? 0)
        }
        return 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerView
            
            if isExpanded {
                expandedContentView
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(isExpanded ? 0.12 : 0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isCompleted ? Color.green.opacity(0.2) : Color.clear, lineWidth: 1)
        )
    }
    
    var headerView: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text(task.timeRange)
                    .font(.caption).bold()
                    .foregroundColor(.orange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
                
                Text(task.title).font(.headline).foregroundColor(.white)
                
                Text(task.description)
                    .font(.subheadline)
                    .lineLimit(isExpanded ? nil : 2)
                    .foregroundColor(isExpanded ? .white.opacity(0.9) : .gray)
            }
            .contentShape(Rectangle())
            .onTapGesture { if !isLocked { onToggleExpansion() } }
            
            Spacer(minLength: 15)
            
            if !isLocked {
                Button(action: onToggleCompletion) {
                    Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(isCompleted ? .green : .gray.opacity(0.5))
                        .padding(5)
                }
            }
        }
        .padding(20)
    }
    
    @ViewBuilder
    var expandedContentView: some View {
        Divider().background(Color.white.opacity(0.1)).padding(.horizontal)
        
        if let measures = task.measures {
            // 1. Nejvyšší priorita: Nový PRO Renderer
            ProTabRenderer(measures: measures)
                .frame(height: 600) // Výška pro ProTab
        }
        
        // Hmatník a ovládání
        if let pattern = task.pattern {
            VStack(alignment: .leading) {
                HStack {
                    Text("TABULATURA / PRSTOKLAD")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    // NOVÉ: PŘEPÍNAČ STUPNICE
                    Toggle(isOn: $showScaleOverlay.animation()) {
                        Text("Zobrazit stupnici (Ami)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .blue))
                    .labelsHidden()
                    
                    Text("Ami Scale")
                        .font(.caption2)
                        .foregroundColor(showScaleOverlay ? .blue : .gray)
                }
                .padding(.horizontal)
                
                // Předáváme parametr showScale
                FretboardView(notes: pattern, showScale: showScaleOverlay)
                    .padding(.horizontal)
                    .transition(.opacity)
            }
            .padding(.top, 10)
        }
        
        if let staticTab = task.staticTab {
            VStack(alignment: .leading) {
                Text("TABULATURA (Prohlížení)")
                    .font(.caption).bold()
                    .foregroundColor(.gray)
                    .padding(.leading)
                    .padding(.top, 10)
                
                StaticTabView(measures: staticTab)
                    .frame(height: 420) // ZVĚTŠENO z 160 na 420 (zobrazí cca 5 řádků)
                    .padding(.horizontal)
            }
        }
        
        if let sequence = task.tabSequence {
            VStack(alignment: .leading) {
                Text("DYNAMICKÁ TABULATURA")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray)
                    .padding(.leading)
                    .padding(.top, 10)
                
                AutoScrollView(notes: sequence, bpm: extractedBpm ?? 90)
                    .padding(.horizontal)
            }
        }
        
        PracticeTimerView(
            targetBpm: extractedBpm,
            defaultDuration: calculatedDuration,
            audioFileName: task.audioFileName
        )
        .padding()
        
        RecorderView(taskId: task.id)
            .padding(.horizontal)
            .padding(.bottom, 20)
    }
}

// --- ČASOVAČ / SPEED TRAINER ---
struct PracticeTimerView: View {
    @State private var timeRemaining: Int
    @State private var initialTime: Int
    @State private var isActive = false
    
    @State private var currentBpm: Int
    @State private var isMetronomeEnabled = false
    @State private var metronomeTimer: Timer?
    @State private var clickPlayer: AVAudioPlayer?
    
    let audioFileName: String?
    @State private var samplePlayer: AVAudioPlayer?
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    init(targetBpm: Int?, defaultDuration: Int, audioFileName: String? = nil) {
        self.audioFileName = audioFileName
        _timeRemaining = State(initialValue: defaultDuration)
        _initialTime = State(initialValue: defaultDuration)
        _currentBpm = State(initialValue: targetBpm ?? 60)
    }
    
    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            
            // 1. ŘÁDEK: OVLÁDÁNÍ ČASU A UKÁZKY
            HStack {
                Button(action: { toggleTimer() }) {
                    Image(systemName: isActive ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 44))
                        .foregroundColor(.orange)
                }
                
                if let fileName = audioFileName {
                    Button(action: { playSample(name: fileName) }) {
                        Image(systemName: "speaker.wave.2.circle.fill")
                            .font(.system(size: 44))
                            .foregroundColor(.blue)
                    }
                }
                
                VStack(alignment: .leading) {
                    Text("Zbývá").font(.caption).foregroundColor(.gray)
                    Text(timeString).font(.title2).bold().foregroundColor(.white).monospacedDigit()
                }
                
                Spacer()
                
                Button(action: resetTimer) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title3)
                        .foregroundColor(.gray)
                        .padding(10)
                        .background(Circle().fill(Color.white.opacity(0.1)))
                }
            }
            
            // 2. ŘÁDEK: SPEED TRAINER (METRONOM)
            HStack {
                Button(action: {
                    isMetronomeEnabled.toggle()
                    updateMetronomeState()
                }) {
                    HStack {
                        Image(systemName: "metronome")
                        Text(isMetronomeEnabled ? "ZAP" : "VYP")
                            .font(.caption).bold()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(isMetronomeEnabled ? Color.orange : Color.white.opacity(0.1))
                    .foregroundColor(isMetronomeEnabled ? .white : .gray)
                    .cornerRadius(8)
                }
                
                Spacer()
                
                HStack(spacing: 15) {
                    Button(action: { changeBpm(by: -5) }) {
                        Image(systemName: "minus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    
                    VStack(spacing: 0) {
                        Text("\(currentBpm)")
                            .font(.title3).bold()
                            .foregroundColor(.white)
                            .monospacedDigit()
                        Text("BPM")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    .frame(width: 50)
                    
                    Button(action: { changeBpm(by: 5) }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.black.opacity(0.3))
                .cornerRadius(10)
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.05)))
        .onAppear { prepareAudioPlayer() }
        .onReceive(timer) { _ in
            if isActive && timeRemaining > 0 { timeRemaining -= 1 }
            else if isActive && timeRemaining == 0 {
                stopTimer()
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            }
        }
        .onDisappear {
            stopTimer()
            samplePlayer?.stop()
        }
    }
    
    // --- LOGIKA METRONOMU ---
    func changeBpm(by amount: Int) {
        currentBpm += amount
        if currentBpm < 20 { currentBpm = 20 }
        if currentBpm > 300 { currentBpm = 300 }
        if isMetronomeEnabled && isActive {
            stopMetronome()
            startMetronome(bpm: currentBpm)
        }
    }
    
    func updateMetronomeState() {
        if isMetronomeEnabled && isActive {
            startMetronome(bpm: currentBpm)
        } else {
            stopMetronome()
        }
    }
    
    func prepareAudioPlayer() {
        if let soundURL = Bundle.main.url(forResource: "click", withExtension: "mp3") {
            do { clickPlayer = try AVAudioPlayer(contentsOf: soundURL); clickPlayer?.prepareToPlay() } catch {}
        }
    }
    
    func toggleTimer() {
        isActive.toggle()
        if isActive {
            if isMetronomeEnabled { startMetronome(bpm: currentBpm) }
        } else {
            stopMetronome()
            samplePlayer?.stop()
        }
    }
    
    func resetTimer() {
        isActive = false
        stopMetronome()
        samplePlayer?.stop()
        timeRemaining = initialTime
    }
    
    func stopTimer() {
        isActive = false
        stopMetronome()
    }
    
    func playSample(name: String) {
        if let player = samplePlayer, player.isPlaying {
            player.stop()
        } else if let soundURL = Bundle.main.url(forResource: name, withExtension: "mp3") {
            do {
                samplePlayer = try AVAudioPlayer(contentsOf: soundURL)
                samplePlayer?.play()
            } catch { print("Chyba ukázky") }
        }
    }
    
    func startMetronome(bpm: Int) {
        stopMetronome()
        let interval = 60.0 / Double(bpm)
        metronomeTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            playClickSound()
        }
        playClickSound()
    }
    
    func stopMetronome() {
        metronomeTimer?.invalidate()
        metronomeTimer = nil
    }
    
    func playClickSound() {
        if let player = clickPlayer {
            if player.isPlaying {
                player.stop()
                player.currentTime = 0
            }
            player.play()
        } else {
            AudioServicesPlaySystemSound(1104)
        }
    }
}
