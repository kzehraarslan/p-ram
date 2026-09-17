//
//  MemoryInterpretation.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation

struct MemoryInterpretation: Sendable {
    let title: String
    let type: MemoryItemType
    let deadline: Date?
    let listItems: [String]
    let reminderStrategy: ReminderStrategy?
}
