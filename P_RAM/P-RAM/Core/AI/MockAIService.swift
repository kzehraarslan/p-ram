//
//  MockAIService.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation

final class MockAIService: AIService {

    func interpret(_ input: String) async throws -> MemoryInterpretation {
        let normalized = input.lowercased()

        if normalized.contains("hatırlat")
            || normalized.contains("sınav")
            || normalized.contains("randevu") {

            return MemoryInterpretation(
                title: input,
                type: .reminder,
                deadline: nil,
                listItems: []
            )
        }

        if input.contains(",") {
            let items = input
                .split(separator: ",")
                .map {
                    $0.trimmingCharacters(in: .whitespacesAndNewlines)
                }
                .filter { !$0.isEmpty }

            return MemoryInterpretation(
                title: "Alınacaklar",
                type: .list,
                deadline: nil,
                listItems: items
            )
        }

        return MemoryInterpretation(
            title: input,
            type: .task,
            deadline: nil,
            listItems: []
        )
    }
}
