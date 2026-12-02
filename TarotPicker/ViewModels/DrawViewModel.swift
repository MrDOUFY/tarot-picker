import Foundation
import Observation

/// The current draw: cards in the order picked, each with an orientation.
/// UI-free so it can be unit-tested; the views handle the clipboard.
@MainActor
@Observable
final class DrawViewModel {
    private(set) var entries: [DrawnCard]

    init(entries: [DrawnCard] = []) {
        self.entries = entries
    }

    var isEmpty: Bool { entries.isEmpty }
    var count: Int { entries.count }

    /// 1-based draw position for each card in the draw, keyed by card id.
    var positions: [Card.ID: Int] {
        Dictionary(uniqueKeysWithValues: entries.enumerated().map { ($1.id, $0 + 1) })
    }

    func contains(_ card: Card) -> Bool {
        entries.contains { $0.id == card.id }
    }

    func entry(for card: Card) -> DrawnCard? {
        entries.first { $0.id == card.id }
    }

    /// 1-based position of the card in the draw, or nil if not drawn.
    func position(of card: Card) -> Int? {
        entries.firstIndex { $0.id == card.id }.map { $0 + 1 }
    }

    /// Appends the card to the end of the draw.
    /// - Returns: false (and changes nothing) if the card is already in the draw.
    @discardableResult
    func add(_ card: Card, orientation: Orientation = .upright) -> Bool {
        guard !contains(card) else { return false }
        entries.append(DrawnCard(card: card, orientation: orientation))
        return true
    }

    func setOrientation(_ orientation: Orientation, for card: Card) {
        guard let index = entries.firstIndex(where: { $0.id == card.id }) else { return }
        entries[index].orientation = orientation
    }

    func toggleOrientation(for card: Card) {
        guard let current = entry(for: card)?.orientation else { return }
        setOrientation(current.toggled, for: card)
    }

    func remove(_ card: Card) {
        entries.removeAll { $0.id == card.id }
    }

    /// Removes the entries at the given offsets (List `onDelete`).
    func remove(atOffsets offsets: IndexSet) {
        entries = entries.enumerated()
            .filter { !offsets.contains($0.offset) }
            .map(\.element)
    }

    /// Reorders entries with the same meaning as SwiftUI's `onMove`:
    /// `destination` is an offset in the array *before* the move.
    func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        let moving = source.sorted().compactMap { entries.indices.contains($0) ? entries[$0] : nil }
        guard !moving.isEmpty else { return }
        var remaining = entries.enumerated()
            .filter { !source.contains($0.offset) }
            .map(\.element)
        let removedBefore = source.filter { $0 < destination }.count
        let insertAt = min(max(destination - removedBefore, 0), remaining.count)
        remaining.insert(contentsOf: moving, at: insertAt)
        entries = remaining
    }

    /// Empties the draw.
    func clear() {
        entries.removeAll()
    }

    /// The numbered plain-text reading for the clipboard.
    var readingText: String {
        ReadingFormatter.text(for: entries)
    }
}

#if DEBUG
extension DrawViewModel {
    static var preview: DrawViewModel {
        DrawViewModel(entries: [
            DrawnCard(card: .previewTower, orientation: .reversed),
            DrawnCard(card: .previewTwoOfCups),
            DrawnCard(card: .previewFool),
        ])
    }
}
#endif
