//
//  ContentView.swift
//  Inkling
//
//  Created by swiftandcurious on 19/10/2025.
//

import SwiftUI
import PencilKit

struct ContentView: View {
    @StateObject private var controller = CanvasController()
    @State private var showShare = false
    @State private var exportImage: UIImage?
    @State private var showDrafts = false
    @State private var showSave = false
    @State private var draftName = ""
    @State private var showToolPicker = false
    @State private var canvasColor: Color = .white
    @State private var showCanvasColorPicker = false
    @Environment(\.displayScale) private var displayScale

    var body: some View {
            
        NavigationStack {
            
            PencilCanvasRepresentable(
                controller: controller,
                showsToolPicker: showToolPicker,
                canvasColor: $canvasColor
            )
            .ignoresSafeArea(edges: .all)
            .toolbar {
                
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button {
                        controller.canvas.undoManager?.undo()
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                    }
                    .disabled(!(controller.canvas.undoManager?.canUndo ?? false))
                    .onChange(of: controller.undoCount) {  } // force refresh
                    
                    Button {
                        controller.canvas.undoManager?.redo()
                    } label: {
                        Image(systemName: "arrow.uturn.forward")
                    }
                    .disabled(!(controller.canvas.undoManager?.canRedo ?? false))
                    .onChange(of: controller.undoCount) {  } // force refresh
                }
                
                ToolbarItemGroup(placement: .topBarTrailing) {
                    
                    Button("Tools", systemImage: showToolPicker ? "rectangle.bottomthird.inset.fill" : "pencil.tip"
                    ) {
                        showToolPicker.toggle()
                    }
                    
                    Button("Background", systemImage: "paintpalette") {
                        showCanvasColorPicker.toggle()
                    }
                    
                    Button("Delete", systemImage: "trash") {
                        controller.canvas.drawing = PKDrawing()
                    }
                    
                    // Save draft
                    Button("Save", systemImage: "tray.and.arrow.down") {
                        draftName = ""; showSave = true
                    }
                    
                    // Open drafts
                    Button("Drafts", systemImage: "folder") {
                        showDrafts = true
                    }
                    
                    // Share (export with white background)
                    Button("Share", systemImage: "square.and.arrow.up") {
                        export()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showShare) {
            if let image = exportImage {
                ActivityView(items: [image])
            }
        }
        .sheet(isPresented: $showDrafts) {
            DraftsSheet { url in
                if let loaded = DraftStore.load(from: url) {
                    controller.canvas.drawing = loaded.drawing
                    let color = Color(loaded.color)
                    canvasColor = color
                    controller.canvas.backgroundColor = loaded.color
                }
            }
        }
        .alert("Save Draft", isPresented: $showSave) {
            TextField("Name", text: $draftName)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                
                try? DraftStore.save(
                        controller.canvas.drawing,
                        color: UIColor(canvasColor),
                        named: draftName
                    )
            }
        } message: {
            Text("Enter a name for this draft")
        }
        .onAppear {
            controller.canvas.backgroundColor = UIColor(canvasColor)
        }
        .onChange(of: canvasColor) { _, newValue in
            controller.canvas.backgroundColor = UIColor(newValue)
        }
        .sheet(isPresented: $showCanvasColorPicker) {
            SystemColorPicker(color: $canvasColor) {
                controller.canvas.backgroundColor = UIColor(canvasColor)
            }
        }
    }
    
    
    private func export() {
        let canvas = controller.canvas

        // Area to export (your current logic)
        let bounds = canvas.drawing.bounds.isEmpty
            ? CGRect(origin: .zero, size: canvas.bounds.size)
            : canvas.drawing.bounds.insetBy(dx: -8, dy: -8)

        // Render ink only
        let inkOnly = canvas.drawing.image(from: bounds, scale: displayScale)
        
        let bg = UIColor(canvasColor)
        // Composite over a solid background so Photos won't show black
        let renderer = UIGraphicsImageRenderer(size: inkOnly.size)
        let final = renderer.image { _ in
            bg.setFill()
            UIBezierPath(rect: CGRect(origin: .zero, size: inkOnly.size)).fill()
            inkOnly.draw(in: CGRect(origin: .zero, size: inkOnly.size))
        }

        exportImage = final
        showShare = true
    }
}

#Preview {
    ContentView()
}

