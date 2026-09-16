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

    init(useCase: CaptureMemoryUseCase) {
        self.useCase = useCase
    }

    func capture() {
        let trimmedInput = inputText.trimmingCharacters(in: .whitespacesAndNewlines)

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
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

