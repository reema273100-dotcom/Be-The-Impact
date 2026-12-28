import Foundation

/// The app teaches one kata, Heian Shodan, one move at a time.
enum Kata {
    static let name = "Heian Shodan"
    static let moves = 21
    static let stances = (1...4).map(Stance.init)
}

struct Stance: Identifiable, Hashable {
    let number: Int
    var id: Int { number }

    var name: String {
        switch number {
        case 1: return "Gedan-barai"
        case 2: return "Chudan Oi-zuki"
        case 3: return "Age-uke"
        case 4: return "Shuto-uke"
        default: return "Move \(number)"
        }
    }

    var subtitle: String {
        switch number {
        case 1: return "Left & Right • Zenkutsu-dachi"
        case 2: return "Chest-level • Zenkutsu-dachi"
        case 3: return "Elbow bent 90° • Zenkutsu-dachi"
        case 4: return "Elbow bent 90° • Kokutsu-dachi"
        default: return ""
        }
    }
}
