//
//  AlertContent.swift
//  Navigate
//

import SwiftUI

/// Describes a complete alert (title, actions and message) presented by a `ModalStack`.
///
/// Conform a type to it and return an instance from the closure of `alertDestination(for:content:)`.
/// Like `View.body`, `actions` and `message` are view builders, so you can `switch` over your destination in them.
/// `message` is optional.
@MainActor
public protocol AlertContent {
    associatedtype Actions: View
    associatedtype Message: View

    var title: Text { get }

    @ViewBuilder
    var actions: Actions { get }

    @ViewBuilder
    var message: Message { get }
}

extension AlertContent where Message == EmptyView {
    public var message: EmptyView { EmptyView() }
}
