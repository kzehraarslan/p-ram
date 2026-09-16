//
//  CaptureView..swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import SwiftUI

struct CaptureView: View {
    @State private var viewModel: CaptureViewModel

    init(viewModel: CaptureViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text("Aklında ne var?")
                    .font(.largeTitle)
                    .fontWeight(.semibold)

                Spacer()
            }

            TextField(
                "Bir şey bırak...",
                text: $viewModel.inputText,
                axis: .vertical
            )
            .textFieldStyle(.roundedBorder)
            .lineLimit(5...10)

            Button("Bırak") {
                viewModel.capture()
            }
            .buttonStyle(.borderedProminent)
            .disabled(
                viewModel.inputText
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .isEmpty
            )

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.caption)
            }

            Spacer()
        }
        .padding()
    }
}
