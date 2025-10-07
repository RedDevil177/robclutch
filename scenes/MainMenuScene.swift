import SpriteKit

// Szene für das Hauptmenü des Spiels
class MainMenuScene: SKScene {

    private var coinLabel: SKLabelNode!  // Label für die Anzeige der Münzen

    // Wird aufgerufen, wenn die Szene dem View hinzugefügt wird
    override func didMove(to view: SKView) {
        // Hintergrundfarbe setzen (dunkles, warmes Orange-Braun)
        backgroundColor = SKColor(red: 0.15, green: 0.08, blue: 0.03, alpha: 1.0)

        // Animierte Sterne im Hintergrund erstellen
        createAnimatedStars(count: 50)

        // Titel-Banner-Bild erstellen
        let titleImage = SKSpriteNode(imageNamed: "rob_clutch_main")
        titleImage.size = CGSize(width: frame.width * 0.8, height: frame.height * 0.25) // Breite und Höhe relativ zum Bildschirm
        titleImage.position = CGPoint(
            x: frame.midX,  // horizontal zentriert
            y: frame.maxY - titleImage.size.height/2 - 40 // oben mit Abstand
        )
        addChild(titleImage)  // zum Scene-Tree hinzufügen

        // Coins-Icon links oben
        let coinIcon = SKSpriteNode(imageNamed: "coin")
        coinIcon.size = CGSize(width: 30, height: 30)
        coinIcon.position = CGPoint(x: 20, y: frame.maxY - 50) // etwas unterhalb der Notch
        coinIcon.zPosition = 1
        addChild(coinIcon)

        // Coin-Label daneben
        let savedCoins = UserDefaults.standard.integer(forKey: "coinCount") // gespeicherte Münzen laden
        coinLabel = SKLabelNode(text: "\(savedCoins)")
        coinLabel.fontName = "Arial-BoldMT"
        coinLabel.fontSize = 25
        coinLabel.fontColor = .white
        coinLabel.position = CGPoint(x: coinIcon.position.x + 25, y: coinIcon.position.y)
        coinLabel.horizontalAlignmentMode = .left  // linksbündig zum Icon
        coinLabel.verticalAlignmentMode = .center
        addChild(coinLabel)

        // Play-Button (größer und weiter oben)
        let playButton = SKLabelNode(text: "Play")
        playButton.fontName = "Arial-BoldMT"
        playButton.fontSize = 50
        playButton.fontColor = .systemYellow
        playButton.position = CGPoint(x: frame.midX, y: frame.midY + 80) // leicht oberhalb der Mitte
        playButton.name = "playButton" // Name, um ihn im Touch-Event zu erkennen
        addChild(playButton)

        // Highscores-Button
        let highscoreButton = SKLabelNode(text: "Highscores")
        highscoreButton.fontName = "Arial-BoldMT"
        highscoreButton.fontSize = 35
        highscoreButton.fontColor = .white
        highscoreButton.position = CGPoint(x: frame.midX, y: frame.midY - 30)
        highscoreButton.name = "highscoreButton"
        addChild(highscoreButton)

        // Achievements-Button
        let achievementsButton = SKLabelNode(text: "Achievements")
        achievementsButton.fontName = "Arial-BoldMT"
        achievementsButton.fontSize = 35
        achievementsButton.fontColor = .white
        achievementsButton.position = CGPoint(x: frame.midX, y: frame.midY - 90)
        achievementsButton.name = "achievementsButton"
        addChild(achievementsButton)

        // How To-Button
        let howToButton = SKLabelNode(text: "How To")
        howToButton.fontName = "Arial-BoldMT"
        howToButton.fontSize = 35
        howToButton.fontColor = .white
        howToButton.position = CGPoint(x: frame.midX, y: frame.midY - 150)
        howToButton.name = "howToButton"
        addChild(howToButton)

        // Sanftes Pulsieren für den Play-Button
        let pulseUp = SKAction.scale(to: 1.05, duration: 0.8)   // leicht vergrößern
        let pulseDown = SKAction.scale(to: 1.0, duration: 0.8)  // wieder zurück
        let pulse = SKAction.sequence([pulseUp, pulseDown])
        playButton.run(SKAction.repeatForever(pulse))           // endlose Wiederholung
    }

    // MARK: - Hintergrund Animation
    private func createAnimatedStars(count: Int) {
        // Erzeugt animierte Sterne als Hintergrundeffekt
        for _ in 0..<count {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...5)) // zufällige Größe
            star.fillColor = .yellow
            star.strokeColor = .clear
            star.alpha = CGFloat.random(in: 0.3...0.7) // unterschiedliche Helligkeit
            let startX = CGFloat.random(in: 0...frame.width)
            let startY = CGFloat.random(in: 0...frame.height)
            star.position = CGPoint(x: startX, y: startY)
            addChild(star)

            // Bewegung von oben nach unten
            let moveDuration = CGFloat.random(in: 8...15)
            let endY = -10.0
            let moveAction = SKAction.moveTo(y: endY, duration: TimeInterval(moveDuration))

            // Zurücksetzen an den oberen Bildschirmrand
            let resetAction = SKAction.run {
                star.position.y = self.frame.height + 10
                star.position.x = CGFloat.random(in: 0...self.frame.width)
            }

            let sequence = SKAction.sequence([moveAction, resetAction])
            star.run(SKAction.repeatForever(sequence))
        }
    }

    // Touch-Events behandeln
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }         // nur ersten Touch berücksichtigen
        let location = touch.location(in: self)
        let nodesAtPoint = nodes(at: location)

        // Prüfen, welcher Button getroffen wurde
        for node in nodesAtPoint {
            switch node.name {
            case "playButton":
                if let view = self.view {
                    let scene = GameScene(size: view.bounds.size)
                    scene.scaleMode = .aspectFill
                    view.presentScene(scene, transition: SKTransition.fade(withDuration: 0.5))
                }
            case "highscoreButton":
                if let view = self.view {
                    let scene = HighscoreScene(size: view.bounds.size)
                    scene.scaleMode = .aspectFill
                    view.presentScene(scene, transition: SKTransition.fade(withDuration: 0.5))
                }
            case "achievementsButton":
                if let view = self.view {
                    let scene = AchievementsScene(size: view.bounds.size)
                    scene.scaleMode = .aspectFill
                    view.presentScene(scene, transition: SKTransition.fade(withDuration: 0.5))
                }
            case "howToButton":
                if let view = self.view {
                    let scene = HowToScene(size: view.bounds.size)
                    scene.scaleMode = .aspectFill
                    view.presentScene(scene, transition: SKTransition.fade(withDuration: 0.5))
                }
            default:
                break
            }
        }
    }

    // Aktualisiert die Münzen-Anzeige in Echtzeit
    override func update(_ currentTime: TimeInterval) {
        let savedCoins = UserDefaults.standard.integer(forKey: "coinCount") // aktuellen Wert laden
        coinLabel.text = "\(savedCoins)"                                    // Text aktualisieren
    }

}
