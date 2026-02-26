import XCTest
@testable import Pong

final class CollisionTests: XCTestCase {

    func testBallPositionUpdates() {
        var physics = BallPhysics()
        physics.velocity = CGPoint(x: 300, y: 150)
        var pos = CGPoint(x: 400, y: 300)
        let dt: CGFloat = 1.0 / 60.0
        _ = physics.update(ballPosition: &pos, dt: dt)
        XCTAssertGreaterThan(pos.x, 400)
        XCTAssertGreaterThan(pos.y, 300)
    }

    func testBallClampedToTopBound() {
        var physics = BallPhysics()
        physics.velocity = CGPoint(x: 0, y: 1000)
        var pos = CGPoint(x: 400, y: Constants.sceneHeight - 1)
        _ = physics.update(ballPosition: &pos, dt: 1.0 / 60.0)
        let maxY = Constants.sceneHeight - Constants.ballSize / 2
        XCTAssertLessThanOrEqual(pos.y, maxY)
    }

    func testBallClampedToBottomBound() {
        var physics = BallPhysics()
        physics.velocity = CGPoint(x: 0, y: -1000)
        var pos = CGPoint(x: 400, y: 1)
        _ = physics.update(ballPosition: &pos, dt: 1.0 / 60.0)
        let minY = Constants.ballSize / 2
        XCTAssertGreaterThanOrEqual(pos.y, minY)
    }

    func testPaddleBounceReversesDirection() {
        var physics = BallPhysics()
        physics.serve(towardRight: true)
        XCTAssertGreaterThan(physics.velocity.x, 0)
        physics.paddleBounce(offset: 0, towardRight: false)
        XCTAssertLessThan(physics.velocity.x, 0)
    }

    func testPaddleBounceFromLeftGoesRight() {
        var physics = BallPhysics()
        physics.serve(towardRight: false)
        physics.paddleBounce(offset: 0, towardRight: true)
        XCTAssertGreaterThan(physics.velocity.x, 0)
    }

    func testPaddleBouncePreservesSpeedMagnitude() {
        var physics = BallPhysics()
        physics.serve(towardRight: true)
        let speedBefore = physics.currentSpeed
        physics.paddleBounce(offset: 0.5, towardRight: false)
        // Speed should be speedBefore * increment
        let expectedSpeed = speedBefore * Constants.ballSpeedIncrement
        XCTAssertEqual(physics.currentSpeed, expectedSpeed, accuracy: 0.01)
    }
}
