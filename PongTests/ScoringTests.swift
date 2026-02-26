import XCTest
@testable import Pong

final class ScoringTests: XCTestCase {

    func testScoreIncrementOnPlayerScore() {
        var state = GameStateManager()
        state.startGame()
        _ = state.playerScored()
        XCTAssertEqual(state.playerScore, 1)
        XCTAssertEqual(state.aiScore, 0)
    }

    func testScoreIncrementOnAIScore() {
        var state = GameStateManager()
        state.startGame()
        _ = state.aiScored()
        XCTAssertEqual(state.aiScore, 1)
        XCTAssertEqual(state.playerScore, 0)
    }

    func testScoredStateServesCorrectDirection() {
        var state = GameStateManager()
        state.startGame()
        state.state = .playing
        _ = state.playerScored()
        // After player scores, ball should serve toward AI (false = toward left/player side)
        if case .scored(let towardRight) = state.state {
            XCTAssertFalse(towardRight, "After player scores, serve toward AI side (left)")
        } else {
            XCTFail("Expected scored state")
        }
    }

    func testNewGameResetsScores() {
        var state = GameStateManager()
        state.playerScore = 8
        state.aiScore = 5
        state.reset()
        state.startGame()
        XCTAssertEqual(state.playerScore, 0)
        XCTAssertEqual(state.aiScore, 0)
    }

    func testMultipleScoresAccumulate() {
        var state = GameStateManager()
        state.startGame()
        for _ in 0..<5 {
            _ = state.playerScored()
            state.state = .playing // manually continue
        }
        XCTAssertEqual(state.playerScore, 5)
    }
}
