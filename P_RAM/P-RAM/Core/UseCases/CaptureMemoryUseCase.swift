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

    @discardableResult
    func execute(
        rawInput: String,
        title: String,
        type: MemoryItemType,
        deadline: Date? = nil,
        reminderStrategy: ReminderStrategy? = nil
    ) throws -> MemoryItem {

        let item = MemoryItem(
            rawInput: rawInput,
            title: title,
            type: type,
            deadline: deadline,
            reminderOffsetsInDays:
                reminderStrategy?.offsetsInDays ?? []
        )

        try repository.save(item)

        return item
    }
}
