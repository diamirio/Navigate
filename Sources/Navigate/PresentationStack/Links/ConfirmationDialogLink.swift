//
//  ConfirmationDialogLink.swift
//  Navigate
//

import SwiftUI

/// A view that controls a presentation as a Confirmation Dialog in a `PresentationStack`.
/// The dialog content is registered with `confirmationDialogDestination(for:content:)`.
public struct ConfirmationDialogLink<Label: View>: View {
    private let label: Label
    private let destination: any NavigationDestination
    private let role: ButtonRole?
    private let onDismiss: (() -> Void)?

    @Environment(\.present)
    private var present

    /// The link is the anchor of its dialog, see `confirmationDialogAnchor(_:)`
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
            present(destination, .confirmationDialog, onDismiss, anchorID)
        } label: {
            label
        }
        .confirmationDialogAnchor(anchorID)
    }
}
