import Foundation

/// A card in the current draw. A physical deck can't yield the same card twice,
/// so a draw holds each card at most once and the entry's id is the card's id.
struct DrawnCard: Identifiable, Hashable, Sendable {
    let card: Card
    var orientation: Orientation

    var id: Card.ID { card.id }

    init(card: Card, orientation: Orientation = .upright) {
        self.card = card
        self.orientation = orientation
    }
}
