//
//  TestApp.swift
//  Test
//
//  Created by giovanni.catapano on 20/10/25.
//

import SwiftUI
import CoreData

@main
struct TestApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(appState)
        }
    }
}
