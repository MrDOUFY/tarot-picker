import SwiftUI

/// Card art turned to match its orientation: reversed cards are rotated 180°.
struct OrientedCardView: View {
    let card: Card
    let orientation: Orientation

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        CardImageView(card: card)
            .rotationEffect(.degrees(orientation.rotationDegrees))
            .animation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.2), value: orientation)
            .accessibilityLabel("\(card.name), \(orientation.label)")
    }
}

#Preview {
    HStack(spacing: 16) {
        OrientedCardView(card: .previewTower, orientation: .upright)
        OrientedCardView(card: .previewTower, orientation: .reversed)
    }
    .frame(height: 220)
    .padding()
}
