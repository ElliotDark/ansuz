import SwiftUI

@main
struct QuadCastApp: App {
    @StateObject private var model = Model()

    init() {
        let arguments = CommandLine.arguments
        if let i = arguments.firstIndex(of: "--login") {
            exit(LoginItem.runCommand(arguments.dropFirst(i + 1).first ?? "status"))
        }
    }

    var body: some Scene {
        MenuBarExtra {
            PanelView(model: model)
        } label: {
            Image(nsImage: RuneMark.menuBarImage(muted: model.muted == true))
        }
        .menuBarExtraStyle(.window)
    }
}
