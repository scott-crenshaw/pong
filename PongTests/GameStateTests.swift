import XCTest
@testable import Pong

final class GameStateTests: XCTestCase {

    func testInitialStateIsWaitingToStart() {
        let state = GameStateManager()
        if case .waitingToStart = state.state {
            // pass
        } else {
            XCTFail("Expected waitingToStart, got \(state.state)")
        }
    }

    func testStartGameTransitionsToServing() {
        var state = GameStateManager()
        state.startGame()
        if case .serving = state.state {
            // pass
        } else {
            XCTFail("Expected serving, got \(state.state)")
        }
    }

    func testStartGameResetsScores() {
        var state = GameStateManager()
        state.playerScore = 5
        state.aiScore = 3
        state.startGame()
        XCTAssertEqual(state.playerScore, 0)
        XCTAssertEqual(state.aiScore, 0)
    }

    func testPlayerScoredIncrementsScore() {
        var state = GameStateManager()
        state.startGame()
        _ = state.playerScored()
        XCTAssertEqual(state.playerScore, 1)
    }

    func testAIScoredIncrementsScore() {
        var state = GameStateManager()
        state.startGame()
        _ = state.aiScored()
        XCTAssertEqual(state.aiScore, 1)
    }

    func testGameOverAtWinningScore() {
        var state = GameStateManager()
        state.startGame()
        for _ in 0..<(Constants.winningScore - 1) {
            let over = state.playerScored()
            XCTAssertFalse(over)
        }
        let over = state.playerScored()
        XCTAssertTrue(over)
        if case .gameOver(let playerWon) = state.state {
            XCTAssertTrue(playerWon)
        } else {
            XCTFail("Expected gameOver")
        }
    }

    func testAIWinsGameOver() {
        var state = GameStateManager()
        state.startGame()
        for _ in 0..<Constants.winningScore {
            _ = state.aiScored()
        }
        if case .gameOver(let playerWon) = state.state {
            XCTAssertFalse(playerWon)
        } else {
            XCTFail("Expected gameOver")
        }
    }

    func testServeTimerTransitionsToPlaying() {
        var state = GameStateManager()
        state.startGame()
        // Advance past serve delay
        let result = state.updateServe(dt: Constants.serveDelay + 0.1)
        XCTAssertTrue(result.ready)
        if case .playing = state.state {
            // pass
        } else {
            XCTFail("Expected playing, got \(state.state)")
        }
    }

    func testResetGoesBackToWaiting() {
        var state = GameStateManager()
        state.startGame()
        state.reset()
        if case .waitingToStart = state.state {
            // pass
        } else {
            XCTFail("Expected waitingToStart")
        }
    }
}
