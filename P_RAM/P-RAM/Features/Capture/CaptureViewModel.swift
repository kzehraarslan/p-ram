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
            errorMessage = error.localizedDescription
        }

        isInterpreting = false
    }

    func confirmInterpretation() {
        guard let interpretation else {
            return
        }

        do {
            try useCase.execute(
                rawInput: inputText,
                title: interpretation.title,
                type: interpretation.type
            )

            inputText = ""
            self.interpretation = nil
            errorMessage = nil

            onCaptureSuccess()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func editInterpretation() {
        interpretation = nil
    }
}

