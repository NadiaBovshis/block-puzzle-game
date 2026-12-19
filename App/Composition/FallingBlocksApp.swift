import SwiftUI

/// The composition root: creates the app's dependencies and connects them.
@main
struct FallingBlocksApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
