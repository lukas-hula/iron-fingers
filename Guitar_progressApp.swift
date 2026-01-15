//
//  Guitar_progressApp.swift
//  Guitar progress
//
//  Created by Lukas Hula on 11.01.2026.
//

import SwiftUI

@main
struct Guitar_progressApp: App {
    
    init() {
        let _ = NotificationManager.shared
    }
    
    var body: some Scene {
        WindowGroup {
            DashboardView()
        }
    }
}
