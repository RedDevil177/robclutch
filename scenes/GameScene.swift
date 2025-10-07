import SpriteKit

/// GameScene ist die Hauptspiel-Szene. Hier bewegt der Spieler die Spielfigur,
/// sammelt Münzen, weicht Gegnern aus und kann das Spiel pausieren.
class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Spielfeld-Elemente
    var player: SKSpriteNode!              // Spieler-Sprite
    var isGameOver = false                  // Spielstatus: vorbei oder nicht
    var isPausedGame = false                // Spiel pausiert oder nicht
    var score = 0                           // Punkte des Spielers
    var coins = 0                           // Münzen des Spielers
    var scoreLabel: SKLabelNode!            // Label für Punkte
    var coinLabel: SKLabelNode!             // Label für Münzen
    var pauseButton: SKShapeNode!           // Pause-Button
    var enemySpeed: TimeInterval = 4.0      // Geschwindigkeit der Gegner

    /// Physik-Kategorien für die Kollisionserkennung
    struct PhysicsCategory {
        static let player: UInt32 = 0x1 << 0
        static let enemy: UInt32  = 0x1 << 1
        static let bonus: UInt32  = 0x1 << 2
    }

    // MARK: - Initialisierung
    override func didMove(to view: SKView) {
        // Gespeicherte Münzen laden
        coins = UserDefaults.standard.integer(forKey: "coinCount")
        startGame()
    }

    /// Startet das Spiel bzw. startet neu
    func startGame() {
        removeAllChildren()  // Alte Nodes entfernen
        isPaused = false
        isGameOver = false
        isPausedGame = false
        score = 0
        enemySpeed = 4.0

        backgroundColor = SKColor(red: 0.2, green: 0.1, blue: 0.05, alpha: 1.0) // dunkler Hintergrund
        physicsWorld.contactDelegate = self

        // Spieler erstellen
        player = SKSpriteNode(imageNamed: "rob")
        player.size = CGSize(width: 100, height: 100)
        player.position = CGPoint(x: frame.midX, y: 120)
        addChild(player)

        // Physik-Körper für Kollisionserkennung
        player.physicsBody = SKPhysicsBody(rectangleOf: player.size)
        player.physicsBody?.isDynamic = false
        player.physicsBody?.categoryBitMask = PhysicsCategory.player
        player.physicsBody?.contactTestBitMask = PhysicsCategory.enemy | PhysicsCategory.bonus

        // Punkte-Label rechts oben
        scoreLabel = SKLabelNode(text: "Punkte: 0")
        scoreLabel.fontName = "Arial-BoldMT"
        scoreLabel.fontSize = 25
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: frame.maxX - 20, y: frame.maxY - 50)
        scoreLabel.horizontalAlignmentMode = .right
        scoreLabel.verticalAlignmentMode = .center
        addChild(scoreLabel)

        // Coin-Label links oben mit Icon
        let coinIcon = SKSpriteNode(imageNamed: "coin")
        coinIcon.size = CGSize(width: 30, height: 30)
        coinIcon.position = CGPoint(x: 20, y: frame.maxY - 50)
        coinIcon.zPosition = 1
        addChild(coinIcon)

        coinLabel = SKLabelNode(text: "\(coins)")
        coinLabel.fontName = "Arial-BoldMT"
        coinLabel.fontSize = 25
        coinLabel.fontColor = .white
        coinLabel.position = CGPoint(x: coinIcon.position.x + 25, y: coinIcon.position.y)
        coinLabel.horizontalAlignmentMode = .left
        coinLabel.verticalAlignmentMode = .center
        addChild(coinLabel)

        // Pause-Button in der Mitte oben
        pauseButton = SKShapeNode(rectOf: CGSize(width: 30, height: 30))
        pauseButton.fillColor = .clear
        pauseButton.strokeColor = .clear
        pauseButton.position = CGPoint(x: frame.midX, y: frame.maxY - 100)
        pauseButton.name = "pauseButton"

        // Pause-Symbol (zwei Balken)
        let barWidth: CGFloat = 8
        let barHeight: CGFloat = 24
        let leftBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight))
        leftBar.fillColor = .white
        leftBar.strokeColor = .clear
        leftBar.position = CGPoint(x: -6, y: 0)
        pauseButton.addChild(leftBar)

        let rightBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight))
        rightBar.fillColor = .white
        rightBar.strokeColor = .clear
        rightBar.position = CGPoint(x: 6, y: 0)
        pauseButton.addChild(rightBar)

        addChild(pauseButton)

        // Timer: Gegner und Bonus-Objekte erzeugen
        let spawn = SKAction.run { [weak self] in
            self?.spawnRandomObject()
        }
        let delay = SKAction.wait(forDuration: 2.0)
        run(SKAction.repeatForever(SKAction.sequence([spawn, delay])), withKey: "spawnTimer")
    }

    // MARK: - Gegner und Bonus
    /// Zufällige Objekte (Gegner oder Bonus) spawnen
    func spawnRandomObject() {
        guard !isGameOver, !isPausedGame else { return }
        let random = Int.random(in: 0..<100)
        if random < 40 {
            spawnEnemy(color: .green)
        } else if random < 70 {
            spawnEnemy(color: .red)
        } else {
            spawnBonus()
        }
    }

    /// Grüner oder roter Gegner spawnen
    func spawnEnemy(color: UIColor) {
        guard !isGameOver, !isPausedGame else { return }

        let enemy: SKSpriteNode
        if color == .green {
            enemy = SKSpriteNode(imageNamed: "beer") // Punkte-Gegner
            enemy.size = CGSize(width: 50, height: 50)
            enemy.name = "pointEnemy"
        } else {
            enemy = SKSpriteNode(imageNamed: "bad") // Game Over Gegner
            enemy.size = CGSize(width: 50, height: 50)
            enemy.name = "dangerEnemy"
        }

        // Position zufällig oben
        let randomX = CGFloat.random(in: frame.minX+40 ... frame.maxX-40)
        enemy.position = CGPoint(x: randomX, y: frame.maxY)
        addChild(enemy)

        // Physik-Körper für Kollision
        enemy.physicsBody = SKPhysicsBody(rectangleOf: enemy.size)
        enemy.physicsBody?.isDynamic = true
        enemy.physicsBody?.affectedByGravity = false
        enemy.physicsBody?.categoryBitMask = PhysicsCategory.enemy
        enemy.physicsBody?.contactTestBitMask = PhysicsCategory.player

        // Gegner nach unten bewegen
        let move = SKAction.moveTo(y: frame.minY-50, duration: enemySpeed)
        let remove = SKAction.removeFromParent()
        enemy.run(SKAction.sequence([move, remove]))
    }

    /// Münzen (Bonus) spawnen
    func spawnBonus() {
        guard !isGameOver, !isPausedGame else { return }

        let bonus = SKSpriteNode(imageNamed: "coin")
        bonus.size = CGSize(width: 25, height: 25)
        let randomX = CGFloat.random(in: frame.minX+20 ... frame.maxX-20)
        bonus.position = CGPoint(x: randomX, y: frame.maxY)
        bonus.name = "bonus"
        addChild(bonus)

        bonus.physicsBody = SKPhysicsBody(circleOfRadius: bonus.size.width / 2)
        bonus.physicsBody?.isDynamic = true
        bonus.physicsBody?.affectedByGravity = false
        bonus.physicsBody?.categoryBitMask = PhysicsCategory.bonus
        bonus.physicsBody?.contactTestBitMask = PhysicsCategory.player

        let move = SKAction.moveTo(y: frame.minY-50, duration: enemySpeed + 1.5)
        let remove = SKAction.removeFromParent()
        bonus.run(SKAction.sequence([move, remove]))
    }

    // MARK: - Punkte & Münzen
    func incrementScore() {
        guard !isGameOver else { return }
        score += 10
        scoreLabel.text = "Punkte: \(score)"
        // Gegner werden schneller, je höher der Score
        if score % 25 == 0 {
            enemySpeed = max(1.0, enemySpeed - 0.5)
        }
    }

    func collectCoin() {
        coins += 1
        coinLabel.text = "\(coins)"
        UserDefaults.standard.set(coins, forKey: "coinCount")
    }

    // MARK: - Spielerbewegung
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first, !isGameOver, !isPausedGame {
            let location = touch.location(in: self)
            player.position.x = location.x
        }
    }

    // MARK: - Buttons
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first {
            let location = touch.location(in: self)
            let nodesAtPoint = nodes(at: location)
            for node in nodesAtPoint {
                if node.name == "restartButton" { startGame() }
                else if node.name == "pauseButton" { togglePause() }
                else if node.name == "resumeButton" { resumeGame() }
                else if node.name == "exitButton" { goToMainMenu() }
            }
        }
    }

    // MARK: - Kollisionen
    func didBegin(_ contact: SKPhysicsContact) {
        guard !isPausedGame else { return }
        
        let bodyA = contact.bodyA
        let bodyB = contact.bodyB
        
        // Spieler sammelt Münzen
        if (bodyA.categoryBitMask == PhysicsCategory.player && bodyB.categoryBitMask == PhysicsCategory.bonus) ||
           (bodyB.categoryBitMask == PhysicsCategory.player && bodyA.categoryBitMask == PhysicsCategory.bonus) {
            let bonusNode = bodyA.categoryBitMask == PhysicsCategory.bonus ? bodyA.node : bodyB.node
            bonusNode?.removeFromParent()
            collectCoin()
        }
        
        // Spieler trifft Gegner
        if (bodyA.categoryBitMask == PhysicsCategory.player && bodyB.categoryBitMask == PhysicsCategory.enemy) ||
           (bodyB.categoryBitMask == PhysicsCategory.player && bodyA.categoryBitMask == PhysicsCategory.enemy) {
            let enemyNode = bodyA.categoryBitMask == PhysicsCategory.enemy ? bodyA.node : bodyB.node
            if let enemySprite = enemyNode as? SKSpriteNode {
                if enemySprite.name == "dangerEnemy" {
                    gameOver()
                } else if enemySprite.name == "pointEnemy" {
                    enemySprite.removeFromParent()
                    incrementScore()
                }
            }
        }
    }

    // MARK: - Pause & Menü
    func togglePause() {
        guard !isGameOver else { return }
        isPausedGame = true
        isPaused = true

        let label = SKLabelNode(text: "Paused")
        label.fontName = "Arial-BoldMT"
        label.fontSize = 50
        label.fontColor = .white
        label.position = CGPoint(x: frame.midX, y: frame.midY + 80)
        label.name = "pauseLabel"
        addChild(label)

        addMenuButton(text: "Resume", name: "resumeButton", yOffset: 20)
        addMenuButton(text: "Restart", name: "restartButton", yOffset: -40)
        addMenuButton(text: "Exit", name: "exitButton", yOffset: -100)
    }

    func resumeGame() {
        removePauseMenu()
        isPausedGame = false
        isPaused = false
    }

    func removePauseMenu() {
        childNode(withName: "pauseLabel")?.removeFromParent()
        childNode(withName: "resumeButton")?.removeFromParent()
        childNode(withName: "restartButton")?.removeFromParent()
        childNode(withName: "exitButton")?.removeFromParent()
    }

    // MARK: - Game Over
    func gameOver() {
        guard !isGameOver else { return }
        isGameOver = true
        isPaused = true

        let manager = HighscoreManager()

        // Highscore prüfen und speichern
        let isHighscore = manager.isHighscore(score)
        let isBestScore = manager.isBestScore(score)
        manager.addScore(score)

        // Game Over Label
        let gameOverLabel = SKLabelNode(text: "Game Over")
        gameOverLabel.fontName = "Arial-BoldMT"
        gameOverLabel.fontSize = 50
        gameOverLabel.fontColor = .white
        gameOverLabel.position = CGPoint(x: frame.midX, y: frame.midY)
        addChild(gameOverLabel)

        // Highscore Hinweis
        if isBestScore || isHighscore {
            let text = isBestScore ? "NEW HIGHSCORE!!" : "AWESOME SCORE!!"
            let highscoreLabel = SKLabelNode(text: text)
            highscoreLabel.fontName = "Arial-BoldMT"
            highscoreLabel.fontSize = 40
            highscoreLabel.fontColor = .yellow
            highscoreLabel.position = CGPoint(x: frame.midX, y: gameOverLabel.position.y + 60)
            addChild(highscoreLabel)

            // Pulsierende Animation
            let scaleUp = SKAction.scale(to: 1.8, duration: 0.5)
            let scaleDown
= SKAction.scale(to: 1.0, duration: 0.5)
            let pulse = SKAction.sequence([scaleUp, scaleDown])
            let repeatPulse = SKAction.repeatForever(pulse)
            highscoreLabel.run(repeatPulse)
        }

        // Restart und Exit Buttons
        addMenuButton(text: "Restart", name: "restartButton", yOffset: -80)
        addMenuButton(text: "Exit", name: "exitButton", yOffset: -140)
    }

    func showHighscoreText(_ text: String) {
        let highscoreLabel = SKLabelNode(text: text)
        highscoreLabel.fontName = "Arial-BoldMT"
        highscoreLabel.fontSize = 45
        highscoreLabel.fontColor = .systemYellow
        highscoreLabel.position = CGPoint(x: frame.midX, y: frame.midY + 140)
        highscoreLabel.alpha = 0
        addChild(highscoreLabel)

        // Coole Animation: Einblenden + Pulsieren
        let fadeIn = SKAction.fadeIn(withDuration: 0.5)
        let scaleUp = SKAction.scale(to: 1.2, duration: 0.5)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.5)
        let pulse = SKAction.sequence([scaleUp, scaleDown])
        let repeatPulse = SKAction.repeatForever(pulse)
        highscoreLabel.run(fadeIn) {
            highscoreLabel.run(repeatPulse)
        }
    }

    func addMenuButton(text: String, name: String, yOffset: CGFloat) {
        let button = SKLabelNode(text: text)
        button.fontName = "Arial-BoldMT"
        button.fontSize = 40
        button.fontColor = .yellow
        button.position = CGPoint(x: frame.midX, y: frame.midY + yOffset)
        button.name = name
        addChild(button)
    }

    func goToMainMenu() {
        if let view = self.view {
            let menuScene = MainMenuScene(size: view.bounds.size)
            menuScene.scaleMode = .aspectFill
            view.presentScene(menuScene, transition: SKTransition.fade(withDuration: 1.0))
        }
    }
}
