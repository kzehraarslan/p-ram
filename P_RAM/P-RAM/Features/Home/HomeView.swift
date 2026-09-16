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

                Text("Bugün ne var?")
                    .font(.largeTitle)
                    .fontWeight(.semibold)

                Text("Aklındaki şeyleri buraya bırak.")
                    .foregroundStyle(.secondary)

                Button {
                    isShowingCapture = true
                } label: {
                    Label("Aklında kalsın", systemImage: "plus")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)

                Spacer()
            }
            .padding()
            .navigationTitle("Home")
            .sheet(isPresented: $isShowingCapture) {
                CaptureContainerView()
            }
        }
    }
}
