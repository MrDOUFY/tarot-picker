import SwiftUI
import UIKit

/// Shows a card's artwork from the asset catalog, or a text placeholder
/// when no image has been added for `card.imageName` yet.
struct CardImageView: View {
    /// Standard tarot proportions (≈ 2.75" × 4.75").
    static let aspectRatio: CGFloat = 2.75 / 4.75

    let card: Card

    /// True when the user has added art for this card to the asset catalog.
    static func hasArtwork(for card: Card) -> Bool {
        UIImage(named: card.imageName) != nil
    }

    var body: some View {
        Group {
            if let image = UIImage(named: card.imageName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                CardPlaceholderView(card: card)
            }
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(card.name)
    }
}

/// Text-based stand-in for missing artwork.
struct CardPlaceholderView: View {
    let card: Card

    var body: some View {
        ZStack {
            // Solid base so cards stand out against the background in dark mode.
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(.secondarySystemBackground))
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(tint.opacity(0.15))
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(tint.opacity(0.6), lineWidth: 1.5)
                .padding(3)

            // GeometryReader makes the placeholder take exactly the size it is offered,
            // so it never grows past its frame (draw bar and tray thumbnails).
            GeometryReader { proxy in
                if proxy.size.width < Self.compactWidth {
                    Image(systemName: symbolName)
                        .font(.system(size: proxy.size.width * 0.4))
                        .foregroundStyle(tint)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                } else {
                    fullContent
                        .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
        }
    }

    /// Below this width only the suit symbol is shown; the name wouldn't fit.
    static let compactWidth: CGFloat = 70

    private var fullContent: some View {
        VStack(spacing: 6) {
            if let numeral = card.romanNumeral {
                Text(numeral)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
            }
            Spacer(minLength: 0)
            Image(systemName: symbolName)
                .font(.title2)
                .foregroundStyle(tint)
            Text(card.name)
                .font(.caption.weight(.medium))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .foregroundStyle(.primary)
            Spacer(minLength: 0)
        }
        .padding(8)
    }

    private var tint: Color {
        switch card.suit {
        case .none: .purple
        case .wands: .orange
        case .cups: .blue
        case .swords: .teal
        case .pentacles: .green
        }
    }

    private var symbolName: String {
        switch card.suit {
        case .none: "sparkles"
        case .wands: "flame.fill"
        case .cups: "drop.fill"
        case .swords: "wind"
        case .pentacles: "star.circle.fill"
        }
    }
}

#Preview("Placeholders") {
    HStack {
        CardImageView(card: .previewFool)
        CardImageView(card: .previewTwoOfCups)
        CardImageView(card: .previewQueenOfSwords)
    }
    .frame(height: 180)
    .padding()
}

#Preview("Placeholder – dark") {
    CardImageView(card: .previewTower)
        .frame(height: 300)
        .padding()
        .preferredColorScheme(.dark)
}
