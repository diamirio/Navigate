//
//  PresentationLevelModifier.swift
//  Navigate
//

import SwiftUI

/// Attaches every presentation type for one level (`idx`) of the `PresentationStack` path.
/// The root of the stack uses `idx` 0, every presented sheet / full screen cover attaches the next level.
///
/// The modifiers only read the rendered `path`. Dismissals are reported to the `PresentationStack`
/// via the environment, which applies them to the current path.
struct PresentationLevelModifier: ViewModifier {
    let path: [PresentationPathDestination]

    let idx: Int

    let mapping: PresentationMappingStorage

    func body(content: Content) -> some View {
        content
            .modifier(SheetModifier(path: path, idx: idx, mapping: mapping))
        #if !os(macOS)
            .modifier(FullScreenCoverModifier(path: path, idx: idx, mapping: mapping))
        #endif
            .modifier(AlertModifier(path: path, idx: idx, mapping: mapping))
            .modifier(ConfirmationDialogModifier(path: path, idx: idx, mapping: mapping))
    }
}
