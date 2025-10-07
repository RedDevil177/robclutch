import SpriteKit

// Scene, die die Highscores anzeigt
class HighscoreScene: SKScene {

    // Wird aufgerufen, wenn die Scene dem View hinzugefügt wird
    override func didMove(to view: SKView) {
        // Hintergrundfarbe der Szene setzen (dunkles Pastell-Orange/Braun)
        backgroundColor = SKColor(red: 0.2, green: 0.1, blue: 0.05, alpha: 1.0)

        // Basisgrößen für Schrift und Abstände berechnen
        let titleFontSize = frame.height * 0.06      // Größe des Titels
        let topScoreFont = frame.height * 0.045     // Schriftgröße für den ersten Platz
        let normalScoreFont = frame.height * 0.038  // Schriftgröße für die Plätze 2-5
        let spacing = frame.height * 0.06           // vertikaler Abstand zwischen Highscore-Zeilen

        // Titel-Label erstellen
        let titleLabel = SKLabelNode(text: "🏆 Highscores 🏆")
        titleLabel.fontName = "Arial-BoldMT"                   // fette Schrift
        titleLabel.fontSize = titleFontSize
        titleLabel.fontColor = .yellow                        // gelbe Farbe für den Titel
        titleLabel.position = CGPoint(x: frame.midX,          // horizontal zentriert
                                      y: frame.maxY - titleFontSize * 1.8) // leicht vom oberen Rand entfernt
        addChild(titleLabel)                                  // Label der Szene hinzufügen

        // Überprüfen, ob der Text zu breit ist und ggf. skalieren
        fitLabelToWidth(label: titleLabel, maxWidth: frame.width * 0.9)

        // Highscores laden
        let manager = HighscoreManager()
        let scores = manager.loadHighscores()               // Array aus HighscoreEntry-Strukturen

        // DateFormatter für das Anzeigen des Datums in Kurzform
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short

        // Startposition der Liste: etwas weiter oben, damit die Top-Scores sichtbar sind
        let listStartY = frame.maxY - titleFontSize * 3

        // Durch die Top 5 Highscores iterieren
        for (index, entry) in scores.prefix(5).enumerated() {
            // Farbe je nach Platz anpassen
            var color: SKColor = .white
            switch index {
            case 0: color = .systemYellow    // 1. Platz in Gelb
            case 1: color = .systemGray      // 2. Platz in Grau
            case 2: color = .systemOrange    // 3. Platz in Orange
            default: break                   // restliche Plätze bleiben weiß
            }

            // Wenn 1. Platz, Krone anzeigen, sonst Platznummer
            let rankText = index == 0 ? "👑" : "\(index+1)."
            let fontSize = index == 0 ? topScoreFont : normalScoreFont
            let text = "\(rankText) \(entry.score) Punkte - \(dateFormatter.string(from: entry.date))"

            // Label für jeden Highscore-Eintrag erstellen
            let label = SKLabelNode(text: text)
            label.fontName = "Arial-BoldMT"
            label.fontSize = fontSize
            label.fontColor = color
            label.position = CGPoint(x: -frame.width,              // Start links außerhalb des Bildschirms für Animation
                                     y: listStartY - CGFloat(index) * spacing) // vertikal nach Reihen sortieren
            label.alpha = 0                                       // Start unsichtbar
            addChild(label)

            // Label auf maximale Breite anpassen, falls es zu breit ist
            fitLabelToWidth(label: label, maxWidth: frame.width * 0.9)

            // Animation: Label fährt von links herein und blendet ein
            let delay = SKAction.wait(forDuration: Double(index) * 0.2) // kleine Verzögerung pro Zeile
            let moveIn = SKAction.move(to: CGPoint(x: frame.midX,        // Endposition horizontal zentriert
                                                   y: listStartY - CGFloat(index) * spacing),
                                       duration: 0.6)                   // Animationsdauer
            moveIn.timingMode = .easeOut                                // sanftes Einblenden
            let fadeIn = SKAction.fadeIn(withDuration: 0.6)
            label.run(SKAction.sequence([delay, SKAction.group([moveIn, fadeIn])]))
        }

        // Back-Button erstellen
        let backButton = SKLabelNode(text: "⬅︎ Back")
        backButton.fontName = "Arial-BoldMT"
        backButton.fontSize = frame.height * 0.04
        backButton.fontColor = .yellow
        backButton.position = CGPoint(x: frame.midX,
                                      y: frame.minY + backButton.fontSize * 2.5) // unten etwas Abstand
        backButton.name = "backButton" // Name zum Erkennen beim Tippen
        addChild(backButton)

        // Auch hier die Breite anpassen, falls Text zu breit ist
        fitLabelToWidth(label: backButton, maxWidth: frame.width * 0.9)
    }

    // Funktion, die ein Label automatisch verkleinert, falls es zu breit ist
    private func fitLabelToWidth(label: SKLabelNode, maxWidth: CGFloat) {
        while label.frame.width > maxWidth {
            label.fontSize *= 0.9
        }
    }

    // Touch-Events behandeln
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)         // Touch-Koordinaten
        let nodesAtPoint = nodes(at: location)          // Alle Nodes an der Position

        // Prüfen, ob der Back-Button getroffen wurde
        for node in nodesAtPoint {
            if node.name == "backButton" {
                if let view = self.view {
                    // Zurück zum Main Menu wechseln
                    let scene = MainMenuScene(size: view.bounds.size)
                    scene.scaleMode = .aspectFill
                    view.presentScene(scene, transition: .fade(withDuration: 0.5))
                }
            }
        }
    }
}
