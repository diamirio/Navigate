//
//  PresentationType.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import Foundation

/// The way a `NavigationDestination` is presented in a `PresentationStack`
public enum PresentationType {
    case sheet
    #if !os(macOS)
    case fullScreen
    #endif
    case alert
    case confirmationDialog
}
