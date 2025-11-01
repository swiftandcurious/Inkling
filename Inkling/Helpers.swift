//
//  Helpers.swift
//  Inkling
//
//  Created by swiftandcurious on 19/10/2025.
//

import SwiftUI
import PencilKit

struct DrawingStore {
    static let url: URL = {
        let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return doc.appendingPathComponent("MyDrawing.data")
    }()

    static func save(_ drawing: PKDrawing) throws {
        try drawing.dataRepresentation().write(to: url, options: .atomic)
    }

    static func load() -> PKDrawing? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? PKDrawing(data: data)
    }
}

struct Draft: Identifiable, Equatable {
    let id = UUID()
    let url: URL
    let name: String
    let date: Date
}


enum DraftStore {
    private static var draftsDir: URL {
        let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return doc.appendingPathComponent("Drafts", isDirectory: true)
    }

    static func ensureDir() {
        try? FileManager.default.createDirectory(at: draftsDir, withIntermediateDirectories: true)
    }

    // Save BOTH drawing and background color in one file
    static func save(_ drawing: PKDrawing, color: UIColor, named name: String) throws {
        ensureDir()
        let sanitized = name.isEmpty ? "Untitled" : name.replacingOccurrences(of: "/", with: "-")
        let stamp = ISO8601DateFormatter().string(from: Date())
        let url = draftsDir.appendingPathComponent("\(sanitized)-\(stamp).inkling") // single-file draft

        let payload = DraftFile(
            drawingData: drawing.dataRepresentation(),
            color: .init(color)
        )
        let data = try JSONEncoder().encode(payload)
        try data.write(to: url, options: .atomic)
    }

    // Load BOTH drawing and color
    static func load(from url: URL) -> (drawing: PKDrawing, color: UIColor)? {
        guard let data = try? Data(contentsOf: url),
              let payload = try? JSONDecoder().decode(DraftFile.self, from: data),
              let drawing = try? PKDrawing(data: payload.drawingData)
        else { return nil }
        return (drawing, payload.color.uiColor)
    }

    // List drafts (same as before, but filter by new extension)
    static func list() -> [URL] {
        ensureDir()
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: draftsDir,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: [.skipsHiddenFiles]
        )) ?? []
        return urls.filter { $0.pathExtension == "inkling" }
                   .sorted {
                       let d0 = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                       let d1 = (try? $1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                       return d0 > d1
                   }
    }

    static func delete(at url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}


func thumbnail(for url: URL, max: CGFloat = 80, scale: CGFloat) -> UIImage? {
    guard let loaded = DraftStore.load(from: url) else { return nil }
    let drawing = loaded.drawing
    let bg = loaded.color

    let bounds = drawing.bounds.isEmpty
        ? CGRect(origin: .zero, size: .init(width: max, height: max))
        : drawing.bounds.insetBy(dx: -6, dy: -6)

    let ink = drawing.image(from: bounds, scale: scale)

    let renderer = UIGraphicsImageRenderer(size: .init(width: max, height: max))
    return renderer.image { _ in
        bg.setFill()
        UIBezierPath(rect: .init(origin: .zero, size: .init(width: max, height: max))).fill()
        // aspect fit ink
        let aspect = min(max / ink.size.width, max / ink.size.height)
        let sz = CGSize(width: ink.size.width * aspect, height: ink.size.height * aspect)
        let origin = CGPoint(x: (max - sz.width)/2, y: (max - sz.height)/2)
        ink.draw(in: CGRect(origin: origin, size: sz))
    }
}

import UIKit
import PencilKit

private struct DraftFile: Codable {
    let drawingData: Data
    let color: RGBA
    struct RGBA: Codable { let r: Double, g: Double, b: Double, a: Double }
}

private extension DraftFile.RGBA {
    init(_ uiColor: UIColor) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        self.init(r: .init(r), g: .init(g), b: .init(b), a: .init(a))
    }
    var uiColor: UIColor { UIColor(red: r, green: g, blue: b, alpha: a) }
}
