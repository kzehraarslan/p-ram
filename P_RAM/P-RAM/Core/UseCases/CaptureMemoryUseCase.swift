//
//  CaptureMemoryUseCase.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation

final class CaptureMemoryUseCase {
    private let repository: MemoryItemRepository

    init(repository: MemoryItemRepository) {
        self.repository = repository
    }

    func execute(
        rawInput: String,
        title: String,
        type: MemoryItemType
    ) throws {
        let item = MemoryItem(
            rawInput: rawInput,
            title: title,
            type: type
        )

        try repository.save(item)
    }
}
