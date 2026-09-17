//
//  Untitled.swift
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
    private let onCaptureSuccess: () -> Void

    init(
        useCase: CaptureMemoryUseCase,
        aiService: AIService,
        onCaptureSuccess: @escaping () -> Void
    ) {
        self.useCase = useCase
        self.aiService = aiService
        self.onCaptureSuccess = onCaptureSuccess
    }
    
    func interpret() async {
        let trimmedInput = inputText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedInput.isEmpty else {
            return
        }

        isInterpreting = true
        errorMessage = nil

        do {
            interpretation = try await aiService.interpret(trimmedInput)
        } catch {
            errorMessage = "Yorumlama başarısız: \(error.localizedDescription)"

            print("P-RAM AI ERROR:")
            print(error)
        }

        isInterpreting = false
    }

    func confirmInterpretation() {
        guard let interpretation else {
            print("P-RAM SAVE ERROR: No interpretation available.")
            return
        }

        print("P-RAM: Saving MemoryItem...")
        print("Title: \(interpretation.title)")
        print("Type: \(interpretation.type)")
        print("Deadline: \(String(describing: interpretation.deadline))")
        print(
            "Reminder offsets: \(String(describing: interpretation.reminderStrategy?.offsetsInDays))"
        )

        do {
            try useCase.execute(
                rawInput: inputText,
                title: interpretation.title,
                type: interpretation.type,
                deadline: interpretation.deadline,
                reminderStrategy: interpretation.reminderStrategy
            )

            print("P-RAM: MemoryItem saved successfully.")

            inputText = ""
            self.interpretation = nil
            errorMessage = nil

            onCaptureSuccess()
        } catch {
            errorMessage = "Kaydetme başarısız: \(error.localizedDescription)"

            print("P-RAM SAVE ERROR:")
            print(error)
        }
    }

    func editInterpretation() {
        interpretation = nil
        errorMessage = nil
    }
}

