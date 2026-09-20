//swift
//
//  CaptureView.swift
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
                Text("What's on your mind?")
                    .font(.largeTitle)
                    .fontWeight(.semibold)

                Spacer()
            }

            TextField(
                "Leave something here...",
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
                    Text("Leave it with me")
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
        VStack(alignment: .leading, spacing: 20) {
            Text("Here's how I understood you")
                .font(.title2)
                .fontWeight(.semibold)

            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(interpretation.title)
                        .font(.title3)
                        .fontWeight(.semibold)

                    Text(interpretation.type.displayName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let deadline = interpretation.deadline {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Deadline")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(
                            deadline.formatted(
                                date: .abbreviated,
                                time: .omitted
                            )
                        )
                        .font(.body)
                    }
                }

                if let strategy = interpretation.reminderStrategy,
                   !strategy.offsetsInDays.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Reminder")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(
                            strategy.offsetsInDays
                                .map { offset in
                                    switch offset {
                                    case 0:
                                        return "Last day"
                                    case 1:
                                        return "1 day before"
                                    default:
                                        return "\(offset) days before"
                                    }
                                }
                                .joined(separator: ", ")
                        )
                        .font(.body)
                    }
                }

                if !interpretation.listItems.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("List")
                            .font(.caption)
                            .foregroundStyle(.secondary)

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
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.thinMaterial)
            .clipShape(
                RoundedRectangle(cornerRadius: 20)
            )

            VStack(spacing: 12) {
                Button("Confirm") {
                    Task {
                        await viewModel.confirmInterpretation()
                    }
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)

                Button("Edit") {
                    viewModel.editInterpretation()
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.caption)
            }
        }
    }
}
