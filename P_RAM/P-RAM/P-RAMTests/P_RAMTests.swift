//
//  P_RAMTests.swift
//  P-RAMTests
//
//  Created by Zehra Arslan on 16.09.2026.
//

import Foundation
import Testing
@testable import P_RAM

struct P_RAMTests {

    @Test
    func remoteAIServiceMaps503ToServiceUnavailable() async throws {

        let service = RemoteAIService(
            endpoint: URL(
                string: "https://service-unavailable.test/v1/interpret"
            )!,
            session: makeMockSession()
        )

        do {
            _ = try await service.interpret("Süt al")
            Issue.record("Expected serviceUnavailable error")
        } catch let error as AIServiceError {
            guard case .serviceUnavailable = error else {
                Issue.record(
                    "Expected serviceUnavailable, got \(error)"
                )
                return
            }
        }
    }

    @Test
    func remoteAIServiceMaps504ToTimeout() async throws {

        let service = RemoteAIService(
            endpoint: URL(
                string: "https://timeout.test/v1/interpret"
            )!,
            session: makeMockSession()
        )

        do {
            _ = try await service.interpret("Süt al")
            Issue.record("Expected timeout error")
        } catch let error as AIServiceError {
            guard case .timeout = error else {
                Issue.record(
                    "Expected timeout, got \(error)"
                )
                return
            }
        }
    }

    @Test
    func remoteAIServiceMaps422ToInvalidRequest() async throws {

        let service = RemoteAIService(
            endpoint: URL(
                string: "https://invalid-request.test/v1/interpret"
            )!,
            session: makeMockSession()
        )

        do {
            _ = try await service.interpret("")
            Issue.record("Expected invalidRequest error")
        } catch let error as AIServiceError {
            guard case .invalidRequest = error else {
                Issue.record(
                    "Expected invalidRequest, got \(error)"
                )
                return
            }
        }
    }

    @Test
    func remoteAIServiceDecodesSuccessfulResponse() async throws {

        let service = RemoteAIService(
            endpoint: URL(
                string: "https://success.test/v1/interpret"
            )!,
            session: makeMockSession()
        )

        let result = try await service.interpret("Süt al")

        #expect(result.title == "Süt al")
        #expect(result.type == .task)
        #expect(result.deadline == nil)
        #expect(result.listItems.isEmpty)
        #expect(result.reminderStrategy == nil)
    }
}

private final class MockURLProtocol: URLProtocol {

    override class func canInit(
        with request: URLRequest
    ) -> Bool {
        true
    }

    override class func canonicalRequest(
        for request: URLRequest
    ) -> URLRequest {
        request
    }

    override func startLoading() {

        guard let host = request.url?.host else {
            client?.urlProtocol(
                self,
                didFailWithError: NSError(
                    domain: "MockURLProtocol",
                    code: 1,
                    userInfo: [
                        NSLocalizedDescriptionKey:
                            "Mock request has no host."
                    ]
                )
            )
            return
        }

        let statusCode: Int
        let responseData: Data

        switch host {

        case "service-unavailable.test":
            statusCode = 503
            responseData = Data()

        case "timeout.test":
            statusCode = 504
            responseData = Data()

        case "invalid-request.test":
            statusCode = 422
            responseData = Data()

        case "success.test":
            statusCode = 200

            let body = """
            {
                "title": "Süt al",
                "type": "task",
                "deadline": null,
                "list_items": [],
                "reminder_strategy": null
            }
            """

            responseData = Data(body.utf8)

        default:
            client?.urlProtocol(
                self,
                didFailWithError: NSError(
                    domain: "MockURLProtocol",
                    code: 2,
                    userInfo: [
                        NSLocalizedDescriptionKey:
                            "Unknown mock endpoint."
                    ]
                )
            )
            return
        }

        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: [
                "Content-Type": "application/json"
            ]
        )!

        client?.urlProtocol(
            self,
            didReceive: response,
            cacheStoragePolicy: .notAllowed
        )

        client?.urlProtocol(
            self,
            didLoad: responseData
        )

        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

private func makeMockSession() -> URLSession {

    let configuration = URLSessionConfiguration.ephemeral

    configuration.protocolClasses = [
        MockURLProtocol.self
    ]

    return URLSession(
        configuration: configuration
    )
}
