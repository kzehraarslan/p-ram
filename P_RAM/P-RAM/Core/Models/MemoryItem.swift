//
//  MemoryItem.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//

import Foundation
import SwiftData

enum MemoryItemType: String, Codable, Sendable {
    case reminder
    case task
    case list
}

enum MemoryItemStatus: String, Codable, Sendable {
    case active
    case completed
    case archived
}

@Model
final class MemoryItem {
    @Attribute(.unique)
    var id: UUID

    var rawInput: String
    var title: String
    var type: MemoryItemType
    var createdAt: Date
    var updatedAt: Date
    var status: MemoryItemStatus

    init(
        id: UUID = UUID(),
        rawInput: String,
        title: String,
        type: MemoryItemType,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        status: MemoryItemStatus = .active
    ) {
        self.id = id
        self.rawInput = rawInput
        self.title = title
        self.type = type
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.status = status
    }
}
