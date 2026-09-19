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
        request.timeoutInterval = 25
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )
        request.httpBody = try JSONEncoder().encode(requestBody)

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            if error.code == .timedOut {
                throw AIServiceError.timeout
            }

            throw AIServiceError.network
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200..<300:
            break

        case 422:
            throw AIServiceError.invalidRequest

        case 503:
            throw AIServiceError.serviceUnavailable

        case 504:
            throw AIServiceError.timeout

        default:
            throw AIServiceError.invalidResponse
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        do {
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

        } catch {
            throw AIServiceError.invalidResponse
        }
    }
}

enum AIServiceError: Error {
    case invalidRequest
    case serviceUnavailable
    case timeout
    case network
    case invalidResponse
}
