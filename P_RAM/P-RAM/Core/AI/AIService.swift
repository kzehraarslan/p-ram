//
//  AIService.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation

protocol AIService {
    func interpret(_ input: String) async throws -> MemoryInterpretation
}
