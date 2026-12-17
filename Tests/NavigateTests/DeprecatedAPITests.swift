import Testing
import SwiftUI
@testable import Navigate

/// Ensures the deprecated `Modal*` names keep compiling (deprecation warnings in this file are expected)
@MainActor
@Test func deprecatedModalAPIStillCompiles() {
    let path: [ModalPathDestination] = [ModalPathDestination(TestNavigationDestination.home, type: ModalType.sheet)]

    _ = ModalStack(path: .constant(path)) {
        Text("Root")
            .modalDestination(for: TestNavigationDestination.self) { _ in
                Text("Destination")
            }
    }

    let dismissAll = EnvironmentValues().dismissAllModals
    dismissAll()

    #expect(path.first?.type == .sheet)
}
