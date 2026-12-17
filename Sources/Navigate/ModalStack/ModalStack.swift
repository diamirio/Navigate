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
        // It can be held beneath a dismissed alert, e.g. when `dismiss()` closed the sheet together with its alert.
        // Holding it any longer would present it again.
        if let held = heldPath, held.count > idx, held[idx].presentationID == item.presentationID {
            heldPath = Array(held.prefix(idx))
        }
        remove(item, at: idx)
    }

    /// Alert got dismissed (by any of its actions, or because it left the path)
    private func dialogDidDismiss(_ item: ModalPathDestination, at idx: Int, renderedPath: [ModalPathDestination]) {
        // SwiftUI can report a dismissal multiple times, partly with outdated state. Handle it once.
        guard coordinator.markDismissed(item) else { return }

        // Keep the levels beneath the alert on screen until its dismiss transition finished, but only those still on screen.
        // A sheet the path dropped while the alert was up (e.g. `dismissAllModals()` from code) got dismissed together
        // with the alert already, holding it would present it again.
        let onScreen = coordinator.renderedIDs
        heldPath = zip(renderedPath.prefix(idx), onScreen)
            .prefix(while: { $0.presentationID == $1 })
            .map(\.0)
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
        // Look it up by then: if the sheet beneath got removed from the path, the alert moved to a lower index.
        Task { @MainActor in
            if let current = path.wrappedValue.firstIndex(where: { $0.presentationID == item.presentationID }) {
                path.wrappedValue.remove(at: current)
            }
            item.onDismiss?()
        }
	}
	
	public var body: some View {
        let renderedPath = heldPath ?? path.wrappedValue
        let _ = coordinator.didRender(renderedPath)
		root
			.onPreferenceChange(ModalMappingPreferenceKey.self) { mapping in
				self.mapping = mapping
			}
            .modifier(ModalLevelModifier(path: renderedPath, idx: 0, mapping: mapping))
			.environment(\.presentSheet, presentSheet)
			.environment(\.dismissAllModals, dismissAll)
            .environment(\.modalDidDismiss, modalDidDismiss)
            .environment(\.dialogDidDismiss, dialogDidDismiss)
            .environment(\.canPresentDialog, coordinator.canPresentDialog)
            .onChange(of: path.wrappedValue.map(\.presentationID)) { _ in NSLog("DialogLab NAVDEBUG path -> \(path.wrappedValue.map(\.type))") } // NAVDEBUG
            .onChange(of: heldPath?.map(\.presentationID)) { _ in NSLog("DialogLab NAVDEBUG heldPath -> \(String(describing: heldPath?.map(\.type)))") } // NAVDEBUG
	}
}

/// Reference storage of the `ModalStack`, so callbacks from outdated view values still see the current state
private final class DismissCoordinator {
    private var dismissedIDs = Set<UUID>()

    var releaseTask: Task<Void, Never>?

    /// Whether the stack holds the path beneath a dismissed alert (`heldPath`)
    var isHolding = false

    /// `presentationID`s of the path the stack rendered last. An alert action that changes the path reports
    /// the alert's dismissal before the stack renders that change, so this is still what is on screen then.
    private(set) var renderedIDs = [UUID]()

    /// Index in the path each rendered alert was first rendered at
    private var alertIndices = [UUID: Int]()

    func didRender(_ path: [ModalPathDestination]) {
        renderedIDs = path.map(\.presentationID)
        var indices = [UUID: Int]()
        for (idx, item) in path.enumerated() where item.type == .alert {
            indices[item.presentationID] = alertIndices[item.presentationID] ?? idx
        }
        alertIndices = indices
    }

    /// Returns `false` if the dismissal of `item` was already handled
    func markDismissed(_ item: ModalPathDestination) -> Bool {
        dismissedIDs.insert(item.presentationID).inserted
    }

    /// Unlike the rendered path, this is always current, also for presented sheets,
    /// which get the held path one update later than their own state changes.
    /// An alert whose sheet beneath left the path moves to a lower index, but it is dismissed together with that
    /// sheet: presenting it at the lower index as well would show it again once the sheet is gone.
    func canPresentDialog(_ item: ModalPathDestination, at idx: Int) -> Bool {
        !isHolding
            && !dismissedIDs.contains(item.presentationID)
            && (alertIndices[item.presentationID] ?? idx) == idx
    }
}
