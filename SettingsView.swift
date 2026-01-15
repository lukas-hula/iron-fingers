//
//  SettingsView.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    
    // Automatické ukládání do paměti telefonu
    @AppStorage("isNotificationEnabled") private var isNotificationEnabled = false
    @AppStorage("notificationTime") private var notificationTimeStr = "18:00" // Ukládáme jako String pro jednoduchost
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Připomínky")) {
                    // 1. Přepínač Zap/Vyp
                    Toggle("Denní připomínka", isOn: $isNotificationEnabled)
                        .onChange(of: isNotificationEnabled) { oldValue, newValue in
                            if newValue {
                                NotificationManager.shared.requestAuthorization()
                                schedule()
                            } else {
                                NotificationManager.shared.cancelNotifications()
                            }
                        }
                    
                    // 2. Výběr času (zobrazí se jen když je zapnuto)
                    if isNotificationEnabled {
                        DatePicker("Čas cvičení", selection: Binding(
                            get: { dateFormatter.date(from: notificationTimeStr) ?? Date() },
                            set: { newVal in
                                notificationTimeStr = dateFormatter.string(from: newVal)
                                schedule() // Přeplánovat při změně času
                            }
                        ), displayedComponents: .hourAndMinute)
                    }
                }
                
                Section(header: Text("Info")) {
                    HStack {
                        Text("Verze aplikace")
                        Spacer()
                        Text("1.0.0 (Rockstar Edition)")
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Nastavení")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Hotovo") { dismiss() }
                }
            }
        }
    }
    
    // Pomocná funkce pro přeplánování
    private func schedule() {
        guard let date = dateFormatter.date(from: notificationTimeStr) else { return }
        NotificationManager.shared.scheduleNotification(at: date)
    }
    
    // Formátovač pro převod String <-> Date
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }
}
