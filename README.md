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

Define them as `NavigationDestination`s and describe them with a type conforming to `AlertContent`. Like `View.body`, `actions` and `message` are view builders, so you can `switch` over the destination in them. `message` is optional:

```swift
enum MyAlert: NavigationDestination {
    case deleteItem(name: String)
    case logout

    var id: Self { self }
}

struct MyAlertContent: AlertContent {
    let alert: MyAlert
    let dismissAll: () -> Void

    var title: Text {
        switch alert {
        case .deleteItem(let name): Text("Delete \(name)?")
        case .logout: Text("Log out?")
        }
    }

    var actions: some View {
        switch alert {
        case .deleteItem:
            Button("Delete", role: .destructive) { /* delete */ }
            Button("Cancel", role: .cancel) {}
        case .logout:
            Button("Log out", role: .destructive) { dismissAll() }
            Button("Cancel", role: .cancel) {}
        }
    }

    var message: some View {
        if case .deleteItem = alert {
            Text("This cannot be undone.")
        }
    }
}
```

If the alert needs nothing from outside, the destination can conform itself (`extension MyAlert: AlertContent`).

Register them next to your other modal destinations. Use a `ViewModifier` if the actions need values from the environment:

```swift
struct MyAlertDestinations: ViewModifier {
    @Environment(\.dismissAllModals)
    private var dismissAllModals

    func body(content: Content) -> some View {
        content
            .alertDestination(for: MyAlert.self) { alert in
                MyAlertContent(alert: alert, dismissAll: dismissAllModals)
            }
    }
}
```

Present them with `AlertLink` (convenience initializers work like the ones for `SheetLink`) or programmatically:

```swift
AlertLink(destination: .deleteItem(name: "Feature B"), role: .destructive) {
    Text("Delete feature B")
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

    AlertLink(destination: .deleteItem(name: "Feature B")) {
        Text("Alert")
    }
}
```
