import SpriteKit

/// Der HighscoreManager kümmert sich um das Laden, Speichern und Verwalten der Highscores.
/// Highscores werden in UserDefaults gespeichert und können als [HighscoreEntry] geladen werden.
/// Es werden nur die fünf besten Scores behalten.
class HighscoreManager {
    
    /// Schlüssel für UserDefaults
    private let key = "highscores"

    /// Lädt alle Highscore-Einträge aus UserDefaults und sortiert sie absteigend nach Score.
    /// - Returns: Array der HighscoreEntry, sortiert vom höchsten zum niedrigsten Score
    func loadHighscores() -> [HighscoreEntry] {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([HighscoreEntry].self, from: data) {
            return decoded.sorted { $0.score > $1.score } // Höchster Score zuerst
        }
        return []
    }

    /// Speichert ein Array von HighscoreEntry in UserDefaults
    /// - Parameter scores: Die Highscore-Einträge, die gespeichert werden sollen
    func saveHighscores(_ scores: [HighscoreEntry]) {
        if let data = try? JSONEncoder().encode(scores) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    /// Fügt einen neuen Score hinzu, sortiert die Liste und behält nur die besten fünf Scores
    /// - Parameter score: Der neue Score, der hinzugefügt werden soll
    func addScore(_ score: Int) {
        var scores = loadHighscores()
        let newEntry = HighscoreEntry(score: score, date: Date())
        scores.append(newEntry)

        // Sortieren und nur die besten 5 behalten
        scores.sort { $0.score > $1.score }
        scores = Array(scores.prefix(5))

        saveHighscores(scores)
    }

    /// Prüft, ob ein gegebener Score in die Highscore-Liste aufgenommen werden würde
    /// - Parameter score: Der zu prüfende Score
    /// - Returns: true, wenn der Score ein Highscore ist
    func isHighscore(_ score: Int) -> Bool {
        let scores = loadHighscores()
        if scores.count < 5 {
            return true
        }
        return score >= scores.last!.score
    }

    /// Prüft, ob ein gegebener Score der beste Score aller Zeiten ist
    /// - Parameter score: Der zu prüfende Score
    /// - Returns: true, wenn es der beste Score ist
    func isBestScore(_ score: Int) -> Bool {
        let scores = loadHighscores()
        guard let best = scores.first else { return true }
        return score >= best.score
    }
}
