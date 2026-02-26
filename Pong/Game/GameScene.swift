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
    let messageLabel = SKLabelNode(fontNamed: "Courier-Bold")

    // Input state
    var upPressed = false
    var downPressed = false
    var playerPaddleTargetY: CGFloat = Constants.sceneHeight / 2
    var useMouseInput = false

    // Game state
    var ballPhysics = BallPhysics()
    var gameState = GameStateManager()
    var aiController = AIController()
    var lastUpdateTime: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = .black

        setupPaddles()
        setupBall()
        setupCenterLine()
        setupScoreLabels()
        setupMessageLabel()

        view.window?.acceptsMouseMovedEvents = true
        showMessage("PRESS SPACE TO START")
    }

    // MARK: - Keyboard Input

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 126: // Up arrow
            upPressed = true
            useMouseInput = false
        case 125: // Down arrow
            downPressed = true
            useMouseInput = false
        case 49: // Space bar
            handleSpacePress()
        default:
            break
        }
    }

    override func keyUp(with event: NSEvent) {
        switch event.keyCode {
        case 126: upPressed = false
        case 125: downPressed = false
        default: break
        }
    }

    // MARK: - Mouse Input

    override func mouseMoved(with event: NSEvent) {
        let location = event.location(in: self)
        playerPaddleTargetY = location.y
        useMouseInput = true
    }

    // MARK: - Game Flow

    private func handleSpacePress() {
        switch gameState.state {
        case .waitingToStart:
            gameState.startGame()
            hideMessage()
            resetBallToCenter()
            updateScoreDisplay()
        case .gameOver:
            gameState.reset()
            gameState.startGame()
            aiController.reset()
            hideMessage()
            resetBallToCenter()
            updateScoreDisplay()
            resetPaddlesToCenter()
        default:
            break
        }
    }

    private func resetBallToCenter() {
        ball.position = CGPoint(
            x: Constants.sceneWidth / 2,
            y: Constants.sceneHeight / 2)
        ballPhysics.reset()
    }

    private func resetPaddlesToCenter() {
        playerPaddle.position.y = Constants.sceneHeight / 2
        aiPaddle.position.y = Constants.sceneHeight / 2
    }

    // MARK: - Update Loop

    override func update(_ currentTime: TimeInterval) {
        let dt: CGFloat
        if lastUpdateTime == 0 {
            dt = 1.0 / 60.0
        } else {
            dt = CGFloat(currentTime - lastUpdateTime)
        }
        lastUpdateTime = currentTime

        updatePlayerPaddle(dt)
        updateAIPaddle(dt)

        switch gameState.state {
        case .waitingToStart, .gameOver:
            break
        case .serving:
            let result = gameState.updateServe(dt: TimeInterval(dt))
            if result.ready {
                ballPhysics.serve(towardRight: result.towardRight)
            }
        case .playing:
            updateBall(dt)
        case .scored(let towardRight):
            gameState.beginServe(towardRight: towardRight)
            resetBallToCenter()
        }
    }

    private func updatePlayerPaddle(_ dt: CGFloat) {
        let halfPaddle = Constants.paddleHeight / 2
        let minY = halfPaddle
        let maxY = Constants.sceneHeight - halfPaddle

        if useMouseInput {
            playerPaddle.position.y = min(max(playerPaddleTargetY, minY), maxY)
        } else {
            var newY = playerPaddle.position.y
            if upPressed { newY += Constants.paddleSpeed * dt }
            if downPressed { newY -= Constants.paddleSpeed * dt }
            playerPaddle.position.y = min(max(newY, minY), maxY)
        }
    }

    private func updateAIPaddle(_ dt: CGFloat) {
        aiPaddle.position.y = aiController.update(
            paddleY: aiPaddle.position.y,
            ballPosition: ball.position,
            ballVelocity: ballPhysics.velocity,
            ballSpeed: ballPhysics.currentSpeed,
            dt: dt)
    }

    private func updateBall(_ dt: CGFloat) {
        var pos = ball.position
        let wallBounced = ballPhysics.update(ballPosition: &pos, dt: dt)
        ball.position = pos
        if wallBounced { SoundManager.shared.playWallHit() }

        checkPaddleCollision()
        checkScoring()
    }

    private func checkPaddleCollision() {
        let halfBall = Constants.ballSize / 2
        let halfPaddleH = Constants.paddleHeight / 2
        let halfPaddleW = Constants.paddleWidth / 2

        // Player paddle (left side)
        if ballPhysics.velocity.x < 0 {
            let paddleRight = playerPaddle.position.x + halfPaddleW
            let paddleLeft = playerPaddle.position.x - halfPaddleW
            let ballLeft = ball.position.x - halfBall

            if ballLeft <= paddleRight && ball.position.x > paddleLeft {
                let paddleTop = playerPaddle.position.y + halfPaddleH
                let paddleBottom = playerPaddle.position.y - halfPaddleH
                if ball.position.y >= paddleBottom && ball.position.y <= paddleTop {
                    let offset = (ball.position.y - playerPaddle.position.y) / halfPaddleH
                    let clampedOffset = min(max(offset, -1), 1)
                    ballPhysics.paddleBounce(offset: clampedOffset, towardRight: true)
                    ball.position.x = paddleRight + halfBall
                    SoundManager.shared.playPaddleHit()
                }
            }
        }

        // AI paddle (right side)
        if ballPhysics.velocity.x > 0 {
            let paddleLeft = aiPaddle.position.x - halfPaddleW
            let paddleRight = aiPaddle.position.x + halfPaddleW
            let ballRight = ball.position.x + halfBall

            if ballRight >= paddleLeft && ball.position.x < paddleRight {
                let paddleTop = aiPaddle.position.y + halfPaddleH
                let paddleBottom = aiPaddle.position.y - halfPaddleH
                if ball.position.y >= paddleBottom && ball.position.y <= paddleTop {
                    let offset = (ball.position.y - aiPaddle.position.y) / halfPaddleH
                    let clampedOffset = min(max(offset, -1), 1)
                    ballPhysics.paddleBounce(offset: clampedOffset, towardRight: false)
                    ball.position.x = paddleLeft - halfBall
                    SoundManager.shared.playPaddleHit()
                }
            }
        }
    }

    private func checkScoring() {
        let halfBall = Constants.ballSize / 2

        // Ball passed left edge — AI scores
        if ball.position.x - halfBall <= 0 {
            SoundManager.shared.playScore()
            if gameState.aiScored() {
                showMessage("AI WINS! PRESS SPACE")
            }
            updateScoreDisplay()
            return
        }

        // Ball passed right edge — Player scores
        if ball.position.x + halfBall >= Constants.sceneWidth {
            SoundManager.shared.playScore()
            if gameState.playerScored() {
                showMessage("YOU WIN! PRESS SPACE")
            }
            updateScoreDisplay()
        }
    }

    private func updateScoreDisplay() {
        playerScoreLabel.text = "\(gameState.playerScore)"
        aiScoreLabel.text = "\(gameState.aiScore)"
    }

    // MARK: - Message Display

    private func showMessage(_ text: String) {
        messageLabel.text = text
        messageLabel.isHidden = false
    }

    private func hideMessage() {
        messageLabel.isHidden = true
    }

    // MARK: - Setup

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

    private func setupMessageLabel() {
        messageLabel.fontSize = 24
        messageLabel.fontColor = .white
        messageLabel.position = CGPoint(
            x: Constants.sceneWidth / 2,
            y: Constants.sceneHeight / 2 - 40)
        messageLabel.isHidden = true
        addChild(messageLabel)
    }
}
