import SwiftUI

struct DashboardView: View {
    @StateObject var manager = DataManager()
    
    // Proměnné pro otevírání oken
    @State private var showTuner = false
    
    // NOVÉ: Proměnná pro zobrazení profilu
    @State private var showProfile = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.07).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        
                        // --- 1. HEADER SE STREAKEM A TLAČÍTKY ---
                        HStack(spacing: 12) { // Přidán spacing pro lepší rozestupy
                            VStack(alignment: .leading, spacing: -2) {
                                Text("Vítej zpět,")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                Text(manager.userProfile.nickname)
                                    .font(.title2) // Větší písmo
                                    .bold()
                                    .foregroundColor(.white) // Bílá barva, aby to svítilo
                            }
                            
                            Spacer()
                            
                            // Tlačítko Ladička
                            Button(action: { showTuner = true }) {
                                Image(systemName: "tuningfork")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(Circle().fill(Color.blue.opacity(0.2)))
                            }
                            
                            // NOVÉ: Tlačítko PROFIL (Avatar)
                            Button(action: { showProfile = true }) {
                                ZStack {
                                    Circle()
                                        .fill(Color.orange.opacity(0.2))
                                        .frame(width: 40, height: 40)
                                    
                                    // Zobrazíme ikonu z profilu (nebo panáčka, pokud se nenačte)
                                    Image(systemName: manager.userProfile.avatarSystemName)
                                        .font(.system(size: 20))
                                        .foregroundColor(.orange)
                                }
                            }
                            
                            // Streak (Oheň)
                            HStack(spacing: 5) {
                                Image(systemName: "flame.fill")
                                    .foregroundColor(manager.currentStreak > 0 ? .orange : .gray)
                                    .font(.title2)
                                
                                Text("\(manager.currentStreak)")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(manager.currentStreak > 0 ? .white : .gray)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.1))
                                    .overlay(
                                        Capsule().stroke(manager.currentStreak > 0 ? Color.orange.opacity(0.5) : Color.clear, lineWidth: 1)
                                    )
                            )
                        }
                        .padding(.horizontal)
                        
                        // --- 2. GRAF (KRUH) ---
                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.1), lineWidth: 20)
                            
                            Circle()
                                .trim(from: 0, to: manager.progressFactor)
                                .stroke(
                                    LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing),
                                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                                )
                                .rotationEffect(.degrees(-90))
                                .animation(.easeOut(duration: 1.0), value: manager.progressFactor)
                            
                            VStack {
                                Text("\(Int(manager.progressFactor * 100))%")
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundColor(.white)
                                Text("\(manager.completedCount) / \(manager.totalCount) úkolů")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .frame(height: 200)
                        .padding(.vertical)
                        
                        // --- 3. TIMELINE (SEZNAM DNÍ) ---
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Tréninkový plán")
                                .font(.title2).bold()
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            ForEach(manager.campSchedule) { day in
                                let completedInDay = day.scenario.tasks.filter { manager.completedTasks.contains($0.id.uuidString) }.count
                                let totalInDay = day.scenario.tasks.count
                                
                                NavigationLink(destination: DayDetailView(day: day).environmentObject(manager)) {
                                    DayRow(day: day, completedCount: completedInDay, totalCount: totalInDay)
                                }
                                .disabled(day.isLocked)
                            }
                        }
                    }
                    .padding(.bottom, 50)
                }
            }
            .navigationBarHidden(true)
            
            // --- PŘIPOJENÁ OKNA (SHEETS) ---
            .sheet(isPresented: $showTuner) {
                TunerView()
            }
            // NOVÉ: Připojení okna Profilu
            .sheet(isPresented: $showProfile) {
                ProfileView(dataManager: manager)
            }
        }
    }
}

// Struktura DayRow zůstává stejná, jak ji máš...
struct DayRow: View {
    let day: CampDay
    let completedCount: Int
    let totalCount: Int
    
    var isFullyCompleted: Bool {
        return completedCount == totalCount && totalCount > 0
    }
    
    var body: some View {
        HStack {
            VStack {
                Text(day.formattedDate)
                    .font(.caption).bold()
                    .foregroundColor(day.isPast && !isFullyCompleted ? .red : (day.isLocked ? .gray : .orange))
            }
            .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(day.scenario.name)
                    .font(.headline)
                    .foregroundColor(day.isLocked ? .gray : .white)
                
                if day.isLocked {
                    Text("Odemkne se brzy").font(.caption2).foregroundColor(.gray.opacity(0.5))
                } else if isFullyCompleted {
                    Text("Splněno").font(.caption2).bold().foregroundColor(.green)
                } else if day.isPast {
                    Text("Dohnat rest (\(completedCount)/\(totalCount))").font(.caption2).bold().foregroundColor(.red)
                } else if completedCount > 0 {
                    Text("\(completedCount)/\(totalCount) hotovo").font(.caption2).foregroundColor(.orange)
                } else {
                    Text("\(totalCount) cvičení").font(.caption2).foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            if day.isLocked {
                Image(systemName: "lock.fill").foregroundColor(.gray.opacity(0.3))
            } else if isFullyCompleted {
                Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
            } else if day.isPast {
                Image(systemName: "exclamationmark.circle").foregroundColor(.red)
            } else {
                ZStack {
                    Circle().stroke(Color.gray.opacity(0.3), lineWidth: 2)
                    Circle().trim(from: 0, to: CGFloat(completedCount) / CGFloat(totalCount))
                        .stroke(Color.orange, lineWidth: 2)
                        .rotationEffect(.degrees(-90))
                    Image(systemName: "chevron.right").font(.caption).foregroundColor(.gray)
                }
                .frame(width: 24, height: 24)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(day.isPast && !isFullyCompleted ? Color.red.opacity(0.1) : Color.white.opacity(day.isLocked ? 0.02 : 0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(day.isPast && !isFullyCompleted ? Color.red.opacity(0.3) : Color.clear, lineWidth: 1)
        )
        .padding(.horizontal)
    }
}
