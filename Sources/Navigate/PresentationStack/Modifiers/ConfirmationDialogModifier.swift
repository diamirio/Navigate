//
//  ConfirmationDialogModifier.swift
//  Navigate
//

import SwiftUI

/// Presents the confirmation dialog at `idx` of the path (if any). Confirmation dialogs are always the last element
/// of the path, so there is no nested presentation level inside the dialog.
struct ConfirmationDialogModifier: ViewModifier {
    let path: [PresentationPathDestination]

    let idx: Int

    let mapping: PresentationMappingStorage

    @Environment(\.dialogDidDismiss)
    private var dialogDidDismiss

    private func resolve(_ path: [PresentationPathDestination]) -> (item: PresentationPathDestination, content: ConfirmationDialogContent)? {
        guard path.count > idx && path[idx].type == .confirmationDialog else { return nil }
        let item = path[idx]
        guard let content = mapping.confirmationDialogMapping[ObjectIdentifier(type(of: item.destination))] else {
            print("missing confirmation dialog destination modifier for \(type(of: item.destination))")
            return nil
        }
        return (item, content(item))
    }

    func body(content: Content) -> some View {
        let renderedPath = path
        let dialog = resolve(renderedPath)

        let isPresented = Binding {
            dialog != nil
        } set: { presented in
            guard !presented, let item = dialog?.item else { return }
            dialogDidDismiss(item, idx, renderedPath)
        }

        content
            .confirmationDialog(
                dialog?.content.title ?? Text(verbatim: ""),
                isPresented: isPresented,
                titleVisibility: dialog?.content.titleVisibility ?? .automatic
            ) {
                dialog?.content.actions
            } message: {
                dialog?.content.message
            }
    }
}
