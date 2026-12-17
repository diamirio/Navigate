//
//  ResolvedDestinationView.swift
//  NavigateTesting
//
//  Created by Alexander Kauer on 25.08.25.
//

import Navigate
import SwiftUI

struct ResolvedDestinationView: View {
    
    let destination: MyDestination
    
    var body: some View {
        switch destination {
        case .featureA:
            FeatureAView()
        case .featureB:
            FeatureBView()
        case .featureC:
            FeatureCView()
        case .featureD:
            FeatureDView()
        case .settings:
            SettingsView()
        case .profile:
            ProfileView()
        case .dialogLab:
            DialogLabView()
        }
    }
}

extension View {
    /// SwiftUI navigation destination convenience
    func myNavigatationDestinations() -> some View {
        self.navigationDestination(for: MyDestination.self) { destination in
            ResolvedDestinationView(destination: destination)
        }
    }
    
    /// All presentation destinations of the app:
    /// sheets / full screen covers wrapped in NavigationStack to support SwiftUI navigation and toolbar,
    /// plus alerts and confirmation dialogs (see `ResolvedAlert.swift`)
    func myPresentationDestinations() -> some View {
        self.presentationDestination(for: MyDestination.self) { destination in
            NavigationStack {
                ResolvedDestinationView(destination: destination)
                    .myNavigatationDestinations()
            }
        }
        .modifier(MyAlertDestinations())
        .modifier(LabDialogDestinations())
    }
}
