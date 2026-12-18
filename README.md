<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://github.com/user-attachments/assets/c629b97b-ca4b-428f-8147-e6846a30bc40">
  <img alt="DIAMIR Logo" src="https://github.com/user-attachments/assets/d41a2076-fc04-4e1b-a260-9832025bf69d ">
</picture>

# Navigate

[![Swift Package Manager compatible](https://img.shields.io/badge/Swift%20Package%20Manager-compatible-brightgreen.svg)](https://github.com/apple/swift-package-manager)

Simple navigation for SwiftUI

## Overview
Navigate is a Swift navigation library that enables high-level modularization using `NavigationDestination` protocol. It introduces `ModalStack`, which works exactly like SwiftUI `NavigationStack` and allows you to display multiple **Sheets** and **FullScreenCovers** on top of each other, as well as **Alerts** on top of them.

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
    ///   - onDismiss: Called after the sheet is dismissed
    init(destination: MyDestination, @ViewBuilder label: @escaping () -> Label, onDismiss: (() -> Void)? = nil) {
        self.init(destination: destination as any NavigationDestination, label: label, onDismiss: onDismiss)
    }
}

#if !os(macOS)
extension FullScreenCoverLink {
    /// NavigationLink init for `Navigate` framework
    /// - Parameters:
    ///   - destination: The `NavigationDestination` to navigate to
    ///   - label: The label for the `NavigationLink`
    ///   - onDismiss: Called after the full screen cover is dismissed
    init(destination: MyDestination, @ViewBuilder label: @escaping () -> Label, onDismiss: (() -> Void)? = nil) {
        self.init(destination: destination as any NavigationDestination, label: label, onDismiss: onDismiss)
    }
}
#endif
```

### ModalStack
#### Definition
Those `MyDestination`s need to be applied to the first element within a `ModalStack` similar to SwiftUI's `NavigationStack`.

```swift
@State var modalPath: [ModalPathDestination] = []

var body: some View {
    ModalStack(path: $modalPath) {
        List {
            SheetLink(destination: .featureB) {
                Text("Sheet to feature B")
            }
        }
        .myModalDestinations() // register all modal destinations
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
    
    /// All ModalDestinations wrapped in NavigationStack to support SwiftUI navigation and toolbar
    func myModalDestinations() -> some View {
        self.modalDestination(for: MyDestination.self) { destination in
            NavigationStack {
                ResolvedDestinationView(destination: destination)
                    .myNavigtationDestinations()
            }
        }
    }
}

```

## Alerts
Alerts are part of the `ModalStack` path as well. They are always presented on top of the topmost sheet or full screen cover, and `dismissAllModals` / your path binding control them like any other presentation.

Define them as `NavigationDestination`s. Conform one type per case to `AlertContent` — like `View.body`, `actions` and `message` are view builders. `message` is optional:

```swift
enum MyAlert: NavigationDestination {
    case deleteItem(name: String, confirm: Action)
    case logout

    var id: Self { self }
}

struct DeleteItemAlert: AlertContent {
    let name: String
    let confirm: Action

    var title: Text { Text("Delete \(name)?") }

    @ViewBuilder
    var actions: some View {
        Button("Delete", role: .destructive) { confirm.run() }
        Button("Cancel", role: .cancel) {}
    }

    @ViewBuilder
    var message: some View {
        Text("This cannot be undone.")
    }
}

struct LogoutAlert: AlertContent {
    var title: Text { Text("Log out?") }

    @ViewBuilder
    var actions: some View { LogoutActions() }
}

private struct LogoutActions: View {
    @Environment(\.dismissAllModals)
    private var dismissAllModals

    var body: some View {
        Button("Log out", role: .destructive) { dismissAllModals() }
        Button("Cancel", role: .cancel) {}
    }
}
```

`AlertContent` itself isn't a `View`, so it can't read `@Environment` directly. Values already in Navigate's environment (like `dismissAllModals`, or your own path binding) don't need to be threaded through the registration closure — a small `View` embedded in `actions`, like `LogoutActions` above, just reads them where it's used.

### Passing an action from the call site
Some alerts need something only the presenting view knows how to do — e.g. which item to delete. Since `NavigationDestination` requires `Hashable`, a plain closure can't be an associated value directly. `Action` wraps one so it can be:

```swift
public struct Action: Identifiable, Hashable {
    public let id: UUID
    public func run()
}
```

Two `Action`s are only equal if they're the exact same instance (identity-based), so embedding one doesn't break the destination's `Hashable` conformance. Attach it wherever you construct the destination:

```swift
AlertLink(destination: .deleteItem(name: item.name, confirm: Action { viewModel.delete(item) }), role: .destructive) {
    Text("Delete \(item.name)")
}
```

Register alerts next to your other modal destinations. Since callbacks either come from the environment (inside each `AlertContent`) or travel with the destination (`Action`), no `ViewModifier` is needed just to supply them — a plain function is enough:

```swift
extension View {
    func myAlertDestinations() -> some View {
        alertDestination(for: MyAlert.self) { alert in
            switch alert {
            case .deleteItem(let name, let confirm):
                DeleteItemAlert(name: name, confirm: confirm)
            case .logout:
                LogoutAlert()
            }
        }
    }
}
```

Present them with `AlertLink` (convenience initializers work like the ones for `SheetLink`) or programmatically:

```swift
AlertLink(destination: .logout, role: .destructive) {
    Text("Log out")
}

path.append(ModalPathDestination(MyAlert.logout, type: .alert))
```

Changes of the path made in an alert action (e.g. `dismissAllModals()` or presenting a sheet) are applied once the alert finished its dismiss animation.


## Available SwiftUI links
Use the `NavigationLink`, `SheetLink`, `FullScreenCoverLink` and `AlertLink`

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

    AlertLink(destination: .deleteItem(name: "Feature B", confirm: Action { }), role: .destructive) {
        Text("Alert")
    }
}
```
