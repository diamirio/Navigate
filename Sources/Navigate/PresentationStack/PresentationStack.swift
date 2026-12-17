//
//  PresentationStack.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

/// A view that presents sheets, full screen covers, alerts and confirmation dialogs stacked on top of each other,
/// driven by a path of `PresentationPathDestination`s.
public struct PresentationStack<Root: View>: View {
    private let root: Root

    private var path: Binding<[PresentationPathDestination]> {
        externalPath ?? $internalPath
    }

    private let externalPath: Binding<[PresentationPathDestination]>?

    @State
    private var internalPath = [PresentationPathDestination]()

    @State
    private var mapping = PresentationMappingStorage()

    /// The path kept on screen while an alert / confirmation dialog performs its dismiss transition.
    /// UIKit ignores dismissing or presenting sheets during that transition, so changes of the path made
    /// in an alert action (e.g. `dismissAllPresentations`) are only rendered once the transition is finished.
    @State
    private var heldPath: [PresentationPathDestination]?

    @State
    private var coordinator = DismissCoordinator()

    /// Duration of the system alert dismiss transition
    private static var alertDismissDuration: UInt64 { 450_000_000 }

    /// Duration of the system confirmation dialog dismiss transition. Since iOS 26 the dialog is a popover, and when
    /// it gets dismissed by a path change, SwiftUI reports the dismissal again at the end of its ~0.56 s transition.
    /// That report must not reach the next dialog, so the path is held until then.
    private static var confirmationDialogDismissDuration: UInt64 { 700_000_000 }

    public init(path: Binding<[PresentationPathDestination]>, @ViewBuilder _ root: () -> Root) {
        self.externalPath = path
        self.root = root()
    }

    public init(@ViewBuilder _ root: () -> Root) {
        self.externalPath = nil
        self.root = root()
    }

    private func present(_ destination: any NavigationDestination, type: PresentationType, onDismiss: (() -> Void)?, anchor: AnyHashable?) {
        path.wrappedValue.append(PresentationPathDestination(destination, type: type, anchor: anchor, onDismiss: onDismiss))
    }

    private func dismissAll() {
        path.wrappedValue.removeAll()
    }

    /// Removes `item` from the path, but only if it is still at `idx`.
    private func remove(_ item: PresentationPathDestination, at idx: Int) {
        let current = path.wrappedValue
        guard current.count > idx && current[idx].presentationID == item.presentationID else { return }
        path.wrappedValue.remove(at: idx)
    }

    /// Sheet / full screen cover got dismissed by the user (swipe down, `dismiss()`)
    private func presentationDidDismiss(_ item: PresentationPathDestination, at idx: Int) {
        // SwiftUI can report a dismissal multiple times, partly with outdated state. Handle it once.
        guard coordinator.markDismissed(item) else { return }
        remove(item, at: idx)
    }

    /// Alert / confirmation dialog got dismissed (by any of its actions, or because it left the path)
    private func dialogDidDismiss(_ item: PresentationPathDestination, at idx: Int, renderedPath: [PresentationPathDestination]) {
        // SwiftUI can report a dismissal multiple times, partly with outdated state. Handle it once.
        guard coordinator.markDismissed(item) else { return }

        // Keep everything beneath the dialog on screen until its dismiss transition finished
        heldPath = Array(renderedPath.prefix(idx))
        coordinator.isHolding = true
        coordinator.releaseTask?.cancel()
        let holdDuration = item.type == .confirmationDialog ? Self.confirmationDialogDismissDuration : Self.alertDismissDuration
        coordinator.releaseTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: holdDuration)
            guard !Task.isCancelled else { return }
            coordinator.isHolding = false
            heldPath = nil
        }

        // SwiftUI also reports the dismissal while it updates the views, e.g. when the dialog got replaced in the path.
        // The path binding can still return the previous path then, so remove the item once that update is finished.
        Task { @MainActor in
            remove(item, at: idx)
            item.onDismiss?()
        }
    }

    public var body: some View {
        root
            .onPreferenceChange(PresentationMappingPreferenceKey.self) { mapping in
                self.mapping = mapping
            }
            .modifier(PresentationLevelModifier(path: heldPath ?? path.wrappedValue, idx: 0, mapping: mapping))
            .environment(\.present, present)
            .environment(\.dismissAllPresentations, dismissAll)
            .environment(\.presentationDidDismiss, presentationDidDismiss)
            .environment(\.dialogDidDismiss, dialogDidDismiss)
            .environment(\.canPresentDialog, coordinator.canPresentDialog)
    }
}

/// Reference storage of the `PresentationStack`, so callbacks from outdated view values still see the current state
private final class DismissCoordinator {
    private var dismissedIDs = Set<UUID>()

    var releaseTask: Task<Void, Never>?

    /// Whether the stack holds the path beneath a dismissed dialog (`heldPath`)
    var isHolding = false

    /// Returns `false` if the dismissal of `item` was already handled
    func markDismissed(_ item: PresentationPathDestination) -> Bool {
        dismissedIDs.insert(item.presentationID).inserted
    }

    /// Unlike the rendered path, this is always current, also for presented sheets,
    /// which get the held path one update later than their own state changes.
    func canPresentDialog(_ item: PresentationPathDestination) -> Bool {
        !isHolding && !dismissedIDs.contains(item.presentationID)
    }
}
