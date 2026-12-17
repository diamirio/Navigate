//
//  PresentationDestination.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

private struct PresentationDestinationModifier<D: NavigationDestination, V: View>: ViewModifier {
    let destination: D.Type
    let mapping: @MainActor (D) -> V

    func body(content: Content) -> some View {
        let closure = { @MainActor (anyDestination: PresentationPathDestination) -> any View in
            mapping(anyDestination.unwrap())
        }
        content.transformPreference(PresentationMappingPreferenceKey.self) { mapping in
            mapping.viewMapping[ObjectIdentifier(destination)] = closure
        }
    }
}

private struct AlertDestinationModifier<D: NavigationDestination>: ViewModifier {
    let destination: D.Type
    let mapping: @MainActor (D) -> AlertContent

    func body(content: Content) -> some View {
        let closure = { @MainActor (anyDestination: PresentationPathDestination) -> AlertContent in
            mapping(anyDestination.unwrap())
        }
        content.transformPreference(PresentationMappingPreferenceKey.self) { mapping in
            mapping.alertMapping[ObjectIdentifier(destination)] = closure
        }
    }
}

private struct ConfirmationDialogDestinationModifier<D: NavigationDestination>: ViewModifier {
    let destination: D.Type
    let mapping: @MainActor (D) -> ConfirmationDialogContent

    func body(content: Content) -> some View {
        let closure = { @MainActor (anyDestination: PresentationPathDestination) -> ConfirmationDialogContent in
            mapping(anyDestination.unwrap())
        }
        content.transformPreference(PresentationMappingPreferenceKey.self) { mapping in
            mapping.confirmationDialogMapping[ObjectIdentifier(destination)] = closure
        }
    }
}

extension View {
    /// Registers the view to present as sheet or full screen cover for a `NavigationDestination` type in a `PresentationStack`
    public func presentationDestination<D: NavigationDestination, V: View>(
        for data: D.Type,
        @ViewBuilder destination: @MainActor @escaping (D) -> V
    ) -> some View {
        modifier(PresentationDestinationModifier(destination: data, mapping: destination))
    }

    /// Registers the alert to present for a `NavigationDestination` type in a `PresentationStack`
    public func alertDestination<D: NavigationDestination>(
        for data: D.Type,
        content: @MainActor @escaping (D) -> AlertContent
    ) -> some View {
        modifier(AlertDestinationModifier(destination: data, mapping: content))
    }

    /// Registers the confirmation dialog to present for a `NavigationDestination` type in a `PresentationStack`
    public func confirmationDialogDestination<D: NavigationDestination>(
        for data: D.Type,
        content: @MainActor @escaping (D) -> ConfirmationDialogContent
    ) -> some View {
        modifier(ConfirmationDialogDestinationModifier(destination: data, mapping: content))
    }
}
