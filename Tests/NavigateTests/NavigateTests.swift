import Testing
import SwiftUI
@testable import Navigate

enum TestNavigationDestination: NavigationDestination {
    case home
    case detail(id: Int)

    var id: Self { self }
}

extension NavigationLink where Destination == Never {
    
    /// NavigationLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `NavigationDestination` to navigate to
    ///   - label: The label for the `NavigationLink`
    init(destination: TestNavigationDestination, @ViewBuilder label: @escaping () -> Label) {
        self.init(value: destination, label: label)
    }
}

extension SheetLink {
    /// NavigationLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `NavigationDestination` to navigate to
    ///   - label: The label for the `NavigationLink`
    init(destination: TestNavigationDestination, @ViewBuilder label: @escaping () -> Label) {
        self.init(destination: destination as any NavigationDestination, label: label)
    }
}

@MainActor
@Test func example() async throws {
    _ = SheetLink(destination: .detail(id: 1)) {
        Text("some detail")
    }
    
    _ = NavigationLink(destination: .detail(id: 1)) {
        Text("some detail")
    }
}

// MARK: - Alerts

enum TestAlert: NavigationDestination {
    case delete(name: String)
    case logout

    var id: Self { self }
}

@MainActor
@Test func alertLinkCanBeCreated() {
    _ = AlertLink(destination: TestAlert.logout, role: .destructive) {
        Text("Log out")
    } onDismiss: {}
}

@MainActor
@Test func alertContentKeepsTitleAndOptionalMessage() {
    let withMessage = AlertContent("Delete?") {
        Button("Delete", role: .destructive) {}
        Button("Cancel", role: .cancel) {}
    } message: {
        Text("This cannot be undone.")
    }
    let withoutMessage = AlertContent(Text("Log out?")) {
        Button("OK") {}
    }

    #expect(withMessage.message != nil)
    #expect(withoutMessage.message == nil)
}

@MainActor
@Test func alertContentCanBeReturnedFromOneSwitch() {
    func content(for alert: TestAlert) -> AlertContent {
        switch alert {
        case .delete(let name):
            AlertContent("Delete \(name)?") {
                Button("Delete", role: .destructive) {}
            } message: {
                Text("This cannot be undone.")
            }
        case .logout:
            AlertContent("Log out?") {
                Button("Log out") {}
            }
        }
    }

    #expect(content(for: .delete(name: "A")).message != nil)
    #expect(content(for: .logout).message == nil)
}

@Test func modalPathDestinationStoresAlertType() {
    let alert = ModalPathDestination(TestAlert.logout, type: .alert)

    #expect(alert.type == .alert)
    #expect(alert.unwrap(TestAlert.self) == .logout)
}

@Test func presentationIDIsUniqueButNotPartOfEquality() {
    let first = ModalPathDestination(TestAlert.logout, type: .alert)
    let second = ModalPathDestination(TestAlert.logout, type: .alert)
    let copy = first

    #expect(first == second)
    #expect(first.presentationID != second.presentationID)
    #expect(first.presentationID == copy.presentationID)
}

@MainActor
@Test func mappingStorageMergesAndComparesAlertMappings() {
    var value = ModalMappingStorage()
    var next = ModalMappingStorage()
    next.alertMapping[ObjectIdentifier(TestAlert.self)] = { _ in AlertContent("Title") { Button("OK") {} } }

    #expect(value != next)

    ModalMappingPreferenceKey.reduce(value: &value) { next }

    #expect(value == next)
    #expect(value.alertMapping[ObjectIdentifier(TestAlert.self)] != nil)
    #expect(value.viewMapping.isEmpty)
}

@Test func alertOnScreenBlocksADifferentItemAtItsIndex() {
    let onScreen = ModalPathDestination(TestAlert.logout, type: .alert)
    let replacement = ModalPathDestination(TestAlert.delete(name: "A"), type: .alert)
    let sameDestinationNewPresentation = ModalPathDestination(TestAlert.logout, type: .alert)
    let nothingOnScreen: ModalPathDestination? = nil

    // Nothing on screen: every item can be presented
    #expect(!nothingOnScreen.blocks(replacement))
    #expect(!nothingOnScreen.blocks(nil))

    // The item on screen is still in the path
    #expect(!Optional(onScreen).blocks(onScreen))

    // Replaced (also by an equal destination) or removed: dismiss the one on screen first
    #expect(Optional(onScreen).blocks(replacement))
    #expect(Optional(onScreen).blocks(sameDestinationNewPresentation))
    #expect(Optional(onScreen).blocks(nil))
}
