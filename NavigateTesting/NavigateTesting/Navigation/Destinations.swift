//
//  Destinations.swift
//  NavigateTesting
//
//  Created by Alexander Kauer on 17.07.25.
//

import Navigate
import SwiftUI

enum MyDestination: NavigationDestination {
    case featureA
    case featureB
    case featureC
    case featureD
    case settings
    case profile
    case dialogLab
    
    var id: Self { self }
}

enum MyAlert: NavigationDestination {
    case deleteItem(name: String)
    case logout

    var id: Self { self }
}

enum MyDialog: NavigationDestination {
    case shareOptions
    
    var id: Self { self }
}
    
extension NavigationLink where Destination == Never {
    
    /// NavigationLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `NavigationDestination` to navigate to
    ///   - label: The label for the `NavigationLink`
    init(destination: MyDestination, @ViewBuilder label: @escaping () -> Label) {
        self.init(value: destination, label: label)
    }
}

extension SheetLink {
    /// SheetLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `NavigationDestination` to navigate to
    ///   - label: The label for the `NavigationLink`
    ///   - onDismiss: Closure to be called when the SheetLink is dismissed
    init(destination: MyDestination, @ViewBuilder label: @escaping () -> Label, onDismiss: (() -> Void)? = nil) {
        self.init(destination: destination as any NavigationDestination, label: label, onDismiss: onDismiss)
    }
}

extension FullScreenCoverLink {
    /// FullScreenCoverLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `NavigationDestination` to navigate to
    ///   - label: The label for the `NavigationLink`
    ///   - onDismiss: Closure to be called when the FullScreenCoverLink is dismissed
    init(destination: MyDestination, @ViewBuilder label: @escaping () -> Label, onDismiss: (() -> Void)? = nil) {
        self.init(destination: destination as any NavigationDestination, label: label, onDismiss: onDismiss)
    }
}


extension AlertLink {
    /// AlertLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `MyAlert` to present
    ///   - role: The role of the button presenting the alert
    ///   - label: The label for the `AlertLink`
    ///   - onDismiss: Closure to be called when the alert is dismissed
    init(destination: MyAlert, role: ButtonRole? = nil, @ViewBuilder label: @escaping () -> Label, onDismiss: (() -> Void)? = nil) {
        self.init(destination: destination as any NavigationDestination, role: role, label: label, onDismiss: onDismiss)
    }
}

extension ConfirmationDialogLink {
    /// ConfirmationDialogLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `MyDialog` to present
    ///   - role: The role of the button presenting the dialog
    ///   - label: The label for the `ConfirmationDialogLink`
    ///   - onDismiss: Closure to be called when the dialog is dismissed
    init(destination: MyDialog, role: ButtonRole? = nil, @ViewBuilder label: @escaping () -> Label, onDismiss: (() -> Void)? = nil) {
        self.init(destination: destination as any NavigationDestination, role: role, label: label, onDismiss: onDismiss)
    }
}
