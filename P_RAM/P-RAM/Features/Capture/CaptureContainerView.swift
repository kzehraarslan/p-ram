//
//  CaptureContainerView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import SwiftUI
import SwiftData

struct CaptureContainerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let repository = SwiftDataMemoryItemRepository(
            modelContext: modelContext
        )

        let useCase = CaptureMemoryUseCase(
            repository: repository
        )

        let viewModel = CaptureViewModel(
            useCase: useCase
        )

        NavigationStack {
            CaptureView(viewModel: viewModel)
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
    CaptureContainerView()
        .modelContainer(
            for: MemoryItem.self,
            inMemory: true
        )
}
