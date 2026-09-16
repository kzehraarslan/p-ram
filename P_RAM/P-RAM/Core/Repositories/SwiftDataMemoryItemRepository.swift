//
//  SwiftDataMemoryItemRepository.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation
import SwiftData

final class SwiftDataMemoryItemRepository: MemoryItemRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func save(_ item: MemoryItem) throws {
        modelContext.insert(item)
        try modelContext.save()
    }

    func fetchAll() throws -> [MemoryItem] {
        let descriptor = FetchDescriptor<MemoryItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        return try modelContext.fetch(descriptor)
    }

    func delete(_ item: MemoryItem) throws {
        modelContext.delete(item)
        try modelContext.save()
    }
}
