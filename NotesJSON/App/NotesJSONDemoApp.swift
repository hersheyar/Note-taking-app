//
//  NotesJSONDemoApp.swift
//  NotesJSON
//
//  Created by Andrew Hershey on 10/14/25.
//

import SwiftUI
@main struct NotesJSONDemoApp: App {
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            NotesView()
                .environment(\.managedObjectContext,
                              persistenceController.container.viewContext)
        }
    }
}
