//
//  ProfileView.swift
//  Guitar progress
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    
    // --- STAV PRO PROFIL ---
    @State private var isEditing = false
    @State private var editName = ""
    @State private var showAddGuitarAlert = false
    @State private var newGuitarName = ""
    
    // --- STAV PRO NASTAVENÍ ---
    @AppStorage("isNotificationEnabled") private var isNotificationEnabled = false
    @AppStorage("notificationTime") private var notificationTimeStr = "18:00"
    
    let availableAvatars = [
        "guitars.fill", "music.mic.circle.fill", "bolt.fill", "headphones.circle.fill", "hands.clap.fill"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.07).ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    // --- ČÁST 1: HLAVIČKA ---
                    VStack(spacing: 15) {
                        // Avatar
                        ZStack {
                            Circle().fill(Color.white.opacity(0.05)).frame(width: 100, height: 100)
                            Image(systemName: dataManager.userProfile.avatarSystemName)
                                .resizable().aspectRatio(contentMode: .fit).frame(width: 50, height: 50).foregroundColor(.orange)
                            Circle().stroke(Color.orange, lineWidth: 3).frame(width: 100, height: 100)
                        }
                        .padding(.top, 20)
                        
                        // Výběr avatara při editaci
                        if isEditing {
                            HStack(spacing: 20) {
                                ForEach(availableAvatars, id: \.self) { iconName in
                                    Button(action: { dataManager.userProfile.avatarSystemName = iconName }) {
                                        Image(systemName: iconName)
                                            .font(.system(size: 18))
                                            .foregroundColor(dataManager.userProfile.avatarSystemName == iconName ? .orange : .gray)
                                    }
                                }
                            }
                            TextField("Přezdívka", text: $editName)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(.horizontal, 50)
                                .multilineTextAlignment(.center)
                        } else {
                            Text(dataManager.userProfile.nickname).font(.title).bold().foregroundColor(.white)
                            Text("Level \(dataManager.userProfile.level): \(dataManager.userProfile.rankTitle)")
                                .font(.subheadline).foregroundColor(.gray)
                        }
                        
                        // Statistiky
                        HStack(spacing: 40) {
                            StatItem(value: "\(dataManager.currentStreak)", title: "Streak", icon: "flame.fill")
                            StatItem(value: "\(dataManager.completedCount)", title: "Splněno", icon: "checkmark.circle.fill")
                            StatItem(value: "\(dataManager.userProfile.xp)", title: "XP", icon: "star.fill")
                        }
                    }
                    .padding(.bottom, 20)
                    
                    // --- ČÁST 2: FORMULÁŘ ---
                    Form {
                        // --- SEKCE: GEAR LOCKER ---
                        Section(header: Text("Gear Locker (Moje kytary)")) {
                            ForEach(dataManager.userGuitars) { guitar in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(guitar.name)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        
                                        HStack {
                                            Circle()
                                                .fill(colorForStringStatus(days: guitar.daysSinceRestring))
                                                .frame(width: 8, height: 8)
                                            
                                            Text("Struny: \(guitar.daysSinceRestring) dní")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    // Tlačítko pro výměnu strun
                                    Button(action: {
                                        dataManager.restringGuitar(id: guitar.id)
                                    }) {
                                        Text("Nové struny")
                                            .font(.caption)
                                            .padding(6)
                                            .background(Capsule().stroke(Color.orange, lineWidth: 1))
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .foregroundColor(.orange)
                                }
                                .padding(.vertical, 4)
                            }
                            .onDelete(perform: dataManager.deleteGuitar)
                            .listRowBackground(Color(white: 0.1)) // Tmavé pozadí řádku
                            
                            // Tlačítko Přidat kytaru
                            Button(action: {
                                newGuitarName = ""
                                showAddGuitarAlert = true
                            }) {
                                Label("Přidat kytaru", systemImage: "plus.circle.fill")
                                    .foregroundColor(.orange)
                            }
                            .listRowBackground(Color(white: 0.1))
                        }
                        
                        // --- SEKCE: NASTAVENÍ ---
                        Section(header: Text("Tréninkové připomínky")) {
                            Toggle(isOn: $isNotificationEnabled) {
                                Label("Denní upozornění", systemImage: "bell.fill")
                                    .foregroundColor(.white)
                            }
                            .tint(.orange)
                            .onChange(of: isNotificationEnabled) { oldValue, newValue in
                                if newValue {
                                    NotificationManager.shared.requestAuthorization()
                                    schedule()
                                } else {
                                    NotificationManager.shared.cancelNotifications()
                                }
                            }
                            
                            if isNotificationEnabled {
                                DatePicker("Čas cvičení", selection: Binding(
                                    get: { dateFormatter.date(from: notificationTimeStr) ?? Date() },
                                    set: { newVal in
                                        notificationTimeStr = dateFormatter.string(from: newVal)
                                        schedule()
                                    }
                                ), displayedComponents: .hourAndMinute)
                                .colorScheme(.dark)
                            }
                        }
                        .listRowBackground(Color(white: 0.1))
                        
                        Section(header: Text("O aplikaci")) {
                            HStack {
                                Text("Verze").foregroundColor(.white)
                                Spacer()
                                Text("1.0.0 (Rockstar Edition)").foregroundColor(.gray)
                            }
                        }
                        .listRowBackground(Color(white: 0.1))
                    }
                    .scrollContentBackground(.hidden) // Skryje výchozí šedé pozadí formuláře
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "Uložit" : "Upravit") {
                        if isEditing { dataManager.userProfile.nickname = editName } else { editName = dataManager.userProfile.nickname }
                        withAnimation { isEditing.toggle() }
                    }
                    .foregroundColor(.orange)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Zavřít") { dismiss() }.foregroundColor(.gray)
                }
            }
            // ALERT PRO PŘIDÁNÍ KYTARY
            .alert("Nová kytara", isPresented: $showAddGuitarAlert) {
                TextField("Název (např. Gibson SG)", text: $newGuitarName)
                Button("Zrušit", role: .cancel) { }
                Button("Přidat") {
                    if !newGuitarName.isEmpty {
                        dataManager.addGuitar(name: newGuitarName)
                    }
                }
            }
        }
    }
    
    // Pomocná funkce pro barvu
    func colorForStringStatus(days: Int) -> Color {
        switch days {
        case 0...30: return .green
        case 31...90: return .yellow
        default: return .red
        }
    }
    
    private func schedule() {
        guard let date = dateFormatter.date(from: notificationTimeStr) else { return }
        NotificationManager.shared.scheduleNotification(at: date)
    }
    
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }
}

// --- TOTO JE TA CHYBĚJÍCÍ ČÁST ---
struct StatItem: View {
    let value: String
    let title: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.orange)
            
            Text(value)
                .font(.title2).bold()
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}
