import SpriteKit

/// AchievementsScene zeigt dem Spieler die verfügbaren Achievements an.
/// Hier kann man Achievements kaufen, den aktuellen Münzstand sehen und zum Hauptmenü zurückkehren.
class AchievementsScene: SKScene {

    /// Label, das die aktuellen Münzen anzeigt
    private var coinLabel: SKLabelNode!
    
    override func didMove(to view: SKView) {
        // Hintergrundfarbe für die Szene
        backgroundColor = SKColor(red: 0.2, green: 0.1, blue: 0.05, alpha: 1.0)

        // Coins-Icon links oben
        let coinIcon = SKSpriteNode(imageNamed: "coin")
        coinIcon.size = CGSize(width: 30, height: 30)
        coinIcon.position = CGPoint(x: 20, y: size.height - 50)
        coinIcon.zPosition = 1
        addChild(coinIcon)

        // Coin-Label neben dem Icon
        let savedCoins = UserDefaults.standard.integer(forKey: "coinCount")
        coinLabel = SKLabelNode(text: "\(savedCoins)")
        coinLabel.fontName = "Arial-BoldMT"
        coinLabel.fontSize = 25
        coinLabel.fontColor = .white
        coinLabel.position = CGPoint(x: coinIcon.position.x + 25, y: coinIcon.position.y)
        coinLabel.horizontalAlignmentMode = .left
        coinLabel.verticalAlignmentMode = .center
        addChild(coinLabel)
        
        // Überschrift der Szene
        let titleLabel = SKLabelNode(text: "Achievements")
        titleLabel.fontName = "Arial-BoldMT"
        titleLabel.fontSize = 50
        titleLabel.fontColor = .white
        titleLabel.position = CGPoint(x: size.width / 2, y: size.height - 100)
        addChild(titleLabel)

        // Liste der Achievements als Emojis
        let emojiList = [
            "⚔️","🛡️","🏆","📜","🔮",
            "🧭","🗡️","🎯","💎","🚀"
        ]
        let columns = 3
        let spacing: CGFloat = 30
        let extraRowSpacing: CGFloat = 30
        let itemSize: CGFloat = (size.width - spacing * CGFloat(columns + 1)) / CGFloat(columns)

        // Erstellen der Achievements als Gitter
        for (index, emoji) in emojiList.enumerated() {
            let col = index % columns
            let row = index / columns

            // Rahmen für das Achievement
            let frameNode = SKShapeNode(rectOf: CGSize(width: itemSize, height: itemSize), cornerRadius: 15)
            frameNode.fillColor = .gray
            frameNode.strokeColor = .white
            frameNode.lineWidth = 2
            frameNode.position = CGPoint(
                x: spacing + CGFloat(col) * (itemSize + spacing) + itemSize/2,
                y: size.height - (150 + CGFloat(row) * (itemSize + spacing + extraRowSpacing) + itemSize/2)
            )

            // Emoji in der Mitte des Rahmens
            let label = SKLabelNode(text: emoji)
            label.fontSize = itemSize * 0.6
            label.verticalAlignmentMode = .center
            label.horizontalAlignmentMode = .center
            frameNode.addChild(label)

            // Graues Overlay für noch nicht gekaufte Achievements
            let overlay = SKShapeNode(rectOf: CGSize(width: itemSize, height: itemSize), cornerRadius: 15)
            overlay.fillColor = SKColor(white: 0.0, alpha: 0.5)
            overlay.strokeColor = .clear
            overlay.position = CGPoint.zero
            overlay.name = "overlay_\(index)"
            frameNode.addChild(overlay)

            addChild(frameNode)

            // Buy-Button unter dem Achievement
            let buttonWidth: CGFloat = itemSize * 0.9
            let buttonHeight: CGFloat = 35
            let buyButton = SKShapeNode(rectOf: CGSize(width: buttonWidth, height: buttonHeight), cornerRadius: 8)
            buyButton.fillColor = .yellow
            buyButton.strokeColor = .orange
            buyButton.lineWidth = 2
            buyButton.position = CGPoint(x: 0, y: -itemSize/2 - 30)
            buyButton.name = "buyButton_\(index)"

            // Preis für das Achievement berechnen
            let basePrice = 100
            let priceValue = basePrice * (index + 1)
            buyButton.userData = ["price": priceValue]

            // Münz-Icon auf dem Button
            let coinTexture = SKTexture(imageNamed: "coin")
            let coinSprite = SKSpriteNode(texture: coinTexture)
            coinSprite.size = CGSize(width: 20, height: 20)
            coinSprite.position = CGPoint(x: -buttonWidth/4, y: 0)
            buyButton.addChild(coinSprite)

            // Preis-Label auf dem Button
            let priceLabel = SKLabelNode(text: "\(priceValue)")
            priceLabel.fontName = "Arial-BoldMT"
            priceLabel.fontSize = 18
            priceLabel.fontColor = .black
            priceLabel.verticalAlignmentMode = .center
            priceLabel.horizontalAlignmentMode = .left
            priceLabel.position = CGPoint(x: -buttonWidth/4 + 25, y: 0)
            buyButton.addChild(priceLabel)

            // Schriftgröße anpassen, falls Label zu breit ist
            let maxWidth = buttonWidth * 0.45
            while priceLabel.frame.width > maxWidth {
                priceLabel.fontSize *= 0.9
            }

            frameNode.addChild(buyButton)

            // Prüfen, ob das Achievement bereits gekauft wurde
            let achievementsBought = UserDefaults.standard.array(forKey: "purchasedAchievements") as? [Int] ?? []
            if achievementsBought.contains(index) {
                overlay.removeFromParent()
                buyButton.fillColor = .gray
                buyButton.removeAllChildren()
                let completedLabel = SKLabelNode(text: "Completed")
                completedLabel.fontName = "Arial-BoldMT"
                completedLabel.fontSize = 14
                completedLabel.fontColor = .black
                completedLabel.verticalAlignmentMode = .center
                completedLabel.horizontalAlignmentMode = .center
                buyButton.addChild(completedLabel)
                buyButton.name = nil
            }
        }

        // Back-Button für Rückkehr zum Hauptmenü
        let backButton = SKLabelNode(text: "⬅︎ Back")
        backButton.fontName = "Arial-BoldMT"
        backButton.fontSize = 40
        backButton.fontColor = .yellow
        backButton.position = CGPoint(x: size.width / 2, y: 60)
        backButton.name = "backButton"
        addChild(backButton)
    }
    
    /// Aktualisiert das Münz-Label jedes Frame
    override func update(_ currentTime: TimeInterval) {
        let savedCoins = UserDefaults.standard.integer(forKey: "coinCount")
        coinLabel.text = "\(savedCoins)"
    }

    /// Handhabt Touches auf Buttons
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodesAtPoint = nodes(at: location)

        for node in nodesAtPoint {
            // Zurück zum Hauptmenü
            if node.name == "backButton" {
                if let view = self.view {
                    let scene = MainMenuScene(size: view.bounds.size)
                    scene.scaleMode = .aspectFill
                    view.presentScene(scene, transition: .fade(withDuration: 0.5))
                }
            }

            // Kauf eines Achievements
            if let nodeName = node.name, nodeName.starts(with: "buyButton_") {
                if let buttonNode = node as? SKShapeNode, let price = buttonNode.userData?["price"] as? Int {
                    let currentCoins = UserDefaults.standard.integer(forKey: "coinCount")
                    if currentCoins >= price {
                        print("Kauf möglich! Coins: \(currentCoins), Preis: \(price)")

                        // Overlay entfernen
                        if let parent = buttonNode.parent,
                           let overlayNode = parent.childNode(withName: "overlay_\(nodeName.replacingOccurrences(of: "buyButton_", with: ""))") {
                            overlayNode.removeFromParent()
                        }

                        // Button als "Completed" markieren
                        buttonNode.fillColor = .gray
                        buttonNode.removeAllChildren()
                        let completedLabel = SKLabelNode(text: "Completed")
                        completedLabel.fontName = "Arial-BoldMT"
                        completedLabel.fontSize = 14
                        completedLabel.fontColor = .black
                        completedLabel.verticalAlignmentMode = .center
                        completedLabel.horizontalAlignmentMode = .center
                        buttonNode.addChild(completedLabel)
                        buttonNode.name = nil

                        // Münzen abziehen
                        UserDefaults.standard.set(currentCoins - price, forKey: "coinCount")

                        // Gekauftes Achievement speichern
                        var achievementsBought = UserDefaults.standard.array(forKey: "purchasedAchievements") as? [Int] ?? []
                        achievementsBought.append(Int(nodeName.replacingOccurrences(of: "buyButton_", with: "")) ?? 0)
                        UserDefaults.standard.set(achievementsBought, forKey: "purchasedAchievements")
                    } else {
                        print("Nicht genug Coins! Coins: \(currentCoins), Preis: \(price)")
                    }
                }
            }
        }
    }
}
