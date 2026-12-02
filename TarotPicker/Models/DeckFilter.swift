import Foundation

/// The grid's filter chips: everything, the Major Arcana, or one suit.
enum DeckFilter: String, CaseIterable, Identifiable, Hashable, Sendable {
    case all
    case major
    case wands
    case cups
    case swords
    case pentacles

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .major: "Major"
        case .wands: "Wands"
        case .cups: "Cups"
        case .swords: "Swords"
        case .pentacles: "Pentacles"
        }
    }

    func includes(_ card: Card) -> Bool {
        switch self {
        case .all: true
        case .major: card.arcana == .major
        case .wands: card.suit == .wands
        case .cups: card.suit == .cups
        case .swords: card.suit == .swords
        case .pentacles: card.suit == .pentacles
        }
    }
}
