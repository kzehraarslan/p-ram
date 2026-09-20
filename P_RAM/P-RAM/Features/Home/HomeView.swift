//swift
//
//  HomeView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//

import SwiftUI

struct HomeView: View {
    @State private var isShowingCapture = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Text("What's on today?")
                    .font(.largeTitle)
                    .fontWeight(.semibold)

                Text("Leave what's on your mind here.")
                    .foregroundStyle(.secondary)

                Button {
                    isShowingCapture = true
                } label: {
                    Label("Leave it with me", systemImage: "plus")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)

                Spacer()
            }
            .padding()
            .navigationTitle(Text("Home"))
            .sheet(isPresented: $isShowingCapture) {
                CaptureContainerView()
            }
        }
    }
}
