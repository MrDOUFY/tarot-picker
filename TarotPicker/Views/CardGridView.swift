import SwiftUI

/// Adaptive grid of card tiles, in the order given.
struct CardGridView: View {
    let cards: [Card]
    /// 1-based draw position for cards already in the draw.
    var drawPositions: [Card.ID: Int] = [:]
    var onSelect: (Card) -> Void = { _ in }

    private let columns = [GridItem(.adaptive(minimum: 96, maximum: 160), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(cards) { card in
                    Button {
                        onSelect(card)
                    } label: {
                        CardTileView(card: card, drawPosition: drawPositions[card.id])
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

/// One grid cell. The text placeholder already shows the name, so the caption
/// appears only under real artwork. Drawn cards get a numbered badge.
struct CardTileView: View {
    let card: Card
    var drawPosition: Int?

    var body: some View {
        VStack(spacing: 4) {
            CardImageView(card: card)
                .overlay(alignment: .topTrailing) {
                    if let drawPosition {
                        Text("\(drawPosition)")
                            .font(.caption.weight(.bold).monospacedDigit())
                            .foregroundStyle(.white)
                            .frame(minWidth: 24, minHeight: 24)
                            .background(Circle().fill(Color.accentColor))
                            .padding(4)
                    }
                }
                .opacity(drawPosition == nil ? 1 : 0.75)
            if CardImageView.hasArtwork(for: card) {
                Text(card.name)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(card.name)
        .accessibilityValue(drawPosition.map { "In draw, position \($0)" } ?? "")
        .accessibilityHint(drawPosition == nil ? "Adds to the draw" : "Shows this card")
    }
}

#Preview {
    CardGridView(
        cards: [.previewFool, .previewTower, .previewTwoOfCups, .previewQueenOfSwords],
        drawPositions: [Card.previewTower.id: 1, Card.previewTwoOfCups.id: 2]
    )
}

#Preview("Dark") {
    CardGridView(
        cards: [.previewFool, .previewTower, .previewTwoOfCups, .previewQueenOfSwords],
        drawPositions: [Card.previewFool.id: 3]
    )
    .preferredColorScheme(.dark)
}
