<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://github.com/user-attachments/assets/c629b97b-ca4b-428f-8147-e6846a30bc40">
  <img alt="DIAMIR Logo" src="https://github.com/user-attachments/assets/d41a2076-fc04-4e1b-a260-9832025bf69d ">
</picture>

# Navigate

[![Swift Package Manager compatible](https://img.shields.io/badge/Swift%20Package%20Manager-compatible-brightgreen.svg)](https://github.com/apple/swift-package-manager)

Simple navigation for SwiftUI

## Overview
Navigate is a Swift navigation library that enables high-level modularization using `NavigationDestination` protocol. It introduces `PresentationStack`, which works exactly like SwiftUI `NavigationStack` and allows you to display multiple **Sheets** and **FullScreenCovers** on top of each other, as well as **Alerts** and **Confirmation Dialogs** on top of them.

![Dismiss all animation with path binding.](./Sources/Navigate/Documentation.docc/Ressources/dismiss-all.gif)

### Define your destinations
Define your possible destinations in a higher level package in one or more enums.

```swift
import Navigate

enum MyDestination: NavigationDestination {
    case featureA
    case featureB
    case featureC
    case featureD
    case settings
    case profile
    
    var id: Self { self }
}
```

#### Convenience
To be able to write shortenings for your custom destinations, convenience initializers are necessary. These code can be copied from below and adopted accordingly.

```swift
extension NavigationLink where Destination == Never {
    
    /// NavigationLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `NavigationDestination` to navigate to
    ///   - label: The label for the `NavigationLink`
    init(destination: MyDestination, @ViewBuilder label: @escaping () -> Label) {
        self.init(value: destination, label: label)
    }
}

extension SheetLink {
    /// NavigationLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `NavigationDestination` to navigate to
    ///   - label: The label for the `NavigationLink`
    init(destination: MyDestination, @ViewBuilder label: @escaping () -> Label) {
        self.init(destination: destination as any NavigationDestination, label: label)
    }
}

extension FullScreenCoverLink {
    /// NavigationLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `NavigationDestination` to navigate to
    ///   - label: The label for the `NavigationLink`
    init(destination: MyDestination, @ViewBuilder label: @escaping () -> Label) {
        self.init(destination: destination as any NavigationDestination, label: label)
    }
}
```

### PresentationStack
#### Definition
Those `MyDestination`s need to be applied to the first element within a `PresentationStack` similar to SwiftUI's `NavigationStack`.

```swift
@State var presentationPath: [PresentationPathDestination] = []

var body: some View {
    PresentationStack(path: $presentationPath) {
        List {
            SheetLink(destination: .featureB) {
                Text("Sheet to feature B")
            }
        }
        .myPresentationDestinations() // register all presentation destinations
    }
}
```

#### Register destinations

For better code organization and maintainability, use a dedicated view to handle destination resolution:

```swift
import Navigate
import SwiftUI

struct ResolvedDestinationView: View {
    let destination: MyDestination
    
    var body: some View {
        switch destination {
        case .featureA:
            FeatureAView()
        case .featureB:
            FeatureBView()
        case .featureC:
            FeatureCView()
        case .featureD:
            FeatureDView()
        case .settings:
            SettingsView()
        case .profile:
            ProfileView()
        }
    }
}

extension View {
    /// SwiftUI navigation destination convenience
    func myNavigtationDestinations() -> some View {
        self.navigationDestination(for: MyDestination.self) { destination in
            ResolvedDestinationView(destination: destination)
        }
    }
    
    /// All presentation destinations wrapped in NavigationStack to support SwiftUI navigation and toolbar
    func myPresentationDestinations() -> some View {
        self.presentationDestination(for: MyDestination.self) { destination in
            NavigationStack {
                ResolvedDestinationView(destination: destination)
                    .myNavigtationDestinations()
            }
        }
    }
}

```

## Alerts and confirmation dialogs
Alerts and confirmation dialogs are part of the `PresentationStack` path as well. They are always presented on top of the topmost sheet or full screen cover, and `dismissAllPresentations` / your path binding control them like any other presentation.

Define them as `NavigationDestination`s and describe each one completely (title, actions and message) in **one** `switch`:

```swift
enum MyAlert: NavigationDestination {
    case deleteItem(name: String)
    case logout

    var id: Self { self }
}

extension MyAlert {
    @MainActor
    func content(dismissAll: @escaping () -> Void) -> AlertContent {
        switch self {
        case .deleteItem(let name):
            AlertContent("Delete \(name)?") {
                Button("Delete", role: .destructive) { /* delete */ }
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
```

Register them next to your other presentation destinations. Use a `ViewModifier` if the actions need values from the environment:

```swift
struct MyAlertDestinations: ViewModifier {
    @Environment(\.dismissAllPresentations)
    private var dismissAllPresentations

    func body(content: Content) -> some View {
        content
            .alertDestination(for: MyAlert.self) { alert in
                alert.content(dismissAll: dismissAllPresentations)
            }
            .confirmationDialogDestination(for: MyDialog.self) { dialog in
                dialog.content() // returns a ConfirmationDialogContent
            }
    }
}
```

Present them with `AlertLink` / `ConfirmationDialogLink` (convenience initializers work like the ones for `SheetLink`) or programmatically:

```swift
AlertLink(destination: .deleteItem(name: "Feature B"), role: .destructive) {
    Text("Delete feature B")
}

path.append(PresentationPathDestination(MyAlert.logout, type: .alert))
```

A confirmation dialog shown as a popover (iPad, and iPhone since iOS 26) points at the `ConfirmationDialogLink` that presented it. A dialog you add to the path in code points at the whole screen or sheet, unless you give it an `anchor` and mark the view it belongs to with the same ID:

```swift
Button("Share") {
    path.append(PresentationPathDestination(MyDialog.share, type: .confirmationDialog, anchor: "share"))
}
.confirmationDialogAnchor("share")
```

Changes of the path made in an alert or dialog action (e.g. `dismissAllPresentations()` or presenting a sheet) are applied once the alert finished its dismiss animation.

## Migrating from ModalStack
The modal API was renamed to "Presentation" when alerts and confirmation dialogs were added. The old names are still available but deprecated:

| Before | Now |
|---|---|
| `ModalStack` | `PresentationStack` |
| `ModalPathDestination` | `PresentationPathDestination` |
| `ModalType` | `PresentationType` |
| `.modalDestination(for:)` | `.presentationDestination(for:)` |
| `\.dismissAllModals` | `\.dismissAllPresentations` |

## Available SwiftUI links
Use the `NavigationLink`, `SheetLink`, `FullScreenCoverLink`, `AlertLink` and `ConfirmationDialogLink`

```swift
List {
    NavigationLink(destination: .featureB) {
        Text("Go to feature B")
    }

    SheetLink(destination: .featureB) {
        Text("Sheet to feature B")
    }

    FullScreenCoverLink(destination: .featureB) {
        Text("FullScreenCover to feature B")
    }

    AlertLink(destination: .deleteItem(name: "Feature B")) {
        Text("Alert")
    }

    ConfirmationDialogLink(destination: .shareOptions) {
        Text("Confirmation dialog")
    }
}
```
