import Foundation
import Testing
@testable import TarotPicker

@Suite("Bundled deck")
struct CardDeckTests {
    let cards: [Card]

    init() throws {
        cards = try CardLoader.loadBundled()
    }

    @Test func hasSeventyEightCards() {
        #expect(cards.count == 78)
    }

    @Test func hasTwentyTwoMajorArcana() {
        let majors = cards.filter { $0.arcana == .major }
        #expect(majors.count == 22)
        #expect(majors.allSatisfy { $0.suit == nil })
        #expect(majors.map(\.number) == Array(0...21))
    }

    @Test(arguments: Suit.allCases)
    func eachSuitHasFourteenCards(suit: Suit) {
        let suited = cards.filter { $0.suit == suit }
        #expect(suited.count == 14)
        #expect(suited.allSatisfy { $0.arcana == .minor })
        #expect(suited.map(\.number) == Array(1...14))
    }

    @Test func idsAreUnique() {
        #expect(Set(cards.map(\.id)).count == cards.count)
    }

    @Test func imageNameMatchesId() {
        #expect(cards.allSatisfy { $0.imageName == $0.id })
    }

    @Test func idsFollowNamingConvention() throws {
        let major = try Regex(#"^major_\d{2}_[a-z_]+$"#)
        let minor = try Regex(#"^(wands|cups|swords|pentacles)_\d{2}$"#)
        for card in cards {
            switch card.arcana {
            case .major: #expect(card.id.wholeMatch(of: major) != nil, "\(card.id)")
            case .minor: #expect(card.id.wholeMatch(of: minor) != nil, "\(card.id)")
            }
        }
    }

    @Test func spotCheckNames() {
        let byId = Dictionary(uniqueKeysWithValues: cards.map { ($0.id, $0.name) })
        #expect(byId["major_00_fool"] == "The Fool")
        #expect(byId["major_16_tower"] == "The Tower")
        #expect(byId["cups_01"] == "Ace of Cups")
        #expect(byId["cups_02"] == "Two of Cups")
        #expect(byId["pentacles_14"] == "King of Pentacles")
    }

    @Test func decodingRejectsUnknownArcana() {
        let json = #"[{"id":"x","name":"X","arcana":"mega","suit":null,"number":0,"imageName":"x"}]"#
        #expect(throws: DecodingError.self) {
            try CardLoader.load(from: Data(json.utf8))
        }
    }
}
