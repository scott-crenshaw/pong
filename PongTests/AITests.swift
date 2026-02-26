import XCTest
@testable import Pong

final class AITests: XCTestCase {

    func testAIMovesTowardBallWhenApproaching() {
        var ai = AIController()
        let paddleY: CGFloat = 300
        let ballPos = CGPoint(x: 600, y: 400) // ball above paddle
        let ballVel = CGPoint(x: 100, y: 0) // moving toward AI

        // Run several frames to let reaction delay pass
        var newY = paddleY
        for _ in 0..<10 {
            newY = ai.update(paddleY: newY, ballPosition: ballPos,
                             ballVelocity: ballVel, ballSpeed: 320, dt: 1.0 / 60.0)
        }
        XCTAssertGreaterThan(newY, paddleY, "AI should move up toward ball")
    }

    func testAIDriftsTowardCenterWhenBallRetreats() {
        var ai = AIController()
        let paddleY: CGFloat = 200 // below center
        let ballPos = CGPoint(x: 200, y: 400) // ball on other side
        let ballVel = CGPoint(x: -100, y: 0) // moving away from AI

        var newY = paddleY
        for _ in 0..<30 {
            newY = ai.update(paddleY: newY, ballPosition: ballPos,
                             ballVelocity: ballVel, ballSpeed: 320, dt: 1.0 / 60.0)
        }
        XCTAssertGreaterThan(newY, paddleY, "AI should drift toward center")
    }

    func testAISpeedIsCapped() {
        var ai = AIController()
        let paddleY: CGFloat = 100
        let ballPos = CGPoint(x: 700, y: 500) // ball far above
        let ballVel = CGPoint(x: 100, y: 0)
        let ballSpeed: CGFloat = 1000

        // Even with high ball speed, AI should move at most aiSpeedFactor * ballSpeed * dt
        var newY = paddleY
        for _ in 0..<Constants.aiReactionDelay + 1 {
            newY = ai.update(paddleY: newY, ballPosition: ballPos,
                             ballVelocity: ballVel, ballSpeed: ballSpeed, dt: 1.0 / 60.0)
        }
        let maxMovePerFrame = ballSpeed * Constants.aiSpeedFactor * (1.0 / 60.0)
        let totalFrames = CGFloat(Constants.aiReactionDelay + 1)
        let maxTotalMove = maxMovePerFrame * totalFrames
        XCTAssertLessThanOrEqual(newY - paddleY, maxTotalMove + 1)
    }

    func testAIStaysInBounds() {
        var ai = AIController()
        let ballVel = CGPoint(x: 100, y: 0)

        // Try to push AI past top
        var newY = Constants.sceneHeight - 10
        let ballPos = CGPoint(x: 700, y: Constants.sceneHeight + 100)
        for _ in 0..<30 {
            newY = ai.update(paddleY: newY, ballPosition: ballPos,
                             ballVelocity: ballVel, ballSpeed: 500, dt: 1.0 / 60.0)
        }
        let maxY = Constants.sceneHeight - Constants.paddleHeight / 2
        XCTAssertLessThanOrEqual(newY, maxY)
    }
}
