//
//  DataManager.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//

import Foundation
import SwiftUI
import Combine

class DataManager: ObservableObject {
    @Published var userName: String = "Rockstar"
    @Published var completedTasks: Set<String> = [] {
        didSet { saveProgress() }
    }
    
    @Published var campSchedule: [CampDay] = []
    
    // Start kempu: 8. ledna 2026
    let startDate: Date = {
        var c = DateComponents(); c.year = 2026; c.month = 1; c.day = 8
        return Calendar.current.date(from: c)!
    }()
    
    init() {
        loadProgress()
        loadProfile()
        loadGuitars()
        generateSchedule()
    }
    
    // --- VÝPOČET STREAKU (OHNĚ) ---
    var currentStreak: Int {
        var streak = 0
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // 1. Zjistíme, jestli je splněn dnešek
        if isDateCompleted(today) {
            streak += 1
        }
        
        // 2. Počítáme dozadu od včerejška
        var checkDate = calendar.date(byAdding: .day, value: -1, to: today)!
        
        // Pojistka proti nekonečné smyčce - jdeme max 100 dní zpět nebo k začátku kempu
        while checkDate >= startDate {
            if isDateCompleted(checkDate) {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            } else {
                break // Řada přerušena
            }
        }
        
        return streak
    }
    
    // Pomocná funkce: Je daný den kompletně hotový?
    private func isDateCompleted(_ date: Date) -> Bool {
        let formatter = DateFormatter()
        formatter.dateFormat = "d. M."
        let key = formatter.string(from: date)
        
        // OPRAVA: Zde pouze kontrolujeme, nic nepřidáváme.
        // Používáme 'guard let' pro bezpečné načtení scénáře z AppSchedule
        guard let scenario = AppSchedule.fullTrainingPlan[key] else { return false }
        
        let taskIds = scenario.tasks.map { $0.id.uuidString }
        if taskIds.isEmpty { return false }
        
        return taskIds.allSatisfy { completedTasks.contains($0) }
    }

    // --- ZBYTEK KÓDU ---
    var progressFactor: Double {
        let totalTasks = campSchedule.reduce(0) { $0 + $1.scenario.tasks.count }
        if totalTasks == 0 { return 0 }
        return Double(completedTasks.count) / Double(totalTasks)
    }
    
    var completedCount: Int { completedTasks.count }
    var totalCount: Int { campSchedule.reduce(0) { $0 + $1.scenario.tasks.count } }

    func toggleTask(_ taskId: String) {
        if completedTasks.contains(taskId) {
            completedTasks.remove(taskId)
        } else {
            completedTasks.insert(taskId)
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
        // Po změně stavu úkolu se UI samo překreslí a streak přepočítá
    }
    
    private func saveProgress() {
        let array = Array(completedTasks)
        UserDefaults.standard.set(array, forKey: "savedTasks")
    }
    
    private func loadProgress() {
        if let saved = UserDefaults.standard.array(forKey: "savedTasks") as? [String] {
            completedTasks = Set(saved)
        }
    }

    private func generateSchedule() {
        var days: [CampDay] = []
        let calendar = Calendar.current
        
        for i in 0..<100 {
            if let date = calendar.date(byAdding: .day, value: i, to: startDate) {
                let formatter = DateFormatter()
                formatter.dateFormat = "d. M."
                let key = formatter.string(from: date)
                
                // Zde probíhá načítání dat z AppSchedule do seznamu dnů
                if let scenario = AppSchedule.fullTrainingPlan[key] {
                    days.append(CampDay(date: date, scenario: scenario))
                }
            }
        }
        self.campSchedule = days
    }
    
    @Published var userProfile: UserProfile = UserProfile(
            nickname: "Rockstar",
            avatarSystemName: "person.crop.circle.fill",
            level: 1,
            xp: 0,
            bio: "Miluju hard rock a metal!"
        ) {
            didSet { saveProfile() }
        }
        
        // ... přidej metody pro load/save ...
        private func saveProfile() {
            if let encoded = try? JSONEncoder().encode(userProfile) {
                UserDefaults.standard.set(encoded, forKey: "userProfile")
            }
        }
        
        // Do init() přidej volání loadProfile()
        private func loadProfile() {
            if let data = UserDefaults.standard.data(forKey: "userProfile"),
               let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
                userProfile = decoded
            }
        }
    
    @Published var userGuitars: [Guitar] = [] {
        didSet { saveGuitars() }
    }
    
    func addGuitar(name: String) {
        let newGuitar = Guitar(name: name, lastRestringDate: Date())
        userGuitars.append(newGuitar)
    }
    
    func deleteGuitar(at offsets: IndexSet) {
        userGuitars.remove(atOffsets: offsets)
    }
    
    func restringGuitar(id: UUID) {
        if let index = userGuitars.firstIndex(where: { $0.id == id }) {
            userGuitars[index].lastRestringDate = Date()
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }
    
    private func saveGuitars() {
        if let encoded = try? JSONEncoder().encode(userGuitars) {
            UserDefaults.standard.set(encoded, forKey: "userGuitars")
        }
    }
    
    private func loadGuitars() {
        if let data = UserDefaults.standard.data(forKey: "userGuitars"),
           let decoded = try? JSONDecoder().decode([Guitar].self, from: data) {
            userGuitars = decoded
        }
    }
    
}
