import SwiftUI

@main
struct MacVideoEditorApp: App {
    @StateObject private var viewModel = EditorViewModel()

    var body: some Scene {
        WindowGroup {
            MainEditorView()
                .environmentObject(viewModel)
                .frame(minWidth: 1024, minHeight: 700)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .defaultSize(width: 1280, height: 800)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Import Media...") {
                    NotificationCenter.default.post(name: .importMedia, object: nil)
                }
                .keyboardShortcut("i", modifiers: .command)
            }
        }
    }
}

extension Notification.Name {
    static let importMedia = Notification.Name("importMedia")
}
