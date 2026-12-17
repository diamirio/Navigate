//
//  EnvironmentValues+Presentation.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

extension EnvironmentValues {
    @Entry
    var present: (any NavigationDestination, PresentationType, (() -> Void)?) -> Void = { _, _, _ in }

    /// Called by sheets / full screen covers when they got dismissed by the user (e.g. swipe down or `dismiss()`).
    /// Parameters: the dismissed item and its index in the path.
    @Entry
    var presentationDidDismiss: (PresentationPathDestination, Int) -> Void = { _, _ in }

    /// Called by alerts / confirmation dialogs when they get dismissed.
    /// Parameters: the dismissed item, its index in the path and the path that was on screen while it was presented.
    @Entry
    var dialogDidDismiss: (PresentationPathDestination, Int, [PresentationPathDestination]) -> Void = { _, _, _ in }

    /// Dismisses every sheet, full screen cover, alert and confirmation dialog of the enclosing `PresentationStack`
    @Entry
    public var dismissAllPresentations: () -> Void = {}
}
