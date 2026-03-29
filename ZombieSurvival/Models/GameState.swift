import Foundation

/// Singleton that persists data across scenes (wave number, metal, score).
class GameState {
    static let shared = GameState()
    private init() {}

    var wave: Int = 1
    var metal: Int = 50
    var score: Int = 0

    var highScore: Int {
        get { UserDefaults.standard.integer(forKey: "highScore") }
        set { UserDefaults.standard.set(newValue, forKey: "highScore") }
    }

    func reset() {
        wave = 1
        metal = 50
        score = 0
    }

    @discardableResult
    func spendMetal(_ amount: Int) -> Bool {
        guard metal >= amount else { return false }
        metal -= amount
        return true
    }

    func earnMetal(_ amount: Int) {
        metal += amount
    }

    func addScore(_ points: Int) {
        score += points
        if score > highScore { highScore = score }
    }
}
