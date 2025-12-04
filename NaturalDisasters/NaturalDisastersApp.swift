//
//  NaturalDisastersApp.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import SwiftUI

@main
struct NaturalDisastersApp: App {
    init() {
        _ = NotificationManager.shared
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
