import SpriteKit

class GameScene: SKScene {

    let playerPaddle = SKSpriteNode(color: .white, size: CGSize(
        width: Constants.paddleWidth, height: Constants.paddleHeight))
    let aiPaddle = SKSpriteNode(color: .white, size: CGSize(
        width: Constants.paddleWidth, height: Constants.paddleHeight))
    let ball = SKSpriteNode(color: .white, size: CGSize(
        width: Constants.ballSize, height: Constants.ballSize))

    let playerScoreLabel = SKLabelNode(fontNamed: "Courier-Bold")
    let aiScoreLabel = SKLabelNode(fontNamed: "Courier-Bold")

    override func didMove(to view: SKView) {
        backgroundColor = .black

        setupPaddles()
        setupBall()
        setupCenterLine()
        setupScoreLabels()
    }

    private func setupPaddles() {
        playerPaddle.position = CGPoint(
            x: Constants.paddleInset,
            y: Constants.sceneHeight / 2)
        addChild(playerPaddle)

        aiPaddle.position = CGPoint(
            x: Constants.sceneWidth - Constants.paddleInset,
            y: Constants.sceneHeight / 2)
        addChild(aiPaddle)
    }

    private func setupBall() {
        ball.position = CGPoint(
            x: Constants.sceneWidth / 2,
            y: Constants.sceneHeight / 2)
        addChild(ball)
    }

    private func setupCenterLine() {
        let dashHeight = Constants.centerLineDashLength
        let gapHeight = Constants.centerLineGapLength
        let centerX = Constants.sceneWidth / 2
        var y: CGFloat = 0

        while y < Constants.sceneHeight {
            let dash = SKSpriteNode(color: .white, size: CGSize(
                width: Constants.centerLineWidth, height: dashHeight))
            dash.position = CGPoint(x: centerX, y: y + dashHeight / 2)
            addChild(dash)
            y += dashHeight + gapHeight
        }
    }

    private func setupScoreLabels() {
        playerScoreLabel.text = "0"
        playerScoreLabel.fontSize = Constants.scoreFontSize
        playerScoreLabel.fontColor = .white
        playerScoreLabel.position = CGPoint(
            x: Constants.sceneWidth / 2 - Constants.scoreXOffset,
            y: Constants.scoreYPosition)
        addChild(playerScoreLabel)

        aiScoreLabel.text = "0"
        aiScoreLabel.fontSize = Constants.scoreFontSize
        aiScoreLabel.fontColor = .white
        aiScoreLabel.position = CGPoint(
            x: Constants.sceneWidth / 2 + Constants.scoreXOffset,
            y: Constants.scoreYPosition)
        addChild(aiScoreLabel)
    }
}
