//
//  NotificationManager.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//

import Foundation
import UserNotifications

// ZMĚNA 1: Musí dědit od NSObject a implementovat Delegate
class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    
    static let shared = NotificationManager() // Singleton
    
    // ZMĚNA 2: Init musí nastavit delegáta
    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    // Vyžádání povolení
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("✅ Povolení uděleno!")
            } else if let error = error {
                print("❌ Chyba povolení: \(error.localizedDescription)")
            } else {
                print("⚠️ Uživatel zamítl notifikace.")
            }
        }
    }
    
    // Naplánování opakované notifikace
    func scheduleNotification(at date: Date) {
        // 1. Smažeme staré
        cancelNotifications()
        
        // 2. Obsah
        let content = UNMutableNotificationContent()
        content.title = "Čas na kytaru! 🎸"
        content.body = "Udrž svůj streak a dej si dnešních 15 minut."
        content.sound = .default
        
        // 3. Čas
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: date)
        
        // 4. Spoušť (opakuje se každý den)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        // 5. Požadavek
        let request = UNNotificationRequest(identifier: "DailyPractice", content: content, trigger: trigger)
        
        // 6. Přidání
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Chyba při plánování: \(error)")
            } else {
                print("⏰ Notifikace nastavena na \(components.hour!):\(components.minute!)")
            }
        }
    }
    
    // Zrušení notifikací
    func cancelNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("🗑️ Notifikace zrušeny.")
    }
    
    // --- ZMĚNA 3: TATO FUNKCE ZAJISTÍ ZOBRAZENÍ V POPŘEDÍ ---
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Říkáme systému: "Ukaž banner a přehraj zvuk, i když je appka open"
        completionHandler([.banner, .sound])
    }
}
