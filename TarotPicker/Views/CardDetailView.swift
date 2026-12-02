import SwiftUI

/// Sheet shown after tapping a card: the card large, its draw position,
/// and an Upright / Reversed toggle. Tapping the card also flips it.
struct CardDetailView: View {
    let card: Card

    @Environment(DrawViewModel.self) private var draw
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                OrientedCardView(card: card, orientation: orientation.wrappedValue)
                    .frame(maxWidth: 320)
                    .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
                    .contentShape(Rectangle())
                    .onTapGesture { draw.toggleOrientation(for: card) }
                    .accessibilityAddTraits(.isButton)
                    .accessibilityHint("Flips the card")
                    .frame(maxHeight: .infinity)

                VStack(spacing: 4) {
                    Text(card.name)
                        .font(.title2.weight(.semibold))
                    if let position = draw.position(of: card) {
                        Text("Card \(position) in this draw")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Picker("Orientation", selection: orientation) {
                    ForEach(Orientation.allCases) { option in
                        Text(option.label).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 320)

                Button("Remove from Draw", role: .destructive) {
                    draw.remove(card)
                    dismiss()
                }
                .font(.subheadline)
            }
            .padding()
            .sensoryFeedback(.impact(flexibility: .soft), trigger: orientation.wrappedValue)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var orientation: Binding<Orientation> {
        Binding(
            get: { draw.entry(for: card)?.orientation ?? .upright },
            set: { draw.setOrientation($0, for: card) }
        )
    }
}

#Preview("Upright") {
    CardDetailView(card: .previewTwoOfCups)
        .environment(DrawViewModel.preview)
}

#Preview("Reversed – dark") {
    CardDetailView(card: .previewTower)
        .environment(DrawViewModel.preview)
        .preferredColorScheme(.dark)
}
