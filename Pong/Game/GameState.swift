import Foundation

enum PlayState {
    case waitingToStart
    case serving(timeRemaining: TimeInterval, towardRight: Bool)
    case playing
    case scored(towardRight: Bool)  // direction of next serve
    case gameOver(playerWon: Bool)
}

struct GameStateManager {
    var state: PlayState = .waitingToStart
    var playerScore: Int = 0
    var aiScore: Int = 0

    mutating func startGame() {
        playerScore = 0
        aiScore = 0
        state = .serving(timeRemaining: Constants.serveDelay, towardRight: Bool.random())
    }

    /// Returns true if game is over
    mutating func playerScored() -> Bool {
        playerScore += 1
        if playerScore >= Constants.winningScore {
            state = .gameOver(playerWon: true)
            return true
        }
        state = .scored(towardRight: false)  // serve toward AI (scored on them)
        return false
    }

    /// Returns true if game is over
    mutating func aiScored() -> Bool {
        aiScore += 1
        if aiScore >= Constants.winningScore {
            state = .gameOver(playerWon: false)
            return true
        }
        state = .scored(towardRight: true)  // serve toward player (scored on them)
        return false
    }

    mutating func beginServe(towardRight: Bool) {
        state = .serving(timeRemaining: Constants.serveDelay, towardRight: towardRight)
    }

    mutating func updateServe(dt: TimeInterval) -> (ready: Bool, towardRight: Bool) {
        guard case .serving(let remaining, let direction) = state else {
            return (false, true)
        }
        let newRemaining = remaining - dt
        if newRemaining <= 0 {
            state = .playing
            return (true, direction)
        }
        state = .serving(timeRemaining: newRemaining, towardRight: direction)
        return (false, direction)
    }

    mutating func reset() {
        state = .waitingToStart
        playerScore = 0
        aiScore = 0
    }
}
