//
//  CaptureMemoryUseCaseTests.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation
import SwiftData
import Testing
@testable import P_RAM

struct CaptureMemoryUseCaseTests {

    @Test
    func capturesMemoryItemThroughUseCase() throws {
        let container = try ModelContainer(
            for: MemoryItem.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        let context = ModelContext(container)
        let repository = SwiftDataMemoryItemRepository(modelContext: context)
        let useCase = CaptureMemoryUseCase(repository: repository)

        try useCase.execute(
            rawInput: "Süt al",
            title: "Süt al",
            type: .task
        )

        let items = try repository.fetchAll()

        #expect(items.count == 1)
        #expect(items.first?.rawInput == "Süt al")
        #expect(items.first?.title == "Süt al")
        #expect(items.first?.type == .task)
        #expect(items.first?.status == .active)
    }
}
