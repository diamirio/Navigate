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

// MARK: - Alerts & confirmation dialogs

enum TestAlert: NavigationDestination {
    case delete(name: String)
    case logout

    var id: Self { self }
}

@MainActor
@Test func alertAndConfirmationDialogLinksCanBeCreated() {
    _ = AlertLink(destination: TestAlert.logout, role: .destructive) {
        Text("Log out")
    } onDismiss: {}

    _ = ConfirmationDialogLink(destination: TestAlert.logout) {
        Text("Options")
    }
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

@MainActor
@Test func confirmationDialogContentKeepsTitleVisibility() {
    let dialog = ConfirmationDialogContent("Share", titleVisibility: .visible) {
        Button("Copy link") {}
    }

    #expect(dialog.titleVisibility == .visible)
    #expect(dialog.message == nil)
}

@Test func presentationPathDestinationStoresAlertType() {
    let alert = PresentationPathDestination(TestAlert.logout, type: .alert)
    let dialog = PresentationPathDestination(TestAlert.logout, type: .confirmationDialog)

    #expect(alert.type == .alert)
    #expect(dialog.type == .confirmationDialog)
    #expect(alert.unwrap(TestAlert.self) == .logout)
}

@Test func presentationIDIsUniqueButNotPartOfEquality() {
    let first = PresentationPathDestination(TestAlert.logout, type: .alert)
    let second = PresentationPathDestination(TestAlert.logout, type: .alert)
    let copy = first

    #expect(first == second)
    #expect(first.presentationID != second.presentationID)
    #expect(first.presentationID == copy.presentationID)
}

@MainActor
@Test func confirmationDialogAnchorIsStoredButNotPartOfEquality() {
    let anchored = PresentationPathDestination(TestAlert.logout, type: .confirmationDialog, anchor: "logout")
    let plain = PresentationPathDestination(TestAlert.logout, type: .confirmationDialog)

    #expect(anchored.anchor == AnyHashable("logout"))
    #expect(plain.anchor == nil)
    #expect(anchored == plain)

    _ = Button("Log out") {}.confirmationDialogAnchor("logout")
}

@MainActor
@Test func mappingStorageMergesAndComparesAlertMappings() {
    var value = PresentationMappingStorage()
    var next = PresentationMappingStorage()
    next.alertMapping[ObjectIdentifier(TestAlert.self)] = { _ in AlertContent("Title") { Button("OK") {} } }
    next.confirmationDialogMapping[ObjectIdentifier(TestAlert.self)] = { _ in ConfirmationDialogContent("Title") { Button("OK") {} } }

    #expect(value != next)

    PresentationMappingPreferenceKey.reduce(value: &value) { next }

    #expect(value == next)
    #expect(value.alertMapping[ObjectIdentifier(TestAlert.self)] != nil)
    #expect(value.confirmationDialogMapping[ObjectIdentifier(TestAlert.self)] != nil)
    #expect(value.viewMapping.isEmpty)
}

@Test func dialogOnScreenBlocksADifferentItemAtItsIndex() {
    let onScreen = PresentationPathDestination(TestAlert.logout, type: .alert)
    let replacement = PresentationPathDestination(TestAlert.delete(name: "A"), type: .alert)
    let sameDestinationNewPresentation = PresentationPathDestination(TestAlert.logout, type: .alert)
    let dialog = PresentationPathDestination(TestAlert.logout, type: .confirmationDialog)
    let nothingOnScreen: PresentationPathDestination? = nil

    // Nothing on screen: every item can be presented
    #expect(!nothingOnScreen.blocks(replacement))
    #expect(!nothingOnScreen.blocks(nil))

    // The item on screen is still in the path
    #expect(!Optional(onScreen).blocks(onScreen))

    // Replaced (also by an equal destination or another presentation type) or removed: dismiss the one on screen first
    #expect(Optional(onScreen).blocks(replacement))
    #expect(Optional(onScreen).blocks(sameDestinationNewPresentation))
    #expect(Optional(onScreen).blocks(dialog))
    #expect(Optional(onScreen).blocks(nil))
}
