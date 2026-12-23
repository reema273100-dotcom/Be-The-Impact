import Foundation

/// The app teaches one kata, Heian Shodan, one stance at a time.
enum Kata {
    static let name = "Heian Shodan"
    static let moves = 21
    static let stances = (1...6).map(Stance.init)
}

struct Stance: Identifiable, Hashable {
    let number: Int
    var id: Int { number }

    // TODO: replace with the real stance names when the team has them.
    var name: String { "Stance \(number)" }
}
