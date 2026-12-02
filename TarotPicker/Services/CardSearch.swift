import Foundation

/// Search matching for the card grid. Pure functions, unit-tested in `CardSearchTests`.
///
/// Rules:
/// - Ignores case and diacritics. Whitespace and punctuation separate words.
/// - The query is split into words, and **every** word must match:
///   - a word made of letters matches if it appears anywhere in the card name
///     ("tow" → The Tower; "ace cups" → Ace of Cups);
///   - a word made of digits matches if it equals the card's number
///     ("2 cups" → Two of Cups; "16" → The Tower).
/// - An empty or whitespace-only query matches every card.
enum CardSearch {
    static func matches(_ card: Card, query: String) -> Bool {
        let tokens = tokenize(query)
        guard !tokens.isEmpty else { return true }
        let name = normalize(card.name)
        return tokens.allSatisfy { token in
            if let number = Int(token) {
                return card.number == number
            }
            return name.contains(token)
        }
    }

    /// Applies the filter, then the search query, keeping deck order.
    static func filter(_ cards: [Card], by filter: DeckFilter, query: String) -> [Card] {
        cards.filter { filter.includes($0) && matches($0, query: query) }
    }

    static func tokenize(_ query: String) -> [String] {
        normalize(query)
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .map(String.init)
    }

    private static func normalize(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }
}
