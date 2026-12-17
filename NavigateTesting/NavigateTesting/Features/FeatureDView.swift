//
//  FeatureDView.swift
//  NavigateTesting
//
//  Created by Alexander Kauer on 17.07.25.
//

import Navigate
import SwiftUI

struct FeatureDView: View {

    @Environment(Router.self)
    var router: Router

    /// Anchor of the confirmation dialog presented via the router
    private let shareAnchor = "featureD.share"

    var body: some View {
        List {
            Section("Confirmation dialogs") {
                // Presented by the link, the dialog is attached to this button
                ConfirmationDialogLink(destination: MyDialog.shareOptions) {
                    Text("Share (link)")
                }

                // Pushed via the router, the dialog points at the anchor
                Button("Share (router, anchored)") {
                    router.presentationPath.append(
                        PresentationPathDestination(MyDialog.shareOptions, type: .confirmationDialog, anchor: shareAnchor)
                    )
                }
                .confirmationDialogAnchor(shareAnchor)
            }

            Section {
                Button("Dismiss presentation path") {
                    router.homeTabPath = []
                    router.tabPath = []
                    router.presentationPath = []
                }
            }
        }
        .navigationTitle("Feature D")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem {
                // Presented by the link, the dialog is attached to the toolbar button
                ConfirmationDialogLink(destination: MyDialog.shareOptions) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        FeatureDView()
    }
    .previewRouter()
}
