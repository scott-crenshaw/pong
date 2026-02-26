import Foundation

struct BallPhysics {
    var velocity: CGPoint = .zero
    var currentSpeed: CGFloat = Constants.ballBaseSpeed

    /// Launch the ball from center with a random slight angle
    mutating func serve(towardRight: Bool) {
        currentSpeed = Constants.ballBaseSpeed
        let angle = CGFloat.random(in: -0.3...0.3)  // slight vertical variance
        let dirX: CGFloat = towardRight ? 1 : -1
        velocity = CGPoint(
            x: dirX * currentSpeed * cos(angle),
            y: currentSpeed * sin(angle))
    }

    /// Move the ball and handle top/bottom wall bounces.
    /// Returns true if a wall bounce occurred.
    mutating func update(ballPosition: inout CGPoint, dt: CGFloat) -> Bool {
        ballPosition.x += velocity.x * dt
        ballPosition.y += velocity.y * dt

        let halfBall = Constants.ballSize / 2
        var bounced = false

        // Top wall
        if ballPosition.y + halfBall >= Constants.sceneHeight {
            ballPosition.y = Constants.sceneHeight - halfBall
            velocity.y = -abs(velocity.y)
            bounced = true
        }
        // Bottom wall
        if ballPosition.y - halfBall <= 0 {
            ballPosition.y = halfBall
            velocity.y = abs(velocity.y)
            bounced = true
        }

        return bounced
    }

    /// Calculate exit angle and speed boost after hitting a paddle.
    /// offset: -1.0 (bottom edge) to +1.0 (top edge) of paddle
    mutating func paddleBounce(offset: CGFloat, towardRight: Bool) {
        currentSpeed *= Constants.ballSpeedIncrement
        let angle = offset * Constants.ballMaxAngle
        let dirX: CGFloat = towardRight ? 1 : -1
        velocity = CGPoint(
            x: dirX * currentSpeed * cos(angle),
            y: currentSpeed * sin(angle))
    }

    mutating func reset() {
        velocity = .zero
        currentSpeed = Constants.ballBaseSpeed
    }
}
