//
//  AppDependencies.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//

import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class AppDependencies {

    let repository: MemoryItemRepository
    let captureMemoryUseCase: CaptureMemoryUseCase
    let aiService: AIService
    let notificationScheduler: LocalNotificationScheduler

    init(modelContext: ModelContext) {

        let repository = SwiftDataMemoryItemRepository(
            modelContext: modelContext
        )

        self.repository = repository

        self.captureMemoryUseCase = CaptureMemoryUseCase(
            repository: repository
        )

        self.aiService = RemoteAIService(
            endpoint: URL(
                string: "http://192.168.1.195:8000/v1/interpret"
            )!
        )

        self.notificationScheduler =
            LocalNotificationScheduler()
    }
}
