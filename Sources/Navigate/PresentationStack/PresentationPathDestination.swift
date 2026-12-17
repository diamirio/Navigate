//
//  PresentationPathDestination.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

/// Helper for holding the `destination` with the presentation type
/// Needed for binding the path of the `PresentationStack`
public struct PresentationPathDestination: NavigationDestination {
    public let destination: any NavigationDestination
    public let type: PresentationType

    /// The view a confirmation dialog points at when it is shown as a popover, marked with
    /// `confirmationDialogAnchor(_:)` (not part of equality). Other presentation types ignore it.
    public let anchor: AnyHashable?

    public let onDismiss: (() -> Void)?

    /// Unique per presentation (not part of equality), used to handle each dismissal exactly once
    let presentationID = UUID()

    public init<D: NavigationDestination>(
        _ destination: D,
        type: PresentationType,
        anchor: AnyHashable? = nil,
        onDismiss: (() -> Void)? = nil
    ) {
        self.destination = destination
        self.type = type
        self.anchor = anchor
        self.onDismiss = onDismiss
    }

    func unwrap<D: NavigationDestination>() -> D {
        destination as! D
    }

    public func unwrap<D: NavigationDestination>(_ type: D.Type) -> D? {
        destination as? D
    }

    public var id: AnyHashable {
        destination.id as! AnyHashable
    }

    public static func == (lhs: PresentationPathDestination, rhs: PresentationPathDestination) -> Bool {
        lhs.destination.hashValue == rhs.destination.hashValue
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(destination)
    }
}
