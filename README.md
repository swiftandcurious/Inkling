# Inkling: a Drawing App with PencilKit

Welcome to **Inkling**, a code-along project that shows you how to build a beautiful, full-featured drawing app in SwiftUI — powered by `PencilKit`.

This project combines the native Apple Pencil experience with SwiftUI’s declarative design, modern Swift Concurrency, and clean state management.

You’ll learn how to bridge UIKit and SwiftUI seamlessly, use the PencilKit tool picker, manage undo/redo, customize the canvas color, and save editable drafts — all wrapped in a modern liquid-glass interface.

The app will look like this:

![Inkling](Inkling_rounded.gif)

## Overview

**Inkling** guides you through creating a SwiftUI app that integrates `PencilKit` with:

1. A Native Drawing Canvas
    Using `PKCanvasView` and `PKToolPicker` for Apple Pencil and finger input.
2. Undo / Redo Controls
    Listening to `UndoManager` notifications for responsive undo and redo buttons.
3. Canvas Customization
    A native color picker to instantly change the canvas background.
4. Draft Management
    Save multiple editable drawings with background color preserved in custom `.inkling` files.
5. Export and Share
    Convert your drawing to an image and share it through the system Share Sheet.

## What You’ll Learn

- How to embed `PencilKit` inside SwiftUI using `UIViewRepresentable`.    
- How to control the `PencilKit` tool picker from SwiftUI.
- How to track undo/redo state reactively using Combine.
- How to implement a system color picker that appears instantly.
- How to save and reopen editable drafts (drawing + background color).
- How to export your drawing as a flat image ready to save or share.


## Getting Started

### **Prerequisites**

- Xcode 15 or later
- iOS 17 or later (for `PencilKit`, and modern concurrency features)

### Setup

1. Clone the Repository:
   ```bash
   git clone https://github.com/swiftandcurious/Inkling.git
   cd Inkling
   ```
2. 2. Open the Project:
    Open Inkling.xcodeproj in Xcode.
3. Run the App:
    Choose a simulator or device  and press **Cmd + R**.


---

## License

This project is licensed under the MIT License. See the LICENSE file for details.

---

Happy coding!

**Stay hungry. Stay foolish.**

— _Steve Jobs_

## 👩‍💻 About the Creator

This project is part of the [swiftandcurious](https://swiftandcurious.com) initiative — inspiring and empowering self-taught developers to explore Swift, step by step.

Created by [Karina Schreiber](https://swiftandcurious.com), a hobby app developer and curious mind.

Follow along on [X/Twitter](https://twitter.com/swiftandcurious) for more SwiftUI tutorials and code-alongs!
