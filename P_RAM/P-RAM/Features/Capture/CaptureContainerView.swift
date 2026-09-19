//
//  CaptureContainerView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import SwiftUI

struct CaptureContainerView: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            CaptureView(
                viewModel: CaptureViewModel(
                    useCase: dependencies.captureMemoryUseCase,
                    aiService: dependencies.aiService,
                    notificationScheduler: dependencies.notificationScheduler,
                    onCaptureSuccess: {
                        dismiss()
                    }
                )
            )
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    Text("Capture Preview")
}
