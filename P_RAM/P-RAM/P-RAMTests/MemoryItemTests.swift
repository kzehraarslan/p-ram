//
//  MemoryItemTests.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Testing
@testable import P_RAM

struct MemoryItemTests {

    @Test
    func createsMemoryItemWithDefaultValues() {
        let item = MemoryItem(
            rawInput: "Süt al",
            title: "Süt al",
            type: .task
        )

        #expect(item.rawInput == "Süt al")
        #expect(item.title == "Süt al")
        #expect(item.type == .task)
        #expect(item.status == .active)
    }

    @Test
    func createsMemoryItemWithUniqueID() {
        let firstItem = MemoryItem(
            rawInput: "Birinci",
            title: "Birinci",
            type: .task
        )

        let secondItem = MemoryItem(
            rawInput: "İkinci",
            title: "İkinci",
            type: .task
        )

        #expect(firstItem.id != secondItem.id)
    }
}
