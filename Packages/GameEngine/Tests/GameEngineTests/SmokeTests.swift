import GameEngine
import Testing

@Suite("GameEngine smoke test")
struct SmokeTests {
    @Test("Two new games start in the same state")
    func newGamesAreEqual() {
        #expect(GameState() == GameState())
    }
}
