//
//  ConfirmationDialogAnchor.swift
//  Navigate
//

import SwiftUI

extension View {
    /// Marks this view as the anchor of the confirmation dialogs presented with the same `anchor`,
    /// see `ModalPathDestination.init(_:type:anchor:onDismiss:)`.
    ///
    /// A confirmation dialog shown as a popover (iPad, and iPhone since iOS 26) points at its anchor.
    /// Without one it points at the whole screen, sheet or full screen cover it is presented on.
    /// A `ConfirmationDialogLink` presents its dialog on its own button, so it needs no anchor.
    ///
    /// ```swift
    /// Button("Delete") {
    ///     path.append(ModalPathDestination(MyDialog.delete, type: .confirmationDialog, anchor: "delete"))
    /// }
    /// .confirmationDialogAnchor("delete")
    /// ```
    ///
    /// The anchor has to be on the screen, sheet or full screen cover the dialog is presented on,
    /// and its ID has to be unique there.
    public func confirmationDialogAnchor(_ id: some Hashable) -> some View {
        modifier(ConfirmationDialogAnchorModifier(anchor: AnyHashable(id)))
    }
}

/// Attaches the confirmation dialog of the enclosing presentation level to this view while the dialog's
/// anchor is `anchor`, so the dialog points at it. Used by `confirmationDialogAnchor(_:)` and `ConfirmationDialogLink`.
///
/// While on screen the anchor is registered at the level, so the level doesn't present the dialog itself,
/// see `ConfirmationDialogLinkContext`.
struct ConfirmationDialogAnchorModifier: ViewModifier {
    let anchor: AnyHashable

    @Environment(\.confirmationDialogLinkContext)
    private var linkContext

    func body(content: Content) -> some View {
        // The dialog of this level, if it is anchored here
        let dialog = linkContext?.dialog.flatMap { $0.anchor == anchor ? $0 : nil }

        content
            .confirmationDialog(
                dialog?.content.title ?? Text(verbatim: ""),
                isPresented: dialog?.isPresented ?? .constant(false),
                titleVisibility: dialog?.content.titleVisibility ?? .automatic
            ) {
                dialog?.content.actions
            } message: {
                dialog?.content.message
            }
            .onAppear {
                linkContext?.setLinkOnScreen(anchor, true)
            }
            .onDisappear {
                linkContext?.setLinkOnScreen(anchor, false)
            }
    }
}
