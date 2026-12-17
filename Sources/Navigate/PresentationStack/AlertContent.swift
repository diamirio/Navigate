//
//  AlertContent.swift
//  Navigate
//

import SwiftUI

/// Describes a complete alert (title, actions and message) presented by a `PresentationStack`.
///
/// Return it from the closure of `alertDestination(for:content:)`, typically from one `switch`
/// over your destination type, so everything that belongs to one alert stays together:
///
/// ```swift
/// .alertDestination(for: MyAlert.self) { alert in
///     switch alert {
///     case .deleteItem(let name):
///         AlertContent("Delete \(name)?") {
///             Button("Delete", role: .destructive) { ... }
///             Button("Cancel", role: .cancel) {}
///         } message: {
///             Text("This cannot be undone.")
///         }
///     }
/// }
/// ```
public struct AlertContent {
    let title: Text
    let actions: AnyView
    let message: AnyView?

    private init(title: Text, actions: AnyView, message: AnyView?) {
        self.title = title
        self.actions = actions
        self.message = message
    }

    public init<A: View, M: View>(
        _ title: Text,
        @ViewBuilder actions: () -> A,
        @ViewBuilder message: () -> M
    ) {
        self.init(title: title, actions: AnyView(actions()), message: AnyView(message()))
    }

    public init<A: View>(
        _ title: Text,
        @ViewBuilder actions: () -> A
    ) {
        self.init(title: title, actions: AnyView(actions()), message: nil)
    }

    public init<A: View, M: View>(
        _ titleKey: LocalizedStringKey,
        @ViewBuilder actions: () -> A,
        @ViewBuilder message: () -> M
    ) {
        self.init(Text(titleKey), actions: actions, message: message)
    }

    public init<A: View>(
        _ titleKey: LocalizedStringKey,
        @ViewBuilder actions: () -> A
    ) {
        self.init(Text(titleKey), actions: actions)
    }

    @_disfavoredOverload
    public init<S: StringProtocol, A: View, M: View>(
        _ title: S,
        @ViewBuilder actions: () -> A,
        @ViewBuilder message: () -> M
    ) {
        self.init(Text(title), actions: actions, message: message)
    }

    @_disfavoredOverload
    public init<S: StringProtocol, A: View>(
        _ title: S,
        @ViewBuilder actions: () -> A
    ) {
        self.init(Text(title), actions: actions)
    }
}

/// Describes a complete confirmation dialog (title, actions and message) presented by a `PresentationStack`.
///
/// Return it from the closure of `confirmationDialogDestination(for:content:)`.
/// See `AlertContent` for the recommended `switch` style.
public struct ConfirmationDialogContent {
    let title: Text
    let titleVisibility: Visibility
    let actions: AnyView
    let message: AnyView?

    private init(title: Text, titleVisibility: Visibility, actions: AnyView, message: AnyView?) {
        self.title = title
        self.titleVisibility = titleVisibility
        self.actions = actions
        self.message = message
    }

    public init<A: View, M: View>(
        _ title: Text,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: () -> A,
        @ViewBuilder message: () -> M
    ) {
        self.init(title: title, titleVisibility: titleVisibility, actions: AnyView(actions()), message: AnyView(message()))
    }

    public init<A: View>(
        _ title: Text,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: () -> A
    ) {
        self.init(title: title, titleVisibility: titleVisibility, actions: AnyView(actions()), message: nil)
    }

    public init<A: View, M: View>(
        _ titleKey: LocalizedStringKey,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: () -> A,
        @ViewBuilder message: () -> M
    ) {
        self.init(Text(titleKey), titleVisibility: titleVisibility, actions: actions, message: message)
    }

    public init<A: View>(
        _ titleKey: LocalizedStringKey,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: () -> A
    ) {
        self.init(Text(titleKey), titleVisibility: titleVisibility, actions: actions)
    }

    @_disfavoredOverload
    public init<S: StringProtocol, A: View, M: View>(
        _ title: S,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: () -> A,
        @ViewBuilder message: () -> M
    ) {
        self.init(Text(title), titleVisibility: titleVisibility, actions: actions, message: message)
    }

    @_disfavoredOverload
    public init<S: StringProtocol, A: View>(
        _ title: S,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: () -> A
    ) {
        self.init(Text(title), titleVisibility: titleVisibility, actions: actions)
    }
}
