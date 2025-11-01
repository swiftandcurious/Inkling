//
//  CanvasController.swift
//  Inkling
//
//  Created by swiftandcurious on 19/10/2025.
//

import Combine
import PencilKit
import UIKit

@MainActor
final class CanvasController: ObservableObject {
    let canvas = PKCanvasView()
    var toolPicker: PKToolPicker?
    @Published var undoCount = 0
    private var cancellables = Set<AnyCancellable>()

    init() {
        // Listen for undo/redo changes
        NotificationCenter.default.publisher(for: .NSUndoManagerDidUndoChange)
            .merge(with: NotificationCenter.default.publisher(for: .NSUndoManagerDidRedoChange))
            .sink { [weak self] _ in self?.undoCount += 1 }
            .store(in: &cancellables)

        // Also when new actions are registered
        NotificationCenter.default.publisher(for: .NSUndoManagerWillCloseUndoGroup)
            .sink { [weak self] _ in self?.undoCount += 1 }
            .store(in: &cancellables)
    }
}
