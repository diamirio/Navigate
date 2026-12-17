//
//  ConfirmationDialogLink.swift
//  Navigate
//

import SwiftUI

/// A view that controls a presentation as a Confirmation Dialog in a `ModalStack`.
/// The dialog content is registered with `confirmationDialogDestination(for:content:)`.
///
/// The dialog is attached to the link's button, so when it is shown as a popover (iPad, and iPhone since iOS 26)
/// it points at the link. If the link is no longer on screen, the `ModalStack` presents the dialog instead.
public struct ConfirmationDialogLink<Label: View>: View {
    private let label: Label
    private let destination: any NavigationDestination
    private let role: ButtonRole?
    private let onDismiss: (() -> Void)?

    @Environment(\.presentSheet)
    private var presentSheet

    @Environment(\.confirmationDialogLinkContext)
    private var linkContext

    /// Identifies the dialogs presented by this link, as their anchor
    @State
    private var anchorID = UUID()

    public init(
        destination: any NavigationDestination,
        role: ButtonRole? = nil,
        @ViewBuilder label: () -> Label,
        onDismiss: (() -> Void)? = nil
    ) {
        self.destination = destination
        self.role = role
        self.label = label()
        self.onDismiss = onDismiss
    }

    public var body: some View {
        // The dialog of this level, if this link presented it
        let dialog = linkContext?.dialog.flatMap { $0.anchor == AnyHashable(anchorID) ? $0 : nil }

        Button(role: role) {
            presentSheet(destination, .confirmationDialog, onDismiss, anchorID)
        } label: {
            label
        }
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
            linkContext?.setLinkOnScreen(anchorID, true)
        }
        .onDisappear {
            linkContext?.setLinkOnScreen(anchorID, false)
        }
    }
}
