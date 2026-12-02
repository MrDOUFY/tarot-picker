import Foundation

/// Major or Minor Arcana.
enum Arcana: String, Codable, Hashable, Sendable {
    case major
    case minor
}

/// The four Minor Arcana suits. Major Arcana cards have no suit.
enum Suit: String, Codable, CaseIterable, Hashable, Sendable {
    case wands
    case cups
    case swords
    case pentacles

    var displayName: String { rawValue.capitalized }
}

/// One card in the 78-card deck, as stored in `cards.json`.
///
/// - `number`: 0–21 for Major Arcana; 1–14 for Minor Arcana
///   (1 = Ace, 2–10 = pips, 11 = Page, 12 = Knight, 13 = Queen, 14 = King).
/// - `imageName`: the asset catalog name. Always equal to `id` (see CLAUDE.md).
struct Card: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let arcana: Arcana
    let suit: Suit?
    let number: Int
    let imageName: String
}

extension Card {
    /// Roman numeral shown on Major Arcana placeholders ("0" for The Fool).
    var romanNumeral: String? {
        guard arcana == .major else { return nil }
        return Card.romanNumerals[safe: number]
    }

    private static let romanNumerals = [
        "0", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X",
        "XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX", "XX", "XXI",
    ]
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

#if DEBUG
extension Card {
    static let previewFool = Card(id: "major_00_fool", name: "The Fool", arcana: .major, suit: nil, number: 0, imageName: "major_00_fool")
    static let previewTower = Card(id: "major_16_tower", name: "The Tower", arcana: .major, suit: nil, number: 16, imageName: "major_16_tower")
    static let previewTwoOfCups = Card(id: "cups_02", name: "Two of Cups", arcana: .minor, suit: .cups, number: 2, imageName: "cups_02")
    static let previewQueenOfSwords = Card(id: "swords_13", name: "Queen of Swords", arcana: .minor, suit: .swords, number: 13, imageName: "swords_13")
}
#endif
