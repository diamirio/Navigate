//
//  ConfirmationDialogModifier.swift
//  Navigate
//

import SwiftUI

/// Presents the confirmation dialog at `idx` of the path (if any). Confirmation dialogs are always the last element
/// of the path, so there is no nested presentation level inside the dialog.
///
/// A dialog presented by a `ConfirmationDialogLink` that is on screen is attached to the link's button.
/// Every other dialog (e.g. appended to the path in code) is presented here, pointing at its anchor,
/// see `confirmationDialogAnchor(_:)`.
struct ConfirmationDialogModifier: ViewModifier {
    let path: [PresentationPathDestination]

    let idx: Int

    let mapping: PresentationMappingStorage

    /// The alert or confirmation dialog on screen at this level
    @Binding
    var presentedDialog: PresentationPathDestination?

    @Environment(\.dialogDidDismiss)
    private var dialogDidDismiss

    @Environment(\.canPresentDialog)
    private var canPresentDialog

    /// The anchor of the last dialog, so the dialog keeps pointing at it while it is dismissed
    @State
    private var lastAnchor: AnyHashable?

    /// Anchor IDs of the `ConfirmationDialogLink`s on screen at this level, see `ConfirmationDialogLinkContext`
    @State
    private var linkAnchors = Set<AnyHashable>()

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
        // Inside a sheet the rendered path can still be the one from before a dismissal, see `canPresentDialog`
        let resolved = resolve(renderedPath).flatMap { canPresentDialog($0.item) ? $0 : nil }
        let dialog = presentedDialog.blocks(resolved?.item) ? nil : resolved

        let isPresented = Binding {
            dialog != nil
        } set: { presented in
            guard !presented else { return }
            // The dialog on screen, even if the path holds a different item by now
            guard let item = presentedDialog?.type == .confirmationDialog ? presentedDialog : dialog?.item else { return }
            if presentedDialog?.presentationID == item.presentationID {
                presentedDialog = nil
            }
            dialogDidDismiss(item, idx, renderedPath)
        }

        // Without a dialog to present, the one on screen (if any) is being dismissed and keeps its position
        let anchor = dialog.map { $0.item.anchor } ?? lastAnchor

        // A dialog presented by a link that is on screen is attached to the link's button, see `ConfirmationDialogLink`
        let hostedByLink = anchor.map { linkAnchors.contains($0) } ?? false
        let levelIsPresented = Binding {
            dialog != nil && !hostedByLink
        } set: { presented in
            isPresented.wrappedValue = presented
        }

        let linkContext = ConfirmationDialogLinkContext(
            setLinkOnScreen: { [$linkAnchors] anchor, onScreen in
                if onScreen {
                    $linkAnchors.wrappedValue.insert(anchor)
                } else {
                    $linkAnchors.wrappedValue.remove(anchor)
                }
            },
            dialog: dialog.map { LinkedConfirmationDialog(anchor: $0.item.anchor, content: $0.content, isPresented: isPresented) }
        )

        content
            .environment(\.confirmationDialogLinkContext, linkContext)
            .overlayPreferenceValue(ConfirmationDialogAnchorKey.self) { anchors in
                GeometryReader { proxy in
                    // Bounds of the dialog's anchor, or of this whole level if it has none (or it isn't on screen)
                    let bounds = anchor.flatMap { anchors[$0] }.map { proxy[$0] } ?? CGRect(origin: .zero, size: proxy.size)
                    Color.clear
                        .frame(width: bounds.width, height: bounds.height)
                        .confirmationDialog(
                            dialog?.content.title ?? Text(verbatim: ""),
                            isPresented: levelIsPresented,
                            titleVisibility: dialog?.content.titleVisibility ?? .automatic
                        ) {
                            dialog?.content.actions
                        } message: {
                            dialog?.content.message
                        }
                        .position(x: bounds.midX, y: bounds.midY)
                }
                .allowsHitTesting(false)
            }
            .task(id: dialog?.item.presentationID) {
                if let item = dialog?.item {
                    presentedDialog = item
                    lastAnchor = item.anchor
                }
            }
    }
}
