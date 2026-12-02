import Foundation
import Testing
@testable import TarotPicker

@Suite("Card search")
struct CardSearchTests {
    let deck: [Card]

    init() throws {
        deck = try CardLoader.loadBundled()
    }

    private func names(_ query: String, filter: DeckFilter = .all) -> [String] {
        CardSearch.filter(deck, by: filter, query: query).map(\.name)
    }

    // MARK: Examples from the spec

    @Test func findsTheFool() {
        #expect(names("fool") == ["The Fool"])
    }

    @Test func multiWordQueryMatchesAllWords() {
        #expect(names("ace cups") == ["Ace of Cups"])
    }

    @Test func findsTheTower() {
        #expect(names("tower") == ["The Tower"])
    }

    // MARK: Case and partial matching

    @Test(arguments: ["FOOL", "Fool", "fOoL"])
    func isCaseInsensitive(query: String) {
        #expect(names(query) == ["The Fool"])
    }

    @Test func matchesPartialWords() {
        #expect(names("tow") == ["The Tower"])
        #expect(names("hang") == ["The Hanged Man"])
        #expect(names("priest") == ["The High Priestess"])
    }

    @Test func wordOrderDoesNotMatter() {
        #expect(names("cups ace") == ["Ace of Cups"])
    }

    @Test func extraWhitespaceAndPunctuationAreIgnored() {
        #expect(names("  ace   cups  ") == ["Ace of Cups"])
        #expect(names("ace, cups!") == ["Ace of Cups"])
    }

    @Test func ignoresDiacritics() {
        #expect(names("judgément") == ["Judgement"])
    }

    @Test func partialSuitMatchesWholeSuit() {
        #expect(names("pent").count == 14)
        #expect(names("queen").count == 4)
    }

    @Test func everyWordMustMatch() {
        #expect(names("ace tower").isEmpty)
    }

    @Test func noMatchReturnsEmpty() {
        #expect(names("xyzzy").isEmpty)
    }

    // MARK: Numbers

    @Test func digitsMatchCardNumber() {
        #expect(names("2 cups") == ["Two of Cups"])
        #expect(names("16") == ["The Tower"])
        #expect(names("0") == ["The Fool"])
    }

    @Test func digitsMatchExactlyNotAsSubstring() {
        // "1" means number 1: The Magician and the four Aces, not 10–14 or 21.
        #expect(names("1") == ["The Magician", "Ace of Wands", "Ace of Cups", "Ace of Swords", "Ace of Pentacles"])
    }

    // MARK: Empty query

    @Test(arguments: ["", " ", "\t\n"])
    func emptyQueryMatchesEverything(query: String) {
        #expect(names(query).count == 78)
    }

    // MARK: Filter + search

    @Test func filterAloneKeepsDeckOrder() {
        #expect(names("", filter: .major).count == 22)
        #expect(names("", filter: .major).first == "The Fool")
        #expect(names("", filter: .swords) == deck.filter { $0.suit == .swords }.map(\.name))
    }

    @Test(arguments: [DeckFilter.wands, .cups, .swords, .pentacles])
    func eachSuitFilterHasFourteen(filter: DeckFilter) {
        #expect(names("", filter: filter).count == 14)
    }

    @Test func searchRunsWithinFilter() {
        #expect(names("ace", filter: .cups) == ["Ace of Cups"])
        #expect(names("tower", filter: .cups).isEmpty)
        #expect(names("king", filter: .major).isEmpty)
    }

    @Test func tokenizeSplitsOnNonAlphanumerics() {
        #expect(CardSearch.tokenize("Ace-of  CUPS") == ["ace", "of", "cups"])
        #expect(CardSearch.tokenize("   ").isEmpty)
    }
}

@Suite("Deck view model")
@MainActor
struct DeckViewModelTests {
    @Test func defaultsShowWholeDeck() throws {
        let vm = DeckViewModel(cards: try CardLoader.loadBundled())
        #expect(vm.filter == .all)
        #expect(vm.visibleCards.count == 78)
        #expect(!vm.hasNoResults)
    }

    @Test func filterAndSearchCombine() throws {
        let vm = DeckViewModel(cards: try CardLoader.loadBundled())
        vm.filter = .swords
        #expect(vm.visibleCards.count == 14)
        vm.searchText = "kn"
        #expect(vm.visibleCards.map(\.name) == ["Knight of Swords"])
    }

    @Test func reportsNoResults() throws {
        let vm = DeckViewModel(cards: try CardLoader.loadBundled())
        vm.searchText = "xyzzy"
        #expect(vm.hasNoResults)
    }
}
