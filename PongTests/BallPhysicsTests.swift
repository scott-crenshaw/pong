import XCTest
@testable import Pong

final class BallPhysicsTests: XCTestCase {

    func testServeTowardRightSetsPositiveXVelocity() {
        var physics = BallPhysics()
        physics.serve(towardRight: true)
        XCTAssertGreaterThan(physics.velocity.x, 0)
    }

    func testServeTowardLeftSetsNegativeXVelocity() {
        var physics = BallPhysics()
        physics.serve(towardRight: false)
        XCTAssertLessThan(physics.velocity.x, 0)
    }

    func testServeResetsSpeedToBase() {
        var physics = BallPhysics()
        physics.currentSpeed = 1000
        physics.serve(towardRight: true)
        XCTAssertEqual(physics.currentSpeed, Constants.ballBaseSpeed)
    }

    func testWallBounceTopReversesYVelocity() {
        var physics = BallPhysics()
        physics.velocity = CGPoint(x: 100, y: 200)
        var pos = CGPoint(x: 400, y: Constants.sceneHeight) // at top
        let bounced = physics.update(ballPosition: &pos, dt: 1.0 / 60.0)
        XCTAssertTrue(bounced)
        XCTAssertLessThan(physics.velocity.y, 0)
    }

    func testWallBounceBottomReversesYVelocity() {
        var physics = BallPhysics()
        physics.velocity = CGPoint(x: 100, y: -200)
        var pos = CGPoint(x: 400, y: 0) // at bottom
        let bounced = physics.update(ballPosition: &pos, dt: 1.0 / 60.0)
        XCTAssertTrue(bounced)
        XCTAssertGreaterThan(physics.velocity.y, 0)
    }

    func testNoBounceInMiddle() {
        var physics = BallPhysics()
        physics.velocity = CGPoint(x: 100, y: 100)
        var pos = CGPoint(x: 400, y: 300)
        let bounced = physics.update(ballPosition: &pos, dt: 1.0 / 60.0)
        XCTAssertFalse(bounced)
    }

    func testPaddleBounceIncreasesSpeed() {
        var physics = BallPhysics()
        physics.serve(towardRight: true)
        let speedBefore = physics.currentSpeed
        physics.paddleBounce(offset: 0, towardRight: false)
        XCTAssertGreaterThan(physics.currentSpeed, speedBefore)
    }

    func testPaddleBounceCenterReturnsFlatAngle() {
        var physics = BallPhysics()
        physics.serve(towardRight: true)
        physics.paddleBounce(offset: 0, towardRight: false)
        // Center offset should produce near-zero Y velocity
        XCTAssertLessThan(abs(physics.velocity.y), 1.0)
    }

    func testPaddleBounceEdgeReturnsSteepAngle() {
        var physics = BallPhysics()
        physics.serve(towardRight: true)
        physics.paddleBounce(offset: 1.0, towardRight: false)
        // Edge offset should produce significant Y velocity
        XCTAssertGreaterThan(abs(physics.velocity.y), abs(physics.velocity.x) * 0.5)
    }

    func testResetClearsVelocity() {
        var physics = BallPhysics()
        physics.serve(towardRight: true)
        physics.reset()
        XCTAssertEqual(physics.velocity.x, 0)
        XCTAssertEqual(physics.velocity.y, 0)
        XCTAssertEqual(physics.currentSpeed, Constants.ballBaseSpeed)
    }
}
