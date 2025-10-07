import SpriteKit

/// Eine HighscoreEntry-Struktur speichert einen einzelnen Highscore-Eintrag.
/// Sie enthält die Punktzahl (`score`) und das Datum (`date`), an dem der Score erzielt wurde.
/// Die Struktur conformt zu `Codable`, damit sie einfach in UserDefaults oder Dateien gespeichert und geladen werden kann.
struct HighscoreEntry: Codable {
    /// Die Punktzahl des Spielers
    let score: Int
    
    /// Das Datum, an dem die Punktzahl erreicht wurde
    let date: Date
}
