//
//  SwiftDataMemoryItemRepositoryTests.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation
import SwiftData
import Testing
@testable import P_RAM

struct SwiftDataMemoryItemRepositoryTests {

    @Test
    func savesAndFetchesMemoryItem() throws {
        let container = try ModelContainer(
            for: MemoryItem.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        let context = ModelContext(container)
        let repository = SwiftDataMemoryItemRepository(modelContext: context)

        let item = MemoryItem(
            rawInput: "Süt al",
            title: "Süt al",
            type: .task
        )

        try repository.save(item)

        let items = try repository.fetchAll()

        #expect(items.count == 1)
        #expect(items.first?.title == "Süt al")
        #expect(items.first?.type == .task)
    }

    @Test
    func deletesMemoryItem() throws {
        let container = try ModelContainer(
            for: MemoryItem.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        let context = ModelContext(container)
        let repository = SwiftDataMemoryItemRepository(modelContext: context)

        let item = MemoryItem(
            rawInput: "Silinecek görev",
            title: "Silinecek görev",
            type: .task
        )

        try repository.save(item)
        try repository.delete(item)

        let items = try repository.fetchAll()

        #expect(items.isEmpty)
    }
}
