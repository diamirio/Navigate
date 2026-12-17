//
//  ModalMapping.swift
//  Navigate
//
//  Created by Dominik Arnhof on 12.06.25.
//

import SwiftUI

struct ModalMappingPreferenceKey: PreferenceKey {
	static let defaultValue = ModalMappingStorage()
	
	static func reduce(value: inout ModalMappingStorage, nextValue: () -> ModalMappingStorage) {
        let next = nextValue()
        value.viewMapping.merge(next.viewMapping, uniquingKeysWith: { _, new in new })
        value.alertMapping.merge(next.alertMapping, uniquingKeysWith: { _, new in new })
	}
}

/// Mappings from `NavigationDestination` types to their presented content
struct ModalMappingStorage: Equatable {
    /// Sheets and full screen covers
    var viewMapping: [ObjectIdentifier: @MainActor (ModalPathDestination) -> any View] = [:]
    var alertMapping: [ObjectIdentifier: @MainActor (ModalPathDestination) -> any AlertContent] = [:]

	static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.viewMapping.keys == rhs.viewMapping.keys
            && lhs.alertMapping.keys == rhs.alertMapping.keys
	}
}
