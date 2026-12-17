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
    
    var body: some View {
        List {
            Button("Dismiss presentation path") {
                router.homeTabPath = []
                router.tabPath = []
                router.presentationPath = []
            }
        }
        .navigationTitle("Feature D")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    FeatureBView()
        .previewRouter()
}
