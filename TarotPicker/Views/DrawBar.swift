import SwiftUI

/// Bar pinned under the grid: a summary of the current draw that opens the
/// tray, plus a quick Copy button. Shows a hint while the draw is empty.
struct DrawBar: View {
    var onOpenTray: () -> Void

    @Environment(DrawViewModel.self) private var draw

    var body: some View {
        HStack(spacing: 12) {
            if draw.isEmpty {
                Label("Tap a card to start your draw", systemImage: "hand.tap")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10)
            } else {
                Button(action: onOpenTray) {
                    HStack(spacing: 12) {
                        thumbnails
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Current Draw")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text(draw.count == 1 ? "1 card" : "\(draw.count) cards")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Image(systemName: "chevron.up")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Current draw, \(draw.count) cards")
                .accessibilityHint("Opens the draw to reorder, flip or remove cards")

                CopyReadingButton()
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
    }

    /// The last three cards drawn, fanned slightly.
    private var thumbnails: some View {
        let recent = Array(draw.entries.suffix(3))
        return ZStack(alignment: .leading) {
            ForEach(Array(recent.enumerated()), id: \.element.id) { index, entry in
                OrientedCardView(card: entry.card, orientation: entry.orientation)
                    .frame(height: 44)
                    .offset(x: CGFloat(index) * 10)
                    .shadow(color: .black.opacity(0.15), radius: 1, x: 1)
            }
        }
        .frame(width: 26 + CGFloat(max(recent.count - 1, 0)) * 10, height: 44, alignment: .leading)
    }
}

#Preview("With cards") {
    VStack {
        Spacer()
        DrawBar(onOpenTray: {})
    }
    .environment(DrawViewModel.preview)
}

#Preview("Empty") {
    VStack {
        Spacer()
        DrawBar(onOpenTray: {})
    }
    .environment(DrawViewModel())
}

#Preview("Dark") {
    VStack {
        Spacer()
        DrawBar(onOpenTray: {})
    }
    .environment(DrawViewModel.preview)
    .preferredColorScheme(.dark)
}
