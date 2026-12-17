//
//  ModalType.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import Foundation

/// The way a `NavigationDestination` is presented in a `ModalStack`
public enum ModalType {
	case sheet
    #if !os(macOS)
	case fullScreen
    #endif
    case alert
    case confirmationDialog
}
