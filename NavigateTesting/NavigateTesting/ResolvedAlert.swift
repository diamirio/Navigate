//
//  ResolvedAlert.swift
//  NavigateTesting
//

import Navigate
import SwiftUI

extension MyAlert {
    /// One switch, one complete alert per case
    @MainActor
    func content(dismissAll: @escaping () -> Void) -> AlertContent {
        switch self {
        case .deleteItem(let name):
            AlertContent("Delete \(name)?") {
                Button("Delete", role: .destructive) {
                    print("Deleted \(name)")
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This cannot be undone.")
            }
        case .logout:
            AlertContent("Log out?") {
                Button("Log out", role: .destructive) {
                    dismissAll()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This closes every open sheet.")
            }
        }
    }
}

extension MyDialog {
    /// One switch, one complete confirmation dialog per case
    @MainActor
    func content(router: Router) -> ConfirmationDialogContent {
        switch self {
        case .shareOptions:
            ConfirmationDialogContent("Share", titleVisibility: .visible) {
                Button("Copy link") {
                    print("Copied link")
                }
                Button("Share settings") {
                    // Presenting from a dialog action, applied once the dialog is dismissed
                    router.presentationPath.append(PresentationPathDestination(MyDestination.settings, type: .sheet))
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Choose how you want to share this feature.")
            }
        }
    }
}

/// Registers all alerts and confirmation dialogs.
/// A `ViewModifier` so the actions can access the environment (e.g. `dismissAllPresentations` or the `Router`).
struct MyAlertDestinations: ViewModifier {
    @Environment(Router.self)
    private var router

    @Environment(\.dismissAllPresentations)
    private var dismissAllPresentations

    func body(content: Content) -> some View {
        content
            .alertDestination(for: MyAlert.self) { alert in
                alert.content(dismissAll: dismissAllPresentations)
            }
            .confirmationDialogDestination(for: MyDialog.self) { dialog in
                dialog.content(router: router)
            }
    }
}
