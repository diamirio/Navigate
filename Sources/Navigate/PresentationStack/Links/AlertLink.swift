//
//  AlertLink.swift
//  Navigate
//

import SwiftUI

/// A view that controls a presentation as an Alert in a `PresentationStack`.
/// The alert content is registered with `alertDestination(for:content:)`.
public struct AlertLink<Label: View>: View {
    private let label: Label
    private let destination: any NavigationDestination
    private let role: ButtonRole?
    private let onDismiss: (() -> Void)?

    @Environment(\.present)
    private var present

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
            present(destination, .alert, onDismiss, nil)
        } label: {
            label
        }
    }
}
