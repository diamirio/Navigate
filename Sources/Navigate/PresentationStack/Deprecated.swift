//
//  Deprecated.swift
//  Navigate
//
//  Source compatibility for the "Modal" API names, which were renamed to "Presentation"
//  when alerts and confirmation dialogs were added. Will be removed in the next major version.
//

import SwiftUI

@available(*, deprecated, renamed: "PresentationStack")
public typealias ModalStack<Root: View> = PresentationStack<Root>

@available(*, deprecated, renamed: "PresentationPathDestination")
public typealias ModalPathDestination = PresentationPathDestination

@available(*, deprecated, renamed: "PresentationType")
public typealias ModalType = PresentationType

extension View {
    @available(*, deprecated, renamed: "presentationDestination(for:destination:)")
    public func modalDestination<D: NavigationDestination, V: View>(
        for data: D.Type,
        @ViewBuilder destination: @MainActor @escaping (D) -> V
    ) -> some View {
        presentationDestination(for: data, destination: destination)
    }
}

extension EnvironmentValues {
    @available(*, deprecated, renamed: "dismissAllPresentations")
    public var dismissAllModals: () -> Void {
        get { dismissAllPresentations }
        set { dismissAllPresentations = newValue }
    }
}
