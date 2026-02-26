import Foundation

enum Constants {
    // Scene
    static let sceneWidth: CGFloat = 800
    static let sceneHeight: CGFloat = 600

    // Paddle — ~12% of screen height, ~1.2% of width, 5% inset
    static let paddleHeight: CGFloat = sceneHeight * 0.12
    static let paddleWidth: CGFloat = sceneWidth * 0.012
    static let paddleInset: CGFloat = sceneWidth * 0.05

    // Paddle speed — full traverse in ~2 seconds at 60fps
    static let paddleSpeed: CGFloat = sceneHeight / 2.0

    // Ball — ~1.7% of screen height, square
    static let ballSize: CGFloat = sceneHeight * 0.017

    // Ball speed — crosses screen in ~2.5 seconds at base speed
    static let ballBaseSpeed: CGFloat = sceneWidth / 2.5
    static let ballSpeedIncrement: CGFloat = 1.06  // 6% per paddle hit
    static let ballMaxAngle: CGFloat = 75.0 * .pi / 180.0  // 75 degrees from horizontal

    // Scoring
    static let winningScore: Int = 11

    // Serve
    static let serveDelay: TimeInterval = 1.0

    // AI
    static let aiSpeedFactor: CGFloat = 0.8  // 80% of ball speed
    static let aiReactionDelay: Int = 3      // frames of delay

    // Center line
    static let centerLineDashLength: CGFloat = 10
    static let centerLineGapLength: CGFloat = 8
    static let centerLineWidth: CGFloat = 2

    // Score display
    static let scoreFontSize: CGFloat = 48
    static let scoreYPosition: CGFloat = sceneHeight * 0.88
    static let scoreXOffset: CGFloat = sceneWidth * 0.15
}
