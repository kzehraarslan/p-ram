//
//  MemoryView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//

import SwiftUI
import SwiftData

struct MemoryView: View {

    private enum Filter: String, CaseIterable {
        case active = "Active"
        case past = "Past"
    }

    @Query(
        sort: \MemoryItem.createdAt,
        order: .reverse
    )
    private var items: [MemoryItem]

    @State private var filter: Filter = .active

    private var filteredItems: [MemoryItem] {
        switch filter {
        case .active:
            return items.filter {
                $0.status == .active
            }

        case .past:
            return items.filter {
                $0.status == .completed
                    || $0.status == .archived
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                Picker("Memory filter", selection: $filter) {
                    ForEach(Filter.allCases, id: \.self) { filter in
                        Text(filter.rawValue)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top)

                Group {
                    if filteredItems.isEmpty {
                        ContentUnavailableView(
                            emptyTitle,
                            systemImage: emptySystemImage,
                            description: Text(emptyDescription)
                        )
                    } else {
                        List(filteredItems) { item in
                            NavigationLink {
                                MemoryDetailView(item: item)
                            } label: {
                                MemoryItemRow(item: item)
                            }
                        }
                        .listStyle(.plain)
                    }
                }
            }
            .navigationTitle("Memory")
        }
    }

    private var emptyTitle: String {
        switch filter {
        case .active:
            return "Henüz bir şey bırakmadın"
        case .past:
            return "Geçmişte bir şey yok"
        }
    }

    private var emptySystemImage: String {
        switch filter {
        case .active:
            return "tray"
        case .past:
            return "archivebox"
        }
    }

    private var emptyDescription: String {
        switch filter {
        case .active:
            return "Aklında kalmasını istediğin bir şeyi uygulamaya bırak."
        case .past:
            return "Tamamlanan veya arşivlenen şeyler burada görünecek."
        }
    }
}

private struct MemoryItemRow: View {

    let item: MemoryItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            HStack {
                Text(item.title)
                    .font(.headline)

                Spacer()

                if item.status != .active {
                    Text(item.status.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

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
    MemoryView()
        .modelContainer(
            for: MemoryItem.self,
            inMemory: true
        )
}
