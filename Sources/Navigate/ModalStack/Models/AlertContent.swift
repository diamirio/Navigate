//
//  AlertContent.swift
//  Navigate
//

import SwiftUI

/// Describes a complete alert (title, actions and message) presented by a `ModalStack`.
///
/// Return it from the closure of `alertDestination(for:content:)`.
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


