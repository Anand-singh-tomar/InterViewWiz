//
//  IntervieWizApp.swift
//  IntervieWiz
//
//  Created by Anand Singh on 01/11/25.
//

import SwiftUI

@main
struct IntervieWizApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
