//
//  MemoryDetailView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//

import SwiftUI
import SwiftData

struct MemoryDetailView: View {

    @Environment(\.modelContext)
    private var modelContext

    @Environment(AppDependencies.self)
    private var dependencies

    let item: MemoryItem

    var body: some View {
        Form {

            Section("Memory") {

                Text(item.title)
                    .font(.headline)

                LabeledContent(
                    "Type",
                    value: item.type.displayName
                )

                LabeledContent(
                    "Status",
                    value: item.status.displayName
                )

                LabeledContent(
                    "Created",
                    value: item.createdAt.formatted(
                        date: .abbreviated,
                        time: .shortened
                    )
                )
            }

            if item.deadline != nil
                || !item.reminderOffsetsInDays.isEmpty {

                Section("Reminder") {

                    if let deadline = item.deadline {
                        LabeledContent(
                            "Deadline",
                            value: deadline.formatted(
                                date: .abbreviated,
                                time: .shortened
                            )
                        )
                    }

                    if !item.reminderOffsetsInDays.isEmpty {

                        let offsets = item.reminderOffsetsInDays
                            .map { "\($0) gün önce" }
                            .joined(separator: ", ")

                        LabeledContent(
                            "Schedule",
                            value: offsets
                        )
                    }
                }
            }

            Section("Original input") {
                Text(item.rawInput)
            }

            Section("Actions") {

                switch item.status {

                case .active:

                    Button("Tamamla") {
                        updateStatus(.completed)
                    }

                    Button("Arşivle") {
                        updateStatus(.archived)
                    }

                case .completed:

                    Button("Arşivle") {
                        updateStatus(.archived)
                    }

                    Button("Aktifleştir") {
                        updateStatus(.active)
                    }

                case .archived:

                    Button("Aktifleştir") {
                        updateStatus(.active)
                    }
                }
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func updateStatus(
        _ status: MemoryItemStatus
    ) {
        item.status = status
        item.updatedAt = .now

        do {
            try modelContext.save()

            switch status {

            case .active:
                Task {
                    await dependencies.notificationScheduler
                        .schedule(for: item)
                }

            case .completed, .archived:
                dependencies.notificationScheduler
                    .cancel(for: item)
            }

        } catch {
            print("P-RAM STATUS UPDATE ERROR:")
            print(error)
        }
    }
}

private extension MemoryItemStatus {

    var displayName: String {
        switch self {
        case .active:
            return "Active"

        case .completed:
            return "Completed"

        case .archived:
            return "Archived"
        }
    }
}

#Preview {
    NavigationStack {
        MemoryDetailView(
            item: MemoryItem(
                rawInput: "20 Eylül'de diferansiyel sınavım var.",
                title: "Diferansiyel sınavı",
                type: .reminder,
                deadline: Date(),
                reminderOffsetsInDays: [7, 3, 1]
            )
        )
    }
    .modelContainer(
        for: MemoryItem.self,
        inMemory: true
    )
}
