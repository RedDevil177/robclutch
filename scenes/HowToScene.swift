import SpriteKit

// Scene, die die Spielanleitung („How To Play“) anzeigt
class HowToScene: SKScene {

    // Wird aufgerufen, wenn die Scene dem View hinzugefügt wird
    override func didMove(to view: SKView) {
        // Hintergrundfarbe der Szene setzen (dunkles Braun)
        backgroundColor = SKColor(red: 0.15, green: 0.08, blue: 0.03, alpha: 1.0)

        // Titel-Label erstellen
        let titleLabel = SKLabelNode(text: "How To Play")
        titleLabel.fontName = "Arial-BoldMT"                   // fette Schrift
        titleLabel.fontSize = frame.height * 0.05             // Größe abhängig von Bildschirmhöhe
        titleLabel.fontColor = .systemYellow                  // gelbe Farbe für Titel
        titleLabel.position = CGPoint(x: frame.midX,          // horizontal zentriert
                                      y: frame.maxY - titleLabel.fontSize * 2) // oben mit etwas Abstand
        addChild(titleLabel)                                  // Label der Szene hinzufügen

        // Text für die Spielanleitung
        let instructions = """
        Our hero Rob is a passionate beer lover. Ever since he was little,
        he dreamed of growing up in a world full of breweries and barrels of beer.
        Unfortunately, fate placed a little broccoli enemy in his path – vegetables
        are his arch-nemesis!

        Help Rob fulfill his dreams and catch as much beer as possible.
        Dodge the broccoli skillfully, or the fun will be over in an instant!
        """

        // Label für die Anweisungen erstellen
        let textLabel = SKLabelNode(text: instructions)
        textLabel.fontName = "Arial-BoldMT"
        textLabel.fontSize = frame.height * 0.03              // etwas kleiner als Titel
        textLabel.fontColor = .white                          // weiße Schriftfarbe für Lesbarkeit
        textLabel.position = CGPoint(x: frame.midX, y: frame.midY) // mittig auf der Szene
        textLabel.numberOfLines = 0                           // erlaubt mehrere Zeilen
        textLabel.preferredMaxLayoutWidth = frame.width * 0.85 // max. Breite = 85% der Szene
        textLabel.horizontalAlignmentMode = .center          // zentriert horizontal
        textLabel.verticalAlignmentMode = .center            // zentriert vertikal
        addChild(textLabel)

        // Back-Button erstellen, um zurück zum Hauptmenü zu kommen
        let backButton = SKLabelNode(text: "⬅︎ Back")
        backButton.fontName = "Arial-BoldMT"
        backButton.fontSize = frame.height * 0.04             // leicht kleiner als Titel
        backButton.fontColor = .yellow                        // gelbe Farbe für Sichtbarkeit
        backButton.position = CGPoint(x: frame.midX,          // horizontal zentriert
                                      y: frame.minY + backButton.fontSize * 2.5) // unten mit etwas Abstand
        backButton.name = "backButton"                        // Name, damit man es beim Tippen erkennt
        addChild(backButton)
    }

    // Touch-Events behandeln
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }       // nur den ersten Touch berücksichtigen
        let location = touch.location(in: self)              // Position des Touches in der Szene
        let nodesAtPoint = nodes(at: location)               // alle Nodes an dieser Position

        // Prüfen, ob der Back-Button getroffen wurde
        for node in nodesAtPoint {
            if node.name == "backButton" {
                if let view = self.view {
                    // Wechsel zur MainMenuScene mit Fade-Transition
                    let scene = MainMenuScene(size: view.bounds.size)
                    scene.scaleMode = .aspectFill
                    view.presentScene(scene, transition: SKTransition.fade(withDuration: 0.5))
                }
            }
        }
    }
}
