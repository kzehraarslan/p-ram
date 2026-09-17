//
//  RemoteAIService.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation

final class RemoteAIService: AIService {
    private let session: URLSession
    private let endpoint: URL

    init(
        endpoint: URL,
        session: URLSession = .shared
    ) {
        self.endpoint = endpoint
        self.session = session
    }

    func interpret(_ input: String) async throws -> MemoryInterpretation {
        let requestBody = AIRequest(input: input)

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw AIServiceError.invalidResponse
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let decoded = try decoder.decode(
            AIInterpretationResponse.self,
            from: data
        )

        let reminderStrategy: ReminderStrategy?

        if let offsets = decoded.reminderStrategy {
            reminderStrategy = ReminderStrategy(
                offsetsInDays: offsets
            )
        } else {
            reminderStrategy = nil
        }

        return MemoryInterpretation(
            title: decoded.title,
            type: decoded.type,
            deadline: decoded.deadline,
            listItems: decoded.listItems,
            reminderStrategy: reminderStrategy
        )
    }
}

enum AIServiceError: Error {
    case invalidResponse
}
