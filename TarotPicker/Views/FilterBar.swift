import SwiftUI

/// Horizontally scrolling chips: All / Major / Wands / Cups / Swords / Pentacles.
struct FilterBar: View {
    @Binding var selection: DeckFilter

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(DeckFilter.allCases) { filter in
                    FilterChip(title: filter.title, isSelected: filter == selection) {
                        selection = filter
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        // A horizontal ScrollView draws into the side safe areas. The wrapper keeps
        // the safe-area frame, so clipping it keeps chips out from under the status
        // icons and camera on screens with side insets (iPhone Duo outer screen).
        .containerRelativeFrame(.horizontal)
        .clipped()
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Filter")
    }
}

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .background(
                    Capsule().fill(isSelected ? Color.accentColor : Color(.secondarySystemFill))
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var selection: DeckFilter = .cups
    FilterBar(selection: $selection)
}

#Preview("Dark") {
    @Previewable @State var selection: DeckFilter = .major
    FilterBar(selection: $selection)
        .preferredColorScheme(.dark)
}
