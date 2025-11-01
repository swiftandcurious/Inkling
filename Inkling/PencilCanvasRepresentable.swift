//
//  PencilCanvasRepresentable.swift
//  Inkling
//
//  Created by swiftandcurious on 19/10/2025.
//

import SwiftUI
import PencilKit

@MainActor
struct PencilCanvasRepresentable: UIViewRepresentable {
    @ObservedObject var controller: CanvasController
    var showsToolPicker: Bool
    @Binding var canvasColor: Color

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = controller.canvas
        canvas.drawingPolicy = .anyInput
        canvas.backgroundColor = UIColor(canvasColor)
        
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        if uiView.window != nil {
            attachToolPickerIfNeeded(to: uiView)
        }

        if let picker = controller.toolPicker {
            picker.setVisible(showsToolPicker, forFirstResponder: uiView)
            if showsToolPicker {
                Task { @MainActor in uiView.becomeFirstResponder() }
            }
        }
    }

    private func attachToolPickerIfNeeded(to canvas: PKCanvasView) {
        guard canvas.window != nil else { return }

        if let picker = controller.toolPicker {
            picker.addObserver(canvas)
            picker.setVisible(true, forFirstResponder: canvas)
            return
        }

        let picker = PKToolPicker()
        controller.toolPicker = picker

        picker.addObserver(canvas)
        picker.setVisible(true, forFirstResponder: canvas)
    }
}
