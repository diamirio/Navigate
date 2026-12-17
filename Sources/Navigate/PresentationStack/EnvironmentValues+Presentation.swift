//
//  EnvironmentValues+Presentation.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

extension EnvironmentValues {
    /// Appends a destination to the path of the enclosing `PresentationStack`.
    /// Parameters: the destination, its presentation type, its `onDismiss` and its anchor
    /// (only confirmation dialogs use it, see `confirmationDialogAnchor(_:)`).
    @Entry
    var present: (any NavigationDestination, PresentationType, (() -> Void)?, AnyHashable?) -> Void = { _, _, _, _ in }

    /// Called by sheets / full screen covers when they got dismissed by the user (e.g. swipe down or `dismiss()`).
    /// Parameters: the dismissed item and its index in the path.
    @Entry
    var presentationDidDismiss: (PresentationPathDestination, Int) -> Void = { _, _ in }

    /// Called by alerts / confirmation dialogs when they get dismissed.
    /// Parameters: the dismissed item, its index in the path and the path that was on screen while it was presented.
    @Entry
    var dialogDidDismiss: (PresentationPathDestination, Int, [PresentationPathDestination]) -> Void = { _, _, _ in }

    /// Whether an alert / confirmation dialog may be presented now: not while the stack holds the path
    /// after a dialog got dismissed, and never again once its own dismissal was handled.
    @Entry
    var canPresentDialog: (PresentationPathDestination) -> Bool = { _ in true }

    /// Dismisses every sheet, full screen cover, alert and confirmation dialog of the enclosing `PresentationStack`
    @Entry
    public var dismissAllPresentations: () -> Void = {}

    /// The confirmation dialog state of the enclosing presentation level, for its `ConfirmationDialogLink`s.
    /// Every level (root, sheet, full screen cover) provides its own, so a link only sees the dialog of its level.
    @Entry
    var confirmationDialogLinkContext: ConfirmationDialogLinkContext? = nil
}

/// Lets a `ConfirmationDialogLink` present the dialog it put into the path on its own button.
///
/// Links register their anchor ID while they are on screen. A dialog whose link is on screen is presented
/// by that link, every other dialog by the level itself. This can't be a preference: links in a toolbar are
/// hosted outside of the level's view hierarchy.
struct ConfirmationDialogLinkContext {
    /// Marks the link with the given anchor ID as on screen (`true`) or gone (`false`)
    let setLinkOnScreen: (AnyHashable, Bool) -> Void

    /// The confirmation dialog to present at the level (if any)
    let dialog: LinkedConfirmationDialog?
}

/// A confirmation dialog of a level, presented by the link whose ID is its `anchor`
struct LinkedConfirmationDialog {
    let anchor: AnyHashable?
    let content: ConfirmationDialogContent
    let isPresented: Binding<Bool>
}
