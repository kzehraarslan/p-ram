//
//  CaptureViewModel.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class CaptureViewModel {

    var inputText = ""
    var errorMessage: String?
    var interpretation: MemoryInterpretation?
    var isInterpreting = false

    private let useCase: CaptureMemoryUseCase
    private let aiService: AIService
    private let notificationScheduler:
        LocalNotificationScheduling
    private let onCaptureSuccess: () -> Void

    init(
        useCase: CaptureMemoryUseCase,
        aiService: AIService,
        notificationScheduler:
            LocalNotificationScheduling,
        onCaptureSuccess: @escaping () -> Void
    ) {
        self.useCase = useCase
        self.aiService = aiService
        self.notificationScheduler =
            notificationScheduler
        self.onCaptureSuccess = onCaptureSuccess
    }

    func interpret() async {

        let trimmedInput =
            inputText.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        guard !trimmedInput.isEmpty else {
            return
        }

        isInterpreting = true
        errorMessage = nil

        do {
            interpretation =
                try await aiService.interpret(
                    trimmedInput
                )

        } catch let error as AIServiceError {

            switch error {

            case .invalidRequest:
                errorMessage =
                    "Bu isteği yorumlayamadım. Metni biraz daha açık yazmayı deneyin."

            case .serviceUnavailable:
                errorMessage =
                    "Yapay zekâ servisi şu anda kullanılamıyor. Lütfen tekrar deneyin."

            case .timeout:
                errorMessage =
                    "Yorumlama çok uzun sürdü. Lütfen tekrar deneyin."

            case .network:
                errorMessage =
                    "Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin."

            case .invalidResponse:
                errorMessage =
                    "Beklenmeyen bir yanıt alındı. Lütfen tekrar deneyin."
            }

            print("P-RAM AI ERROR:")
            print(error)

        } catch {

            errorMessage =
                "Yorumlama sırasında beklenmeyen bir hata oluştu."

            print("P-RAM AI ERROR:")
            print(error)
        }

        isInterpreting = false
    }

    func confirmInterpretation() async {

        guard let interpretation else {
            print(
                "P-RAM SAVE ERROR: No interpretation available."
            )
            return
        }

        print("P-RAM: Saving MemoryItem...")
        print("Title: \(interpretation.title)")
        print("Type: \(interpretation.type)")
        print(
            "Deadline: " +
            "\(String(describing: interpretation.deadline))"
        )
        print(
            "Reminder offsets: " +
            "\(String(describing: interpretation.reminderStrategy?.offsetsInDays))"
        )

        do {

            let item = try useCase.execute(
                rawInput: inputText,
                title: interpretation.title,
                type: interpretation.type,
                deadline: interpretation.deadline,
                reminderStrategy:
                    interpretation.reminderStrategy
            )

            await notificationScheduler.schedule(
                for: item
            )

            print(
                "P-RAM: MemoryItem saved successfully."
            )

            inputText = ""
            self.interpretation = nil
            errorMessage = nil

            onCaptureSuccess()

        } catch {

            errorMessage =
                "Kaydetme başarısız. Lütfen tekrar deneyin."

            print("P-RAM SAVE ERROR:")
            print(error)
        }
    }

    func editInterpretation() {
        interpretation = nil
        errorMessage = nil
    }
}
