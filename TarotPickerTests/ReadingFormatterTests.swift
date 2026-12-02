import Testing
@testable import TarotPicker

@Suite("Reading formatter")
struct ReadingFormatterTests {
    @Test func matchesSpecExample() {
        let entries = [
            DrawnCard(card: .previewTower, orientation: .reversed),
            DrawnCard(card: .previewTwoOfCups, orientation: .upright),
            DrawnCard(card: .previewFool, orientation: .upright),
        ]
        #expect(ReadingFormatter.text(for: entries) == """
        1. The Tower (Reversed)
        2. Two of Cups (Upright)
        3. The Fool (Upright)
        """)
    }

    @Test func emptyDrawIsEmptyString() {
        #expect(ReadingFormatter.text(for: []) == "")
    }

    @Test func singleCardHasNoTrailingNewline() {
        let text = ReadingFormatter.text(for: [DrawnCard(card: .previewFool)])
        #expect(text == "1. The Fool (Upright)")
        #expect(!text.hasSuffix("\n"))
    }

    @Test func numbersDoubleDigitPositions() throws {
        let deck = try CardLoader.loadBundled()
        let entries = deck.prefix(12).map { DrawnCard(card: $0) }
        let lines = ReadingFormatter.text(for: entries).split(separator: "\n")
        #expect(lines.count == 12)
        // Positions are 1-based draw order, independent of card numbers.
        #expect(lines[0] == "1. The Fool (Upright)")
        #expect(lines[9] == "10. The Hermit (Upright)")
        #expect(lines[11] == "12. Justice (Upright)")
    }

    @Test func usesCardNameVerbatim() {
        let entry = DrawnCard(card: .previewQueenOfSwords, orientation: .reversed)
        #expect(ReadingFormatter.line(position: 4, entry: entry) == "4. Queen of Swords (Reversed)")
    }
}

@Suite("Draw tray")
@MainActor
struct DrawTrayTests {
    let a = Card.previewTower
    let b = Card.previewTwoOfCups
    let c = Card.previewFool
    let d = Card.previewQueenOfSwords

    private func makeDraw() -> DrawViewModel {
        let draw = DrawViewModel()
        [a, b, c, d].forEach { draw.add($0) }
        return draw
    }

    private func order(_ draw: DrawViewModel) -> [Card] { draw.entries.map(\.card) }

    // `onMove` semantics: destination is an offset in the list *before* the move.

    @Test func moveDown() {
        let draw = makeDraw()
        draw.move(fromOffsets: [0], toOffset: 3)
        #expect(order(draw) == [b, c, a, d])
    }

    @Test func moveToEnd() {
        let draw = makeDraw()
        draw.move(fromOffsets: [0], toOffset: 4)
        #expect(order(draw) == [b, c, d, a])
    }

    @Test func moveUp() {
        let draw = makeDraw()
        draw.move(fromOffsets: [3], toOffset: 1)
        #expect(order(draw) == [a, d, b, c])
    }

    @Test func moveToStart() {
        let draw = makeDraw()
        draw.move(fromOffsets: [2], toOffset: 0)
        #expect(order(draw) == [c, a, b, d])
    }

    @Test func moveOntoItselfIsNoOp() {
        let draw = makeDraw()
        draw.move(fromOffsets: [1], toOffset: 1)
        draw.move(fromOffsets: [1], toOffset: 2)
        #expect(order(draw) == [a, b, c, d])
    }

    @Test func moveMultiple() {
        let draw = makeDraw()
        draw.move(fromOffsets: [0, 2], toOffset: 4)
        #expect(order(draw) == [b, d, a, c])
    }

    @Test func moveKeepsOrientation() {
        let draw = makeDraw()
        draw.setOrientation(.reversed, for: a)
        draw.move(fromOffsets: [0], toOffset: 4)
        #expect(draw.entry(for: a)?.orientation == .reversed)
        #expect(draw.position(of: a) == 4)
    }

    @Test func moveWithBadOffsetsIsSafe() {
        let draw = makeDraw()
        draw.move(fromOffsets: [9], toOffset: 0)
        #expect(order(draw) == [a, b, c, d])
    }

    @Test func removeAtOffsets() {
        let draw = makeDraw()
        draw.remove(atOffsets: [1, 3])
        #expect(order(draw) == [a, c])
    }

    @Test func clearEmptiesDraw() {
        let draw = makeDraw()
        draw.clear()
        #expect(draw.isEmpty)
        #expect(draw.readingText == "")
        #expect(draw.add(a), "cards can be drawn again after clearing")
    }

    @Test func readingTextReflectsEdits() {
        let draw = makeDraw()
        draw.remove(b)
        draw.toggleOrientation(for: c)
        draw.move(fromOffsets: [2], toOffset: 0)
        #expect(draw.readingText == """
        1. Queen of Swords (Upright)
        2. The Tower (Upright)
        3. The Fool (Reversed)
        """)
    }
}
