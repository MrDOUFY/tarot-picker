import Foundation
import Observation

/// Owns the full 78-card deck plus the grid's filter and search state.
@MainActor
@Observable
final class DeckViewModel {
    private(set) var cards: [Card] = []
    private(set) var loadError: String?

    var filter: DeckFilter = .all
    var searchText = ""

    /// Cards shown in the grid, after the filter and search, in deck order.
    var visibleCards: [Card] {
        CardSearch.filter(cards, by: filter, query: searchText)
    }

    /// True when a search or filter is hiding every card.
    var hasNoResults: Bool {
        !cards.isEmpty && visibleCards.isEmpty
    }

    /// Loads from the app bundle.
    init(bundle: Bundle = .main) {
        do {
            cards = try CardLoader.loadBundled(in: bundle)
        } catch {
            loadError = "Couldn't load the deck: \(error.localizedDescription)"
        }
    }

    /// Injects cards directly (previews and tests).
    init(cards: [Card]) {
        self.cards = cards
    }
}

#if DEBUG
extension DeckViewModel {
    static var preview: DeckViewModel {
        DeckViewModel(cards: [.previewFool, .previewTower, .previewTwoOfCups, .previewQueenOfSwords])
    }
}
#endif
