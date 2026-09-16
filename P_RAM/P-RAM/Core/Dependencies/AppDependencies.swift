//
//  AppDependencies.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import SwiftData
import Observation

@MainActor
@Observable
final class AppDependencies {
    let repository: MemoryItemRepository
    let captureMemoryUseCase: CaptureMemoryUseCase

    init(modelContext: ModelContext) {
        let repository = SwiftDataMemoryItemRepository(
            modelContext: modelContext
        )

        self.repository = repository
        self.captureMemoryUseCase = CaptureMemoryUseCase(
            repository: repository
        )
    }
}
