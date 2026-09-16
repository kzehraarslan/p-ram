//
//  MemoryItemRepository..swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation

protocol MemoryItemRepository {
    func save(_ item: MemoryItem) throws
    func fetchAll() throws -> [MemoryItem]
    func delete(_ item: MemoryItem) throws
}
