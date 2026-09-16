//
//  MemoryView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//
import SwiftUI
import SwiftData

struct MemoryView: View {
    @Query(
        sort: \MemoryItem.createdAt,
        order: .reverse
    )
    private var items: [MemoryItem]

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    ContentUnavailableView(
                        "Henüz bir şey bırakmadın",
                        systemImage: "tray",
                        description: Text(
                            "Aklında kalmasını istediğin bir şeyi uygulamaya bırak."
                        )
                    )
                } else {
                    List(items) { item in
                        NavigationLink {
                            MemoryDetailView(item: item)
                        } label: {
                            MemoryItemRow(item: item)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Memory")
        }
    }
}

private struct MemoryItemRow: View {
    let item: MemoryItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.title)
                .font(.headline)

            HStack(spacing: 8) {
                Text(item.type.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("•")
                    .foregroundStyle(.tertiary)

                Text(item.createdAt, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}

extension MemoryItemType {
    var displayName: String {
        switch self {
        case .reminder:
            return "Reminder"
        case .task:
            return "Task"
        case .list:
            return "List"
        }
    }
}

#Preview {
    MemoryView()
        .modelContainer(
            for: MemoryItem.self,
            inMemory: true
        )
}
