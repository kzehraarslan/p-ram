//
//  P_RAMApp.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//

import SwiftUI
import SwiftData

@main
struct P_RAMApp: App {
    
    @State private var languageStore = AppLanguageStore()
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            MemoryItem.self,
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        
        do {
            return try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(
                    AppDependencies(
                        modelContext: sharedModelContainer.mainContext
                    )
                )
                .environment(languageStore)
                .environment(\.locale, languageStore.locale ?? Locale.current)
        }
        .modelContainer(sharedModelContainer)
    }
}
