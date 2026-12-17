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
        Button(role: role) {
            presentSheet(destination, .confirmationDialog, onDismiss, anchorID)
        } label: {
            label
        }
        .confirmationDialogAnchor(anchorID)
    }
}
