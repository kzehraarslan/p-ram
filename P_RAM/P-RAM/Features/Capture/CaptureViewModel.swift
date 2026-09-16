//
//  Untitled.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import Foundation
import Observation

@Observable
final class CaptureViewModel {
    var inputText = ""
    var errorMessage: String?

    private let useCase: CaptureMemoryUseCase
    private let onCaptureSuccess: () -> Void

    init(
        useCase: CaptureMemoryUseCase,
        onCaptureSuccess: @escaping () -> Void
    ) {
        self.useCase = useCase
        self.onCaptureSuccess = onCaptureSuccess
    }

    func capture() {
        let trimmedInput = inputText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedInput.isEmpty else {
            return
        }

        do {
            try useCase.execute(
                rawInput: trimmedInput,
                title: trimmedInput,
                type: .task
            )

            inputText = ""
            errorMessage = nil
            onCaptureSuccess()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

