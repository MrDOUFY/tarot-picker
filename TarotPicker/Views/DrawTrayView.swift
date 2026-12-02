import SwiftUI

/// The current draw as a flat list in pick order.
/// Drag to reorder (long-press, or Edit), swipe to remove, tap the orientation
/// pill to flip a card. Copy and Clear (with confirmation) sit at the bottom.
struct DrawTrayView: View {
    @Environment(DrawViewModel.self) private var draw
    @Environment(\.dismiss) private var dismiss
    @State private var isConfirmingClear = false
    @State private var clearCount = 0

    var body: some View {
        NavigationStack {
            Group {
                if draw.isEmpty {
                    ContentUnavailableView(
                        "No Cards Drawn",
                        systemImage: "rectangle.on.rectangle.slash",
                        description: Text("Tap cards in the grid to add them here in the order you drew them.")
                    )
                } else {
                    list
                }
            }
            .navigationTitle("Current Draw")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if !draw.isEmpty { EditButton() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !draw.isEmpty { footer }
            }
            .confirmationDialog(
                draw.count == 1 ? "Clear the card from this draw?" : "Clear all \(draw.count) cards from this draw?",
                isPresented: $isConfirmingClear,
                titleVisibility: .visible
            ) {
                Button("Clear Draw", role: .destructive) {
                    draw.clear()
                    clearCount += 1
                    dismiss() // back to the grid, ready for the next draw
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This can't be undone.")
            }
            // Fires only on a flip: same cards, different orientation (not on reorder or remove).
            .sensoryFeedback(.impact(flexibility: .soft), trigger: orientationsByID) { old, new in
                Set(old.keys) == Set(new.keys) && old != new
            }
            .sensoryFeedback(.warning, trigger: clearCount)
        }
    }

    private var orientationsByID: [Card.ID: Orientation] {
        Dictionary(uniqueKeysWithValues: draw.entries.map { ($0.id, $0.orientation) })
    }

    private var list: some View {
        List {
            ForEach(Array(draw.entries.enumerated()), id: \.element.id) { index, entry in
                DrawRow(position: index + 1, entry: entry) {
                    draw.toggleOrientation(for: entry.card)
                }
                .swipeActions(edge: .trailing) {
                    Button("Remove", systemImage: "trash", role: .destructive) {
                        draw.remove(entry.card)
                    }
                }
                .swipeActions(edge: .leading) {
                    Button("Flip", systemImage: "arrow.up.arrow.down") {
                        draw.toggleOrientation(for: entry.card)
                    }
                    .tint(.accentColor)
                }
            }
            .onMove { draw.move(fromOffsets: $0, toOffset: $1) }
            .onDelete { draw.remove(atOffsets: $0) }
        }
        .listStyle(.insetGrouped)
    }

    private var footer: some View {
        VStack(spacing: 10) {
            CopyReadingButton(fullWidth: true)
            Button("Clear Draw", role: .destructive) { isConfirmingClear = true }
                .font(.subheadline)
        }
        .padding()
        .background(.bar)
    }
}

/// One tray row: position, thumbnail, name, and an orientation pill that flips the card.
private struct DrawRow: View {
    let position: Int
    let entry: DrawnCard
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text("\(position).")
                .font(.headline.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(minWidth: 28, alignment: .trailing)

            OrientedCardView(card: entry.card, orientation: entry.orientation)
                .frame(height: 64)

            Text(entry.card.name)
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onToggle) {
                Label(entry.orientation.label, systemImage: "arrow.up.arrow.down")
                    .font(.caption.weight(.semibold))
                    .labelStyle(.titleAndIcon)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .tint(entry.orientation == .reversed ? .accentColor : .secondary)
            .accessibilityLabel("\(entry.card.name), \(entry.orientation.label)")
            .accessibilityHint("Flips the card")
        }
    }
}

#Preview("Draw") {
    DrawTrayView()
        .environment(DrawViewModel.preview)
}

#Preview("Empty – dark") {
    DrawTrayView()
        .environment(DrawViewModel())
        .preferredColorScheme(.dark)
}
