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

/// Conformer with a `switch` in every part, like a real destination
struct TestAlertContent: AlertContent {
    let alert: TestAlert
    let present: (TestAlert) -> Void

    var title: Text {
        switch alert {
        case .delete(let name): Text("Delete \(name)?")
        case .logout: Text("Log out?")
        }
    }

    var actions: some View {
        switch alert {
        case .delete(let name):
            if name.isEmpty {
                Button("Retry") { present(.delete(name: "A")) }
            }
            Button("Delete", role: .destructive) {}
            Button("Cancel", role: .cancel) {}
        case .logout:
            Button("Log out") {}
        }
    }

    var message: some View {
        if case .delete = alert {
            Text("This cannot be undone.")
        }
    }
}

/// Conformer without `message`
extension TestAlert: AlertContent {
    var title: Text { Text("Title") }

    var actions: some View {
        Button("OK") {}
    }
}

@MainActor
@Test func alertContentSwitchesPerDestination() {
    #expect(TestAlertContent(alert: .logout, present: { _ in }).title == Text("Log out?"))
    #expect(TestAlertContent(alert: .delete(name: "A"), present: { _ in }).title != Text("Log out?"))
}

@MainActor
@Test func alertContentWithoutMessageUsesEmptyView() {
    #expect(type(of: TestAlert.logout.message) == EmptyView.self)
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
    next.alertMapping[ObjectIdentifier(TestAlert.self)] = { _ in TestAlert.logout }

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
