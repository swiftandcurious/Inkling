//
//  ActivityView.swift
//  Inkling
//
//  Created by swiftandcurious on 19/10/2025.
//

import SwiftUI

struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

#Preview {
    ActivityView(items: ["Hello world"])
}
