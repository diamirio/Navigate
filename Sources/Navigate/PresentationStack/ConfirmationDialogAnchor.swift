//
//  ConfirmationDialogAnchor.swift
//  Navigate
//

import SwiftUI

extension View {
    /// Marks this view as the anchor of the confirmation dialogs presented with the same `anchor`,
    /// see `PresentationPathDestination.init(_:type:anchor:onDismiss:)`.
    ///
    /// A confirmation dialog shown as a popover (iPad, and iPhone since iOS 26) points at its anchor.
    /// Without one it points at the whole screen, sheet or full screen cover it is presented on.
    /// A `ConfirmationDialogLink` presents its dialog on its own button, so it needs no anchor.
    ///
    /// ```swift
    /// Button("Delete") {
    ///     path.append(PresentationPathDestination(MyDialog.delete, type: .confirmationDialog, anchor: "delete"))
    /// }
    /// .confirmationDialogAnchor("delete")
    /// ```
    ///
    /// The anchor has to be on the screen, sheet or full screen cover the dialog is presented on,
    /// and its ID has to be unique there.
    public func confirmationDialogAnchor(_ id: some Hashable) -> some View {
        anchorPreference(key: ConfirmationDialogAnchorKey.self, value: .bounds) { [AnyHashable(id): $0] }
    }
}

/// Bounds of the confirmation dialog anchors on screen, by their ID.
///
/// The confirmation dialog modifier sits at the level of the `PresentationStack`, so it places the dialog
/// on a view at the bounds of its anchor.
struct ConfirmationDialogAnchorKey: PreferenceKey {
    static var defaultValue: [AnyHashable: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [AnyHashable: Anchor<CGRect>], nextValue: () -> [AnyHashable: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}
