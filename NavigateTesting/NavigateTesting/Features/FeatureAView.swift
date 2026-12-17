//
//  FeatureAView.swift
//  NavigateTesting
//
//  Created by Alexander Kauer on 17.07.25.
//

import Navigate
import SwiftUI

struct FeatureAView: View {
    var body: some View {
        List {
            NavigationLink(destination: .dialogLab) {
                Text("Dialog lab")
            }

            NavigationLink(destination: .featureB) {
                Text("Go to feature B")
            }
            
            SheetLink(destination: .featureB) {
                Text("Sheet to feature B")
            } onDismiss: {
                print("Sheet to feature B dismissed")
            }
            
            FullScreenCoverLink(destination: .featureB) {
                Text("FullScreenCover to feature B")
            } onDismiss: {
                print("FullScreenCover to feature B dismissed")
            }

            AlertLink(destination: .deleteItem(name: "Feature B"), role: .destructive) {
                Text("Alert: delete feature B")
            } onDismiss: {
                print("Delete alert dismissed")
            }

            ConfirmationDialogLink(destination: .shareOptions) {
                Text("Confirmation dialog: share")
            } onDismiss: {
                print("Share dialog dismissed")
            }
        }
        .navigationTitle("Feature A")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    FeatureAView()
}
