import AppKit
import SwiftUI

@MainActor
final class CruftRouter: ObservableObject {
    @Published var pane: Pane = .tasks
    @Published var showRunLog = false
    @Published var refreshTick = 0
    @Published var primaryActionTick = 0
    @Published var focusSearchTick = 0
}

final class CruftAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        DispatchQueue.main.async {
            guard let helpMenu = NSApp.helpMenu,
                  let helpItem = NSApp.mainMenu?.items.first(where: { $0.submenu === helpMenu }) else {
                return
            }
            NSApp.mainMenu?.removeItem(helpItem)
            NSApp.helpMenu = nil
        }
    }
}

@main
struct CruftApp: App {
    @NSApplicationDelegateAdaptor(CruftAppDelegate.self) private var appDelegate
    @StateObject private var router = CruftRouter()

    init() {
        NSWindow.allowsAutomaticWindowTabbing = false
    }

    var body: some Scene {
        Window(String(localized: "app.name", defaultValue: "Cruft"), id: "main") {
            ContentView(router: router)
                .frame(minWidth: 1120, idealWidth: 1160, minHeight: 680, idealHeight: 770)
        }
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unified(showsTitle: false))
        .defaultSize(width: 1160, height: 770)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(replacing: .help) {}

            CommandMenu(String(localized: "menu.navigate", defaultValue: "Navigate")) {
                ForEach(Array(Pane.allCases.enumerated()), id: \.element.id) { index, item in
                    Button(item.title) {
                        router.pane = item
                    }
                    .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command)
                }

                Divider()

                Button(String(localized: "menu.refresh", defaultValue: "Refresh / Rescan")) {
                    router.refreshTick += 1
                }
                .keyboardShortcut("r", modifiers: .command)

                Button(String(localized: "menu.toggleLog", defaultValue: "Toggle Run Log")) {
                    router.pane = .tasks
                    router.showRunLog.toggle()
                }
                .keyboardShortcut("l", modifiers: .command)

                Button(String(localized: "menu.find", defaultValue: "Search Current View")) {
                    router.focusSearchTick += 1
                }
                .keyboardShortcut("f", modifiers: .command)

                Button(String(localized: "menu.runPrimary", defaultValue: "Run Primary Action")) {
                    router.primaryActionTick += 1
                }
                .keyboardShortcut(.return, modifiers: .command)
            }
        }
    }
}
