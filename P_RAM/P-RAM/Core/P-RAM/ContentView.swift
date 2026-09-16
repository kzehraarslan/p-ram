//
//  ContentView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            MemoryView()
                .tabItem {
                    Label("Memory", systemImage: "tray.full")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(
            for: MemoryItem.self,
            inMemory: true
        )
}
