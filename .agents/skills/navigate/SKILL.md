---
name: navigate
description: Integrate and use the Navigate SwiftUI navigation library (diamirio/Navigate) — NavigationDestination enums, PresentationStack (formerly ModalStack) for stacked sheets, full-screen covers, alerts and confirmation dialogs, SheetLink / FullScreenCoverLink / AlertLink / ConfirmationDialogLink, presentationDestination / alertDestination / confirmationDialogDestination registration, AlertContent / ConfirmationDialogContent, programmatic presentation paths, onDismiss and dismissAllPresentations. Use when adding Navigate to an app or package, defining destinations, presenting or dismissing sheets/covers/alerts/dialogs, wiring a router, testing navigation state, migrating from ModalStack, or debugging a presentation that shows nothing or won't stack. Triggers on "Navigate", "PresentationStack", "ModalStack", "SheetLink", "FullScreenCoverLink", "AlertLink", "ConfirmationDialogLink", "PresentationPathDestination", "ModalPathDestination", "presentationDestination", "alertDestination", "NavigationDestination".
---

# Navigate — integration & usage

Navigate is a small SwiftUI library that (1) lets you navigate by **values** from a shared
`NavigationDestination` enum, so feature modules never import each other, and (2) adds
`PresentationStack`, which works like `NavigationStack` but for **sheets, full-screen covers,
alerts and confirmation dialogs stacked on top of each other**, driven by a bindable path.
`PresentationStack` was called `ModalStack` before 2.1; the old `Modal*` names still compile but are deprecated (see "Deprecated API").

Source of truth: `Sources/Navigate/`. Working sample app: `NavigateTesting/` (see
`MainView.swift`, `Router.swift`, `Navigation/Destinations.swift`, `ResolvedDestinationView.swift`, `ResolvedAlert.swift`).

## 1. Add the dependency

Requirements: Swift tools 5.9+, Xcode 16+ (library uses `@Entry`), iOS 16 / macOS 13 / tvOS 16 /
watchOS 9 / visionOS 1.

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/diamirio/Navigate", from: "2.0.5"),
],
targets: [
    .target(name: "AppNavigation", dependencies: [
        .product(name: "Navigate", package: "Navigate"),
    ]),
]
```

In Xcode: File ▸ Add Package Dependencies… ▸ `https://github.com/diamirio/Navigate`.

Check the latest tag with `git ls-remote --tags https://github.com/diamirio/Navigate` before pinning.

## 2. Define destinations

Put the enum in a high-level module (e.g. `AppNavigation`) that every feature module can import.
Feature modules reference `.settings`, never `SettingsView` directly.

```swift
import Navigate

enum AppDestination: NavigationDestination {   // NavigationDestination = Hashable & Identifiable
    case home
    case settings
    case profile(userID: String)               // associated values are fine if Hashable

    var id: Self { self }
}
```

Rules:
- `id` must be `Hashable` (`Self` is the easy choice). Navigate force-casts `id` to `AnyHashable`.
- Presentation path equality is based on the destination's hash, so two identical values are "the same" presentation.
- You may have several destination enums (e.g. one per domain); each must be registered separately (step 4).

## 3. Add convenience initializers (copy per destination enum)

The library initializers take `any NavigationDestination`, which blocks dot-syntax (`.settings`).
Add these once per enum so call sites can write `SheetLink(destination: .settings)`:

```swift
import Navigate
import SwiftUI

extension NavigationLink where Destination == Never {
    init(destination: AppDestination, @ViewBuilder label: @escaping () -> Label) {
        self.init(value: destination, label: label)
    }
}

extension SheetLink {
    init(destination: AppDestination, @ViewBuilder label: @escaping () -> Label, onDismiss: (() -> Void)? = nil) {
        self.init(destination: destination as any NavigationDestination, label: label, onDismiss: onDismiss)
    }
}

#if !os(macOS)
extension FullScreenCoverLink {
    init(destination: AppDestination, @ViewBuilder label: @escaping () -> Label, onDismiss: (() -> Void)? = nil) {
        self.init(destination: destination as any NavigationDestination, label: label, onDismiss: onDismiss)
    }
}
#endif
```

`FullScreenCoverLink` and `PresentationType.fullScreen` do not exist on macOS — guard with `#if !os(macOS)`.

## 4. Resolve and register destinations

One view maps destination → screen; two `View` extensions register it for push and sheet/cover presentation.

```swift
import Navigate
import SwiftUI

struct ResolvedDestinationView: View {
    let destination: AppDestination

    var body: some View {
        switch destination {
        case .home: HomeView()
        case .settings: SettingsView()
        case .profile(let id): ProfileView(userID: id)
        }
    }
}

extension View {
    /// Push navigation inside a NavigationStack
    func appNavigationDestinations() -> some View {
        navigationDestination(for: AppDestination.self) { ResolvedDestinationView(destination: $0) }
    }

    /// Sheets / covers inside a PresentationStack. Wrap in NavigationStack so they get
    /// a toolbar and can push further. Also registers alerts / dialogs (step 7).
    func appPresentationDestinations() -> some View {
        presentationDestination(for: AppDestination.self) { destination in
            NavigationStack {
                ResolvedDestinationView(destination: destination)
                    .appNavigationDestinations()
            }
        }
        .modifier(AppAlertDestinations())
    }
}
```

## 5. Install the PresentationStack at the root

```swift
struct RootView: View {
    @State private var presentationPath: [PresentationPathDestination] = []

    var body: some View {
        PresentationStack(path: $presentationPath) {  // or PresentationStack { ... } for internal state
            TabView {
                NavigationStack {
                    HomeView().appNavigationDestinations()
                }
                .tabItem { Label("Home", systemImage: "house") }
            }
            .appPresentationDestinations()      // register ALL presentation destinations here
        }
    }
}
```

Critical rules:
- **Register `presentationDestination(for:)`, `alertDestination(for:)` and
  `confirmationDialogDestination(for:)` on the PresentationStack's root content**, not inside
  presented sheets. Registrations travel up via a preference key and are only read at the
  PresentationStack root; registrations inside a sheet are never seen.
- Use **one** `PresentationStack` near the app root. Every sheet/cover presented through it can
  present further sheets/covers/alerts/dialogs; nesting is handled internally.
- `.navigationDestination(for:)` still must be applied inside each `NavigationStack`
  (including the one wrapping each presented sheet, as shown in step 4).

## 6. Navigate

```swift
List {
    NavigationLink(destination: .settings) { Text("Push settings") }

    SheetLink(destination: .settings) {
        Text("Settings as sheet")
    } onDismiss: {
        print("settings sheet dismissed")
    }

    FullScreenCoverLink(destination: .profile(userID: "42")) {
        Text("Profile full screen")
    }
}
```

`SheetLink` / `FullScreenCoverLink` / `AlertLink` / `ConfirmationDialogLink` render as a `Button`;
style them like one. They only work inside a `PresentationStack` (otherwise the tap does nothing).

### Programmatic presentation & dismissal (bound path)

Keep the path in a router and mutate it:

```swift
@Observable final class Router {
    var presentationPath: [PresentationPathDestination] = []
    var homePath: [AppDestination] = []
}

router.presentationPath.append(PresentationPathDestination(AppDestination.settings, type: .sheet))
router.presentationPath.append(PresentationPathDestination(AppDestination.home, type: .fullScreen, onDismiss: { … }))
router.presentationPath.append(PresentationPathDestination(AppAlert.logout, type: .alert))
router.presentationPath.removeLast()   // dismiss topmost presentation
router.presentationPath = []           // dismiss everything (animated cascade)
```

Read what is on the stack: `router.presentationPath.last?.unwrap(AppDestination.self)`, `.type`.

### Dismissal from inside a presentation
- Top sheet/cover only: `@Environment(\.dismiss) private var dismiss` → `dismiss()`.
- Everything: `@Environment(\.dismissAllPresentations) private var dismissAllPresentations` → `dismissAllPresentations()`.
- `onDismiss` passed to a link / `PresentationPathDestination` runs after that presentation is dismissed
  (swipe, `dismiss()`, alert/dialog action, or path change).

## 7. Alerts and confirmation dialogs

Alerts and dialogs are entries of the same path (`.alert`, `.confirmationDialog`), so they always
appear on top of the topmost sheet/cover and `dismissAllPresentations` / the router path control them.
They are always the last path entry (nothing can be presented on top of them).

Use separate enums and describe each alert completely in **one** `switch`, returning
`AlertContent` / `ConfirmationDialogContent` (title + `@ViewBuilder` actions + optional message):

```swift
enum AppAlert: NavigationDestination {
    case deleteItem(name: String)
    case logout
    var id: Self { self }
}

extension AppAlert {
    @MainActor
    func content(dismissAll: @escaping () -> Void) -> AlertContent {
        switch self {
        case .deleteItem(let name):
            AlertContent("Delete \(name)?") {
                Button("Delete", role: .destructive) { … }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This cannot be undone.")
            }
        case .logout:
            AlertContent("Log out?") {
                Button("Log out", role: .destructive) { dismissAll() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}

/// ViewModifier so actions can use the environment (router, dismissAllPresentations, …)
struct AppAlertDestinations: ViewModifier {
    @Environment(\.dismissAllPresentations) private var dismissAllPresentations

    func body(content: Content) -> some View {
        content
            .alertDestination(for: AppAlert.self) { $0.content(dismissAll: dismissAllPresentations) }
            .confirmationDialogDestination(for: AppDialog.self) { $0.content() }
    }
}

extension AlertLink {
    init(destination: AppAlert, role: ButtonRole? = nil, @ViewBuilder label: @escaping () -> Label, onDismiss: (() -> Void)? = nil) {
        self.init(destination: destination as any NavigationDestination, role: role, label: label, onDismiss: onDismiss)
    }
}
// same for ConfirmationDialogLink with AppDialog

AlertLink(destination: .deleteItem(name: "Draft"), role: .destructive) { Text("Delete") }
```

- `ConfirmationDialogContent("Share", titleVisibility: .visible) { … } message: { … }`.
- Path changes made inside an alert/dialog action (e.g. `dismissAllPresentations()` or appending a
  sheet) are applied automatically after the alert's dismiss animation (~0.45 s); no manual delay needed.
- On regular width (iPad, unfolded devices) and on iPhone since iOS 26, confirmation dialogs render as
  popovers; the system omits the cancel button there. The popover points at its `ConfirmationDialogLink`.
  A dialog appended in code points at the whole screen/sheet unless it gets an anchor:
  `PresentationPathDestination(AppDialog.share, type: .confirmationDialog, anchor: "share")` plus
  `.confirmationDialogAnchor("share")` on the view it belongs to (same ID, on the same screen/sheet).

## Testing

Navigation is state: test the router (or the reactor / view model) that changes `presentationPath` and the navigation paths, with Swift Testing. Do not unit-test the SwiftUI presentation itself; cover that with UI tests if the flow is business-critical.

**Pitfall: `PresentationPathDestination ==` ignores `type` and `onDismiss`.** Two entries with the same destination are equal whether one is a sheet and the other a full-screen cover. Never assert `presentationPath == [PresentationPathDestination(...)]`; unwrap the destination and check `type` separately:

```swift
import Navigate
import Testing
@testable import MyApp

@MainActor
struct RouterTests {
    @Test("Showing the profile presents it full screen")
    func showProfile() {
        // Given
        let sut = Router()

        // When
        sut.showProfile(userID: "42")

        // Then
        #expect(sut.presentationPath.count == 1)
        #expect(sut.presentationPath.last?.unwrap(AppDestination.self) == .profile(userID: "42"))
        #expect(sut.presentationPath.last?.type == .fullScreen)
    }

    @Test("Logout dismisses all presentations")
    func logoutDismissesAll() {
        // Given
        let sut = Router()
        sut.presentationPath = [PresentationPathDestination(AppDestination.settings, type: .sheet)]

        // When
        sut.logout()

        // Then
        #expect(sut.presentationPath.isEmpty)
    }
}
```

- `onDismiss` runs only when SwiftUI dismisses the presentation; removing an entry from the path in a unit test does not call it. Test the closure's effect by calling the handler the router passes in directly.
- `PresentationType.fullScreen` is unavailable on macOS; guard full-screen tests with `#if !os(macOS)` in multi-platform packages.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| Empty sheet, console prints `missing sheet destination modifier` | No `presentationDestination(for: ThatEnum.self)` on the PresentationStack root content. Register every destination enum there. |
| Alert/dialog doesn't show, console prints `missing alert destination modifier` / `missing confirmation dialog destination modifier` | No `alertDestination(for:)` / `confirmationDialogDestination(for:)` for that enum on the PresentationStack root content. |
| Tapping `SheetLink` / `AlertLink` does nothing | View isn't inside a `PresentationStack`. |
| `SheetLink(destination: .foo)` doesn't compile ("cannot infer contextual base") | Missing convenience initializer for that enum (step 3). |
| `NavigationLink` inside a sheet doesn't push | Sheet content isn't wrapped in `NavigationStack` with `.navigationDestination` applied (step 4). |
| `FullScreenCoverLink` unavailable | Building for macOS — use `SheetLink` or `#if !os(macOS)`. |
| Second identical sheet not shown / odd identity | Path entries with equal destination values are equal; use associated values to distinguish. |

## Deprecated API

`topSheet(isPresented:presentOn:content:)` and `topFullScreenCover(...)` are deprecated UIKit-based
helpers. Migrate them to `PresentationStack` + `SheetLink` / `FullScreenCoverLink` (or a path append).

The `Modal*` API is deprecated (renamed when alerts/dialogs were added); Xcode offers fix-its:

| Deprecated | Replacement |
|---|---|
| `ModalStack` | `PresentationStack` |
| `ModalPathDestination` | `PresentationPathDestination` |
| `ModalType` | `PresentationType` |
| `.modalDestination(for:)` | `.presentationDestination(for:)` |
| `\.dismissAllModals` | `\.dismissAllPresentations` |
