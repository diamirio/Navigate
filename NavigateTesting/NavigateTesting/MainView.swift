//
//  MainView.swift
//  NavigateTesting
//
//  Created by Alexander Kauer on 17.07.25.
//

import Navigate
import SwiftUI

struct MainView: View {
    
    @State
    private var router = Router()
    
    var body: some View {
        PresentationStack(path: $router.presentationPath) {
            TabView(selection: $router.mainTab) {
                Tab("Home", systemImage: "house", value: .home) {
                    NavigationStack(path: $router.homeTabPath) {
                        FeatureAView()
                            .myNavigatationDestinations()
                            .toolbar {
                                ToolbarItem(placement: .topBarTrailing) {
                                    SheetLink(destination: .settings) {
                                        Image(systemName: "gearshape")
                                    }
                                }
                            }
                    }
                }
                
                Tab("Feature B", systemImage: "pencil", value: .tab) {
                    NavigationStack(path: $router.tabPath) {
                        FeatureBView()
                            .myNavigatationDestinations()
                    }
                }
            }
            .myPresentationDestinations()
        }
        .environment(router)
    }
}




#Preview {
    MainView()
}
