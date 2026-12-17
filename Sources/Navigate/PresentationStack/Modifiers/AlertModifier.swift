//
//  AlertModifier.swift
//  Navigate
//

import SwiftUI

/// Presents the alert at `idx` of the path (if any). Alerts are always the last element of the path,
/// so there is no nested presentation level inside the alert.
struct AlertModifier: ViewModifier {
    let path: [PresentationPathDestination]

    let idx: Int

    let mapping: PresentationMappingStorage

    @Environment(\.dialogDidDismiss)
    private var dialogDidDismiss

    private func resolve(_ path: [PresentationPathDestination]) -> (item: PresentationPathDestination, content: AlertContent)? {
        guard path.count > idx && path[idx].type == .alert else { return nil }
        let item = path[idx]
        guard let content = mapping.alertMapping[ObjectIdentifier(type(of: item.destination))] else {
            print("missing alert destination modifier for \(type(of: item.destination))")
            return nil
        }
        return (item, content(item))
    }

    func body(content: Content) -> some View {
        let renderedPath = path
        let alert = resolve(renderedPath)

        let isPresented = Binding {
            alert != nil
        } set: { presented in
            guard !presented, let item = alert?.item else { return }
            dialogDidDismiss(item, idx, renderedPath)
        }

        content
            .alert(alert?.content.title ?? Text(verbatim: ""), isPresented: isPresented) {
                alert?.content.actions
            } message: {
                alert?.content.message
            }
    }
}
