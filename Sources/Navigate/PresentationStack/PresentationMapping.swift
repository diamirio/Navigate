//
//  PresentationMapping.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

struct PresentationMappingPreferenceKey: PreferenceKey {
    static let defaultValue = PresentationMappingStorage()

    static func reduce(value: inout PresentationMappingStorage, nextValue: () -> PresentationMappingStorage) {
        let next = nextValue()
        value.viewMapping.merge(next.viewMapping, uniquingKeysWith: { _, new in new })
        value.alertMapping.merge(next.alertMapping, uniquingKeysWith: { _, new in new })
        value.confirmationDialogMapping.merge(next.confirmationDialogMapping, uniquingKeysWith: { _, new in new })
    }
}

/// Mappings from `NavigationDestination` types to their presented content
struct PresentationMappingStorage: Equatable {
    /// Sheets and full screen covers
    var viewMapping: [ObjectIdentifier: @MainActor (PresentationPathDestination) -> any View] = [:]
    var alertMapping: [ObjectIdentifier: @MainActor (PresentationPathDestination) -> AlertContent] = [:]
    var confirmationDialogMapping: [ObjectIdentifier: @MainActor (PresentationPathDestination) -> ConfirmationDialogContent] = [:]

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.viewMapping.keys == rhs.viewMapping.keys
            && lhs.alertMapping.keys == rhs.alertMapping.keys
            && lhs.confirmationDialogMapping.keys == rhs.confirmationDialogMapping.keys
    }
}
