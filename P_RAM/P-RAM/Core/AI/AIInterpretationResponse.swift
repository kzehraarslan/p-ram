//
//  AIInterpretationResponse.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation

struct AIInterpretationResponse: Codable, Sendable {
    let title: String
    let type: MemoryItemType
    let deadline: Date?
    let listItems: [String]
    let reminderStrategy: [Int]?

    enum CodingKeys: String, CodingKey {
        case title
        case type
        case deadline
        case listItems = "list_items"
        case reminderStrategy = "reminder_strategy"
    }
}
