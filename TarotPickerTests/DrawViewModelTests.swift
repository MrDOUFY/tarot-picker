import Testing
@testable import TarotPicker

@Suite("Orientation")
struct OrientationTests {
    @Test func labels() {
        #expect(Orientation.upright.label == "Upright")
        #expect(Orientation.reversed.label == "Reversed")
    }

    @Test func reversedRotatesHalfTurn() {
        #expect(Orientation.upright.rotationDegrees == 0)
        #expect(Orientation.reversed.rotationDegrees == 180)
    }

    @Test func toggles() {
        #expect(Orientation.upright.toggled == .reversed)
        #expect(Orientation.reversed.toggled == .upright)
    }
}

@Suite("Draw")
@MainActor
struct DrawViewModelTests {
    let fool = Card.previewFool
    let tower = Card.previewTower
    let twoOfCups = Card.previewTwoOfCups

    @Test func startsEmpty() {
        let draw = DrawViewModel()
        #expect(draw.isEmpty)
        #expect(draw.count == 0)
        #expect(draw.position(of: fool) == nil)
    }

    @Test func addAppendsUprightInPickOrder() {
        let draw = DrawViewModel()
        #expect(draw.add(tower))
        #expect(draw.add(twoOfCups))
        #expect(draw.add(fool))
        #expect(draw.entries.map(\.card) == [tower, twoOfCups, fool])
        #expect(draw.entries.allSatisfy { $0.orientation == .upright })
    }

    @Test func addingSameCardTwiceIsIgnored() {
        let draw = DrawViewModel()
        draw.add(tower)
        draw.setOrientation(.reversed, for: tower)
        #expect(!draw.add(tower))
        #expect(draw.count == 1)
        #expect(draw.entry(for: tower)?.orientation == .reversed, "re-adding must not reset orientation")
    }

    @Test func addWithOrientation() {
        let draw = DrawViewModel()
        draw.add(tower, orientation: .reversed)
        #expect(draw.entry(for: tower)?.orientation == .reversed)
    }

    @Test func positionsAreOneBased() {
        let draw = DrawViewModel()
        draw.add(tower)
        draw.add(fool)
        #expect(draw.position(of: tower) == 1)
        #expect(draw.position(of: fool) == 2)
        #expect(draw.position(of: twoOfCups) == nil)
        #expect(draw.positions == [tower.id: 1, fool.id: 2])
    }

    @Test func toggleOrientationFlipsOnlyThatCard() {
        let draw = DrawViewModel()
        draw.add(tower)
        draw.add(fool)
        draw.toggleOrientation(for: tower)
        #expect(draw.entry(for: tower)?.orientation == .reversed)
        #expect(draw.entry(for: fool)?.orientation == .upright)
        draw.toggleOrientation(for: tower)
        #expect(draw.entry(for: tower)?.orientation == .upright)
    }

    @Test func orientationChangesIgnoreCardsNotInDraw() {
        let draw = DrawViewModel()
        draw.toggleOrientation(for: tower)
        draw.setOrientation(.reversed, for: tower)
        #expect(draw.isEmpty)
    }

    @Test func removeRenumbersLaterCards() {
        let draw = DrawViewModel()
        draw.add(tower)
        draw.add(twoOfCups)
        draw.add(fool)
        draw.remove(twoOfCups)
        #expect(draw.entries.map(\.card) == [tower, fool])
        #expect(draw.position(of: fool) == 2)
        #expect(!draw.contains(twoOfCups))
    }

    @Test func removedCardCanBeAddedAgainAtTheEnd() {
        let draw = DrawViewModel()
        draw.add(tower)
        draw.add(fool)
        draw.remove(tower)
        #expect(draw.add(tower))
        #expect(draw.entries.map(\.card) == [fool, tower])
    }
}
