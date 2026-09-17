//
//  ContentView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(0)

            MemoryView()
                .tabItem {
                    Label("Memory", systemImage: "tray.full")
                }
                .tag(1)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
                .tag(2)
        }
    }
}
