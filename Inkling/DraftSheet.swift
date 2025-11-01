//
//  DraftSheet.swift
//  Inkling
//
//  Created by Karina Schreiber on 19/10/2025.
//

import SwiftUI
import PencilKit

struct DraftsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var scale
    // Pass back the selected draft URL; caller can load drawing+color.
    let onPick: (URL) -> Void

    // Store URLs returned by DraftStore.list()
    @State private var drafts: [URL] = DraftStore.list()
    @State private var toDelete: URL?

    private func name(for url: URL) -> String {
        url.deletingPathExtension().lastPathComponent
    }

    private func modifiedDate(for url: URL) -> Date {
        (try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? Date()
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(drafts, id: \.self) { url in
                    HStack(spacing: 12) {
                        if let thumb = thumbnail(for: url, max: 80, scale: scale) {
                            Image(uiImage: thumb)
                                .resizable()
                                .frame(width: 56, height: 56)
                                .cornerRadius(8)
                        } else {
                            // Fallback thumbnail placeholder
                            Rectangle()
                                .fill(Color.secondary.opacity(0.2))
                                .frame(width: 56, height: 56)
                                .cornerRadius(8)
                        }

                        VStack(alignment: .leading) {
                            Text(name(for: url)).font(.headline)
                            Text(modifiedDate(for: url).formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onPick(url)
                        dismiss()
                    }
                    .swipeActions {
                        Button(role: .destructive) {
                            toDelete = url
                        } label: { Label("Delete", systemImage: "trash") }
                    }
                }
            }
            .navigationTitle("Drafts")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        drafts = DraftStore.list()
                    } label: { Image(systemName: "arrow.clockwise") }
                }
            }
            .alert("Delete draft?", isPresented: Binding(get: { toDelete != nil }, set: { _ in })) {
                Button("Cancel", role: .cancel) { toDelete = nil }
                Button("Delete", role: .destructive) {
                    if let url = toDelete { DraftStore.delete(at: url) }
                    drafts = DraftStore.list()
                    toDelete = nil
                }
            } message: {
                Text(name(for: toDelete ?? URL(fileURLWithPath: "")))
            }
        }
    }
}

#Preview {
    DraftsSheet { _ in }
}
