//
//  AlertModifier.swift
//  Navigate
//

import SwiftUI

/// Presents the alert at `idx` of the path (if any). Alerts are always the last element of the path,
/// so there is no nested presentation level inside the alert.
struct AlertModifier: ViewModifier {
    let path: [ModalPathDestination]

    let idx: Int

    let mapping: ModalMappingStorage

    /// The alert on screen at this level
    @Binding
    var presentedDialog: ModalPathDestination?

    @Environment(\.dialogDidDismiss)
    private var dialogDidDismiss

    @Environment(\.canPresentDialog)
    private var canPresentDialog

    private func resolve(_ path: [ModalPathDestination]) -> (item: ModalPathDestination, content: any AlertContent)? {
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
        // Inside a sheet the rendered path can still be the one from before a dismissal, see `canPresentDialog`
        let resolved = resolve(renderedPath).flatMap { canPresentDialog($0.item, idx) ? $0 : nil }
        let alert = presentedDialog.blocks(resolved?.item) ? nil : resolved

        let isPresented = Binding {
            alert != nil
        } set: { presented in
            guard !presented else { return }
            // The alert on screen, even if the path holds a different item by now
            guard let item = presentedDialog?.type == .alert ? presentedDialog : alert?.item else { return }
            if presentedDialog?.presentationID == item.presentationID {
                presentedDialog = nil
            }
            dialogDidDismiss(item, idx, renderedPath)
        }

        content
            .alert(alert?.content.title ?? Text(verbatim: ""), isPresented: isPresented) {
                alert?.content.anyActions
            } message: {
                alert?.content.anyMessage
            }
            .task(id: alert?.item.presentationID) {
                if let item = alert?.item {
                    presentedDialog = item
                }
            }
    }
}

private extension AlertContent {
    var anyActions: AnyView { AnyView(actions) }
    var anyMessage: AnyView { AnyView(message) }
}
