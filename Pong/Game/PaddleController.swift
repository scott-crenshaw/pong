import Foundation

struct AIController {
    private var reactionFrames: Int = 0
    private var targetY: CGFloat = Constants.sceneHeight / 2

    /// Update AI paddle position. Returns the new Y for the paddle.
    mutating func update(
        paddleY: CGFloat,
        ballPosition: CGPoint,
        ballVelocity: CGPoint,
        ballSpeed: CGFloat,
        dt: CGFloat
    ) -> CGFloat {
        // Only react when ball is moving toward AI (right side)
        guard ballVelocity.x > 0 else {
            // Drift toward center when ball moves away
            let center = Constants.sceneHeight / 2
            let driftSpeed = ballSpeed * Constants.aiSpeedFactor * 0.3
            return moveToward(current: paddleY, target: center, speed: driftSpeed, dt: dt)
        }

        // Reaction delay
        reactionFrames += 1
        if reactionFrames >= Constants.aiReactionDelay {
            reactionFrames = 0
            targetY = ballPosition.y
        }

        let aiSpeed = ballSpeed * Constants.aiSpeedFactor
        return moveToward(current: paddleY, target: targetY, speed: aiSpeed, dt: dt)
    }

    private func moveToward(current: CGFloat, target: CGFloat, speed: CGFloat, dt: CGFloat) -> CGFloat {
        let diff = target - current
        let maxMove = speed * dt
        let halfPaddle = Constants.paddleHeight / 2
        let minY = halfPaddle
        let maxY = Constants.sceneHeight - halfPaddle

        var newY: CGFloat
        if abs(diff) <= maxMove {
            newY = target
        } else {
            newY = current + (diff > 0 ? maxMove : -maxMove)
        }
        return min(max(newY, minY), maxY)
    }

    mutating func reset() {
        reactionFrames = 0
        targetY = Constants.sceneHeight / 2
    }
}
