//
//  Action.swift
//  Navigate
//

import Foundation

/// Wraps a closure so it can be embedded in a `NavigationDestination`'s associated values without
/// breaking `Hashable`. Equality and hashing are based on identity, not on what the closure does —
/// two `Action`s are only equal if they're the exact same instance.
public struct Action: Identifiable, Hashable {
    public let id = UUID()
    private let body: () -> Void

    public init(_ body: @escaping () -> Void) {
        self.body = body
    }

    public func run() { body() }

    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension Equatable where Self: Identifiable, ID: Equatable {
    /// Identity-based equality for types that don't define their own: two instances are equal
    /// exactly when their `id`s are, regardless of any other (e.g. non-`Equatable`) stored state.
    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
}
