//
//  ModalDestination.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

private struct ModalDestinationModifier<D: NavigationDestination, V: View>: ViewModifier {
	let destination: D.Type
	let mapping: @MainActor (D) -> V
	
	func body(content: Content) -> some View {
		let closure = { @MainActor (anyDestination: ModalPathDestination) -> any View in
			mapping(anyDestination.unwrap())
		}
		content.transformPreference(ModalMappingPreferenceKey.self) { mapping in
            mapping.viewMapping[ObjectIdentifier(destination)] = closure
        }
    }
}

private struct AlertDestinationModifier<D: NavigationDestination>: ViewModifier {
    let destination: D.Type
    let mapping: @MainActor (D) -> any AlertContent

    func body(content: Content) -> some View {
        let closure = { @MainActor (anyDestination: ModalPathDestination) -> any AlertContent in
            mapping(anyDestination.unwrap())
        }
        content.transformPreference(ModalMappingPreferenceKey.self) { mapping in
            mapping.alertMapping[ObjectIdentifier(destination)] = closure
        }
    }
}

extension View {
    /// Registers the view to present as sheet or full screen cover for a `NavigationDestination` type in a `ModalStack`
    public func modalDestination<D: NavigationDestination, V: View>(
        for data: D.Type,
        @ViewBuilder destination: @MainActor @escaping (D) -> V
    ) -> some View {
		modifier(ModalDestinationModifier(destination: data, mapping: destination))
	}

    /// Registers the alert to present for a `NavigationDestination` type in a `ModalStack`
    public func alertDestination<D: NavigationDestination>(
        for data: D.Type,
        content: @MainActor @escaping (D) -> any AlertContent
    ) -> some View {
        modifier(AlertDestinationModifier(destination: data, mapping: content))
    }
}
