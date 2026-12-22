import Foundation

struct Kata: Identifiable, Hashable {
    let id: String
    let name: String
    let moves: Int
    let minutes: Int

    static let all = [
        Kata(id: "heian-shodan", name: "Heian Shodan", moves: 21, minutes: 4),
        Kata(id: "heian-nidan", name: "Heian Nidan", moves: 26, minutes: 5),
        Kata(id: "heian-sandan", name: "Heian Sandan", moves: 20, minutes: 4),
    ]

    static func with(id: String) -> Kata {
        all.first { $0.id == id } ?? all[0]
    }
}
