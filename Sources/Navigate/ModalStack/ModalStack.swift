//
//  ModalStack.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

/// A view that presents sheets, full screen covers and alerts stacked on top of each other,
/// driven by a path of `ModalPathDestination`s.
public struct ModalStack<Root: View>: View {
	private let root: Root
    
    private var path: Binding<[ModalPathDestination]> {
        externalPath ?? $internalPath
    }
    
    private let externalPath: Binding<[ModalPathDestination]>?
    
	@State
    private var internalPath = [ModalPathDestination]()
    
	@State
    private var mapping = ModalMappingStorage()

    /// The path kept on screen while an alert performs its dismiss transition.
    /// UIKit ignores dismissing or presenting sheets during that transition, so changes of the path made
    /// in an alert action (e.g. `dismissAllModals`) are only rendered once the transition is finished.
    @State
    private var heldPath: [ModalPathDestination]?

    @State
    private var coordinator = DismissCoordinator()

    /// Duration of the system alert dismiss transition
    private static var alertDismissDuration: UInt64 { 450_000_000 }

	public init(path: Binding<[ModalPathDestination]>, @ViewBuilder _ root: () -> Root) {
		self.externalPath = path
		self.root = root()
	}

	public init(@ViewBuilder _ root: () -> Root) {
        self.externalPath = nil
		self.root = root()
	}
	
    private func presentSheet(_ destination: any NavigationDestination, type: ModalType, onDismiss: (() -> Void)?) {
        path.wrappedValue.append(ModalPathDestination(destination, type: type, onDismiss: onDismiss))
    }
	
	private func dismissAll() {
		path.wrappedValue.removeAll()
    }

    /// Removes `item` from the path, but only if it is still at `idx`.
    private func remove(_ item: ModalPathDestination, at idx: Int) {
        let current = path.wrappedValue
        guard current.count > idx && current[idx].presentationID == item.presentationID else { return }
        path.wrappedValue.remove(at: idx)
    }

    /// Sheet / full screen cover got dismissed by the user (swipe down, `dismiss()`)
    private func modalDidDismiss(_ item: ModalPathDestination, at idx: Int) {
        // SwiftUI can report a dismissal multiple times, partly with outdated state. Handle it once.
        guard coordinator.markDismissed(item) else { return }
        remove(item, at: idx)
    }

    /// Alert got dismissed (by any of its actions, or because it left the path)
    private func dialogDidDismiss(_ item: ModalPathDestination, at idx: Int, renderedPath: [ModalPathDestination]) {
        // SwiftUI can report a dismissal multiple times, partly with outdated state. Handle it once.
        guard coordinator.markDismissed(item) else { return }

        // Keep everything beneath the alert on screen until its dismiss transition finished
        heldPath = Array(renderedPath.prefix(idx))
        coordinator.isHolding = true
        coordinator.releaseTask?.cancel()
        coordinator.releaseTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: Self.alertDismissDuration)
            guard !Task.isCancelled else { return }
            coordinator.isHolding = false
            heldPath = nil
        }

        // SwiftUI also reports the dismissal while it updates the views, e.g. when the alert got replaced in the path.
        // The path binding can still return the previous path then, so remove the item once that update is finished.
        Task { @MainActor in
            remove(item, at: idx)
            item.onDismiss?()
        }
	}
	
	public var body: some View {
		root
			.onPreferenceChange(ModalMappingPreferenceKey.self) { mapping in
				self.mapping = mapping
			}
            .modifier(ModalLevelModifier(path: heldPath ?? path.wrappedValue, idx: 0, mapping: mapping))
			.environment(\.presentSheet, presentSheet)
			.environment(\.dismissAllModals, dismissAll)
            .environment(\.modalDidDismiss, modalDidDismiss)
            .environment(\.dialogDidDismiss, dialogDidDismiss)
            .environment(\.canPresentDialog, coordinator.canPresentDialog)
	}
}

/// Reference storage of the `ModalStack`, so callbacks from outdated view values still see the current state
private final class DismissCoordinator {
    private var dismissedIDs = Set<UUID>()

    var releaseTask: Task<Void, Never>?

    /// Whether the stack holds the path beneath a dismissed alert (`heldPath`)
    var isHolding = false

    /// Returns `false` if the dismissal of `item` was already handled
    func markDismissed(_ item: ModalPathDestination) -> Bool {
        dismissedIDs.insert(item.presentationID).inserted
    }

    /// Unlike the rendered path, this is always current, also for presented sheets,
    /// which get the held path one update later than their own state changes.
    func canPresentDialog(_ item: ModalPathDestination) -> Bool {
        !isHolding && !dismissedIDs.contains(item.presentationID)
    }
}
