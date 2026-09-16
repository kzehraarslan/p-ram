//
//  ContentView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import SwiftUI

struct ContentView: View {
    @Environment(AppDependencies.self) private var dependencies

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
