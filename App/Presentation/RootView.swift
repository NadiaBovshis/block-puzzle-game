import SwiftUI

/// Placeholder screen until the first game screen exists.
struct RootView: View {
    var body: some View {
        ContentUnavailableView(
            "Falling Blocks",
            systemImage: "square.grid.3x3.fill",
            description: Text("The game is not built yet.")
        )
    }
}

#Preview {
    RootView()
}
