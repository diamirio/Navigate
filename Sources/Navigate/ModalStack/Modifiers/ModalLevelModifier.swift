//
//  ModalLevelModifier.swift
//  Navigate
//

import SwiftUI

/// Attaches every presentation type for one level (`idx`) of the `ModalStack` path.
/// The root of the stack uses `idx` 0, every presented sheet / full screen cover attaches the next level.
///
/// The modifiers only read the rendered `path`. Dismissals are reported to the `ModalStack`
/// via the environment, which applies them to the current path.
struct ModalLevelModifier: ViewModifier {
    let path: [ModalPathDestination]

    let idx: Int

    let mapping: ModalMappingStorage

    /// The alert on screen at this level
    @State
    private var presentedDialog: ModalPathDestination?

    func body(content: Content) -> some View {
        content
            .modifier(SheetModifier(path: path, idx: idx, mapping: mapping))
        #if !os(macOS)
            .modifier(FullScreenCoverModifier(path: path, idx: idx, mapping: mapping))
        #endif
            .modifier(AlertModifier(path: path, idx: idx, mapping: mapping, presentedDialog: $presentedDialog))
    }
}

extension Optional where Wrapped == ModalPathDestination {
    /// Whether `self`, the alert on screen, has to be dismissed before `item` can be presented.
    ///
    /// SwiftUI does not update an alert that is already on screen. If the path holds
    /// a different item at its index by now, the alert on screen is dismissed first and the new item is
    /// presented once that dismissal is finished.
    func blocks(_ item: ModalPathDestination?) -> Bool {
        guard let self else { return false }
        return self.presentationID != item?.presentationID
    }
}
