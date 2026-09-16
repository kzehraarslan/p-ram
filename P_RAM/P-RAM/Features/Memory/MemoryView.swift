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
            List {
                if items.isEmpty {
                    ContentUnavailableView(
                        "Henüz bir şey yok",
                        systemImage: "tray",
                        description: Text("Aklında kalmasını istediğin bir şeyi bırak.")
                    )
                } else {
                    ForEach(items) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title)
                                .font(.headline)

                            Text(item.type.rawValue.capitalized)
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text(item.createdAt, style: .date)
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Memory")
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
