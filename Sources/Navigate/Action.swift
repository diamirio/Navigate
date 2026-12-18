//
//  Action.swift
//  Navigate
//

import Foundation

/// Wraps a closure so it can be embedded in a `NavigationDestination`'s associated values.
///
/// ```swift
/// case deleteItem(name: String, confirm: Action)
/// // ...
/// AlertLink(destination: .deleteItem(name: "Draft", confirm: Action { viewModel.delete() })) { ... }
/// // inside the alert's actions:
/// Button("Delete") { confirm.run() }
/// ```
public struct Action: Identifiable, Hashable {
    public let id = UUID()
    private let body: () -> Void

    public init(_ body: @escaping () -> Void) {
        self.body = body
    }

    public func run() { body() }

    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
    
    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
}
