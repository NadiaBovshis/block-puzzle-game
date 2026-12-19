import SwiftUI
import Testing
@testable import FallingBlocks

@Suite("App smoke test")
@MainActor
struct SmokeTests {
    @Test("The root view can be created and has content")
    func rootViewHasContent() {
        let host = UIHostingController(rootView: RootView())

        let size = host.sizeThatFits(in: CGSize(width: 390, height: 844))

        #expect(size.width > 0)
        #expect(size.height > 0)
    }
}
