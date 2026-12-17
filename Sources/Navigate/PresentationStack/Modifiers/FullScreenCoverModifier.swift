//
//  FullScreenCoverModifier.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

#if !os(macOS)
struct FullScreenCoverModifier: ViewModifier {
    let path: [PresentationPathDestination]

    let idx: Int

    let mapping: PresentationMappingStorage

    @Environment(\.presentationDidDismiss)
    private var presentationDidDismiss

    func body(content: Content) -> some View {
        let item: PresentationPathDestination? = path.count > idx && path[idx].type == .fullScreen ? path[idx] : nil

        let itemBinding = Binding {
            item
        } set: { newValue in
            guard newValue == nil, let item else { return }
            presentationDidDismiss(item, idx)
        }

        content
            .fullScreenCover(
                item: itemBinding,
                onDismiss: {
                    item?.onDismiss?()
                }
            ) { item in
                if let mapping = mapping.viewMapping[ObjectIdentifier(type(of: item.destination))] {
                    AnyView(mapping(item))
                        .modifier(PresentationLevelModifier(path: path, idx: idx + 1, mapping: self.mapping))
                } else {
                    let _ = print("missing full screen cover destination modifier")
                    EmptyView()
                }
            }
    }
}
#endif
