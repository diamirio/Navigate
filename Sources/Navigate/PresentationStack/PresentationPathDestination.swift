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
    public let onDismiss: (() -> Void)?

    /// Unique per presentation (not part of equality), used to handle each dismissal exactly once
    let presentationID = UUID()

    public init<D: NavigationDestination>(_ destination: D, type: PresentationType, onDismiss: (() -> Void)? = nil) {
        self.destination = destination
        self.type = type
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
