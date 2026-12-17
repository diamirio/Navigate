//
//  DialogLabView.swift
//  NavigateTesting
//
//  Test bench for alerts and confirmation dialogs in a `PresentationStack`:
//  single dialogs, several dialogs in the path at once and dialogs that overlap in time.
//

import Navigate
import OSLog
import SwiftUI

// MARK: - Destinations

enum LabAlert: NavigationDestination {
    case numbered(Int)
    case chain(step: Int)
    case lateArrival
    case logout

    var id: Self { self }
}

enum LabDialog: NavigationDestination {
    case numbered(Int)
    case chain(step: Int)

    var id: Self { self }
}

// MARK: - Log

/// Event log shown at the bottom of the lab and written to the unified log (category "DialogLab")
@Observable
final class DialogLabLog {
    static let shared = DialogLabLog()

    private(set) var entries: [String] = []

    private let start = Date()
    private let logger = Logger(subsystem: "io.diamir.NavigateTesting", category: "DialogLab")

    func add(_ message: String) {
        let time = String(format: "%6.2f", Date().timeIntervalSince(start))
        entries.append("\(time)  \(message)")
        logger.notice("\(message, privacy: .public)")
    }

    func clear() {
        entries.removeAll()
        logger.notice("--- log cleared ---")
    }
}

// MARK: - Content

extension LabAlert {
    @MainActor
    func content(present: @escaping (LabAlert) -> Void, dismissAll: @escaping () -> Void) -> AlertContent {
        let log = DialogLabLog.shared
        switch self {
        case .numbered(let n):
            return AlertContent("Alert \(n)") {
                Button("OK") { log.add("Alert \(n): OK") }
                Button("Cancel", role: .cancel) { log.add("Alert \(n): Cancel") }
            } message: {
                Text("Numbered alert \(n).")
            }
        case .chain(let step):
            return AlertContent("Chained alert \(step) of 3") {
                if step < 3 {
                    Button("Next") {
                        log.add("Chain alert \(step): Next")
                        present(.chain(step: step + 1))
                    }
                }
                Button("Stop", role: .cancel) { log.add("Chain alert \(step): Stop") }
            } message: {
                Text("Next presents the next alert from inside this alert's action.")
            }
        case .lateArrival:
            return AlertContent("Late alert") {
                Button("OK") { log.add("Late alert: OK") }
            } message: {
                Text("Added to the path 2 s after the first one, while that one was still on screen.")
            }
        case .logout:
            return AlertContent("Log out?") {
                Button("Log out", role: .destructive) {
                    log.add("Log out: dismissAllPresentations()")
                    dismissAll()
                }
                Button("Cancel", role: .cancel) { log.add("Log out: Cancel") }
            } message: {
                Text("Log out calls dismissAllPresentations.")
            }
        }
    }
}

extension LabDialog {
    @MainActor
    func content(present: @escaping (LabDialog) -> Void) -> ConfirmationDialogContent {
        let log = DialogLabLog.shared
        switch self {
        case .numbered(let n):
            return ConfirmationDialogContent("Dialog \(n)", titleVisibility: .visible) {
                Button("Option A") { log.add("Dialog \(n): Option A") }
                Button("Option B") { log.add("Dialog \(n): Option B") }
                Button("Cancel", role: .cancel) { log.add("Dialog \(n): Cancel") }
            } message: {
                Text("Numbered confirmation dialog \(n).")
            }
        case .chain(let step):
            return ConfirmationDialogContent("Chained dialog \(step) of 3", titleVisibility: .visible) {
                if step < 3 {
                    Button("Next") {
                        log.add("Chain dialog \(step): Next")
                        present(.chain(step: step + 1))
                    }
                }
                Button("Stop", role: .cancel) { log.add("Chain dialog \(step): Stop") }
            }
        }
    }
}

/// Builds a path item that logs its `onDismiss`
@MainActor
private func labItem(_ destination: some NavigationDestination, _ type: PresentationType, anchor: AnyHashable? = nil) -> PresentationPathDestination {
    let name = "\(type) \(destination)"
    return PresentationPathDestination(destination, type: type, anchor: anchor) {
        DialogLabLog.shared.add("onDismiss \(name)")
    }
}

/// The same item, pointing at `anchor` if it is a confirmation dialog
private func anchored(_ item: PresentationPathDestination, to anchor: AnyHashable?) -> PresentationPathDestination {
    PresentationPathDestination(item.destination, type: item.type, anchor: anchor, onDismiss: item.onDismiss)
}

/// Title of the chained dialogs row, which every dialog of the chain points at
private let chainedDialogsTitle = "Chained dialogs (action presents next)"

/// Registers the lab's alerts and confirmation dialogs
struct LabDialogDestinations: ViewModifier {
    @Environment(Router.self)
    private var router

    @Environment(\.dismissAllPresentations)
    private var dismissAllPresentations

    func body(content: Content) -> some View {
        content
            .alertDestination(for: LabAlert.self) { alert in
                alert.content(
                    present: { router.presentationPath.append(labItem($0, .alert)) },
                    dismissAll: dismissAllPresentations
                )
            }
            .confirmationDialogDestination(for: LabDialog.self) { dialog in
                dialog.content(present: { router.presentationPath.append(labItem($0, .confirmationDialog, anchor: chainedDialogsTitle)) })
            }
    }
}

// MARK: - View

struct DialogLabView: View {
    @Environment(Router.self)
    private var router

    private var log: DialogLabLog { .shared }

    var body: some View {
        List {
            Section("Single") {
                AlertLink(destination: LabAlert.numbered(1) as any NavigationDestination) {
                    Text("Alert")
                } onDismiss: {
                    log.add("onDismiss AlertLink")
                }

                ConfirmationDialogLink(destination: LabDialog.numbered(1) as any NavigationDestination) {
                    Text("Confirmation dialog")
                } onDismiss: {
                    log.add("onDismiss ConfirmationDialogLink")
                }
            }

            Section("Several in the path at once") {
                labButton("3 alerts") {
                    [labItem(LabAlert.numbered(1), .alert), labItem(LabAlert.numbered(2), .alert), labItem(LabAlert.numbered(3), .alert)]
                }
                labButton("3 confirmation dialogs") {
                    [labItem(LabDialog.numbered(1), .confirmationDialog), labItem(LabDialog.numbered(2), .confirmationDialog), labItem(LabDialog.numbered(3), .confirmationDialog)]
                }
                labButton("Alert + confirmation dialog") {
                    [labItem(LabAlert.numbered(1), .alert), labItem(LabDialog.numbered(2), .confirmationDialog)]
                }
                labButton("Confirmation dialog + alert") {
                    [labItem(LabDialog.numbered(1), .confirmationDialog), labItem(LabAlert.numbered(2), .alert)]
                }
                labButton("Same alert twice (double tap)") {
                    [labItem(LabAlert.numbered(1), .alert), labItem(LabAlert.numbered(1), .alert)]
                }
                labButton("Alert + sheet") {
                    [labItem(LabAlert.numbered(1), .alert), labItem(MyDestination.dialogLab, .sheet)]
                }
                labButton("Sheet + 2 alerts (deep link)") {
                    [labItem(MyDestination.dialogLab, .sheet), labItem(LabAlert.numbered(1), .alert), labItem(LabAlert.numbered(2), .alert)]
                }
                labButton("Log out alert + 2 queued alerts") {
                    [labItem(LabAlert.logout, .alert), labItem(LabAlert.numbered(2), .alert), labItem(LabAlert.numbered(3), .alert)]
                }
            }

            Section("Overlapping in time") {
                delayedButton("Alert, 2nd alert added after 2 s", first: labItem(LabAlert.numbered(1), .alert)) {
                    router.presentationPath.append(labItem(LabAlert.lateArrival, .alert))
                }
                delayedButton("Dialog, alert added after 2 s", first: labItem(LabDialog.numbered(1), .confirmationDialog)) {
                    router.presentationPath.append(labItem(LabAlert.lateArrival, .alert))
                }
                delayedButton("Alert, sheet added after 2 s", first: labItem(LabAlert.numbered(1), .alert)) {
                    router.presentationPath.append(labItem(MyDestination.dialogLab, .sheet))
                }
                delayedButton("Alert, replaced in path after 2 s", first: labItem(LabAlert.numbered(1), .alert)) {
                    replaceLastDialog(with: labItem(LabAlert.lateArrival, .alert))
                }
                delayedButton("Dialog, replaced in path after 2 s", first: labItem(LabDialog.numbered(1), .confirmationDialog)) {
                    replaceLastDialog(with: labItem(LabDialog.numbered(2), .confirmationDialog))
                }
                delayedButton("Alert, replaced by a dialog after 2 s", first: labItem(LabAlert.numbered(1), .alert)) {
                    replaceLastDialog(with: labItem(LabDialog.numbered(2), .confirmationDialog))
                }
                delayedButton("Alert, removed by code after 2 s", first: labItem(LabAlert.numbered(1), .alert)) {
                    router.presentationPath.removeAll { $0.type == .alert }
                }
                delayedButton("Alert, removed by code + new alert 0.2 s later", first: labItem(LabAlert.numbered(1), .alert)) {
                    router.presentationPath.removeAll { $0.type == .alert }
                    Task {
                        try? await Task.sleep(for: .milliseconds(200))
                        log.add("adding late alert")
                        router.presentationPath.append(labItem(LabAlert.lateArrival, .alert))
                    }
                }
                labButton("Chained alerts (action presents next)") {
                    [labItem(LabAlert.chain(step: 1), .alert)]
                }
                labButton(chainedDialogsTitle) {
                    [labItem(LabDialog.chain(step: 1), .confirmationDialog)]
                }
            }

            Section("Inside a sheet") {
                SheetLink(destination: .dialogLab) {
                    Text("Open this lab as a sheet")
                }
            }
        }
        .navigationTitle("Dialog lab")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            statusPanel
        }
    }

    /// Replaces the last element of the path, if it is an alert or confirmation dialog
    private func replaceLastDialog(with item: PresentationPathDestination) {
        guard let last = router.presentationPath.indices.last,
              [.alert, .confirmationDialog].contains(router.presentationPath[last].type) else {
            log.add("nothing to replace")
            return
        }
        log.add("replacing \(router.presentationPath[last].destination)")
        // The replacement points at the same row
        router.presentationPath[last] = anchored(item, to: router.presentationPath[last].anchor)
    }

    private func labButton(_ title: String, items: @escaping () -> [PresentationPathDestination]) -> some View {
        Button(title) {
            log.add("tap: \(title)")
            router.presentationPath.append(contentsOf: items().map { anchored($0, to: title) })
        }
        .confirmationDialogAnchor(title)
    }

    private func delayedButton(_ title: String, first: @autoclosure @escaping () -> PresentationPathDestination, then: @escaping () -> Void) -> some View {
        Button(title) {
            log.add("tap: \(title)")
            router.presentationPath.append(anchored(first(), to: title))
            Task {
                try? await Task.sleep(for: .seconds(2))
                log.add("2 s passed")
                then()
            }
        }
        .confirmationDialogAnchor(title)
    }

    private var statusPanel: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Path").font(.caption.bold())
                Spacer()
                Button("Clear log") { log.clear() }
                    .font(.caption)
            }
            if router.presentationPath.isEmpty {
                Text("[]").font(.caption2.monospaced())
            }
            ForEach(Array(router.presentationPath.enumerated()), id: \.offset) { idx, item in
                Text("\(idx): \(String(describing: item.type)) \(String(describing: item.destination))")
                    .font(.caption2.monospaced())
            }
            Divider()
            ForEach(Array(log.entries.suffix(7).enumerated()), id: \.offset) { _, entry in
                Text(entry)
                    .font(.caption2.monospaced())
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(.thinMaterial)
    }
}

#Preview {
    NavigationStack {
        DialogLabView()
    }
    .previewRouter()
}
