import Foundation

/// The app teaches one kata, Heian Shodan, one move at a time.
enum Kata {
    static let name = "Heian Shodan"
    static let moves = 21
    static let stances = (1...3).map(Stance.init)
}

struct Stance: Identifiable, Hashable {
    let number: Int
    var id: Int { number }

    var name: String {
        switch number {
        case 1: return "Gedan-barai"
        case 2: return "Chudan Oi-zuki"
        case 3: return "Age-uke"
        default: return "Move \(number)"
        }
    }

    /// What the move is, in plain words. A karate coach should check these.
    var plainName: String {
        switch number {
        case 1: return "Downward block"
        case 2: return "Lunge punch"
        case 3: return "Rising block"
        default: return ""
        }
    }

    /// The move to practise after this one, or nil after the last.
    var next: Stance? { Kata.stances.first { $0.number == number + 1 } }
}
