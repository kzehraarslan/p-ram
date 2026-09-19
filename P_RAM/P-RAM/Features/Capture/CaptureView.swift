//
//  CaptureView..swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.

import SwiftUI

struct CaptureView: View {
    @State private var viewModel: CaptureViewModel

    init(viewModel: CaptureViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 24) {
            if let interpretation = viewModel.interpretation {
                confirmationView(interpretation)
            } else {
                inputView
            }

            Spacer()
        }
        .padding()
    }

    private var inputView: some View {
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

            Button {
                Task {
                    await viewModel.interpret()
                }
            } label: {
                if viewModel.isInterpreting {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    Text("Bırak")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(
                viewModel.inputText
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .isEmpty
                    || viewModel.isInterpreting
            )

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.caption)
            }
        }
    }

    private func confirmationView(
        _ interpretation: MemoryInterpretation
    ) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Seni şöyle anladım:")
                .font(.title2)
                .fontWeight(.semibold)

            VStack(alignment: .leading, spacing: 12) {
                Text(interpretation.title)
                    .font(.title3)
                    .fontWeight(.medium)

                Text(interpretation.type.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let deadline = interpretation.deadline {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Son tarih")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(
                            deadline.formatted(
                                date: .abbreviated,
                                time: .omitted
                            )
                        )
                        .font(.subheadline)
                    }
                }

                if let strategy = interpretation.reminderStrategy,
                   !strategy.offsetsInDays.isEmpty {

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Hatırlatma")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(
                            strategy.offsetsInDays
                                .map { "\($0) gün önce" }
                                .joined(separator: ", ")
                        )
                        .font(.subheadline)
                    }
                }

                if !interpretation.listItems.isEmpty {
                    ForEach(
                        interpretation.listItems,
                        id: \.self
                    ) { item in
                        Label(
                            item,
                            systemImage: "checkmark"
                        )
                    }
                }
            }

            HStack(spacing: 12) {
                Button("Düzenle") {
                    viewModel.editInterpretation()
                }
                .buttonStyle(.bordered)

                Button("Onayla") {
                    Task {
                        await viewModel.confirmInterpretation()
                    }
                }
                .buttonStyle(.borderedProminent)
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.caption)
            }
        }
    }
}
