//
//  EnvironmentValues+Modal.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

extension EnvironmentValues {
    /// Appends a destination (sheet, full screen cover or alert) to the path of the enclosing `ModalStack`.
    /// Parameters: the destination, its presentation type and its `onDismiss`.
	@Entry
    var presentSheet: (any NavigationDestination, ModalType, (() -> Void)?) -> Void = { _, _, _ in }
	
    /// Called by sheets / full screen covers when they got dismissed by the user (e.g. swipe down or `dismiss()`).
    /// Parameters: the dismissed item and its index in the path.
    @Entry
    var modalDidDismiss: (ModalPathDestination, Int) -> Void = { _, _ in }

    /// Called by alerts when they get dismissed.
    /// Parameters: the dismissed item, its index in the path and the path that was on screen while it was presented.
    @Entry
    var dialogDidDismiss: (ModalPathDestination, Int, [ModalPathDestination]) -> Void = { _, _, _ in }

    /// Whether an alert may be presented now at an index of the path: not while the stack holds the path
    /// after an alert got dismissed, never again once its own dismissal was handled, and only at the index
    /// it was first shown at (it moves down when the sheet beneath it leaves the path, but is dismissed with that sheet).
    @Entry
    var canPresentDialog: (ModalPathDestination, Int) -> Bool = { _, _ in true }

    /// Dismisses every sheet, full screen cover and alert of the enclosing `ModalStack`
	@Entry
	public var dismissAllModals: () -> Void = {}
}
