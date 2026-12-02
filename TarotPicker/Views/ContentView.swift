import SwiftUI

/// Root view: search field, filter chips, the card grid, and the draw bar.
/// Tapping a card adds it to the draw (once) and opens its detail sheet;
/// tapping the draw bar opens the tray.
struct ContentView: View {
    @Environment(DeckViewModel.self) private var deck
    @Environment(DrawViewModel.self) private var draw
    @State private var presentedCard: Card?
    @State private var isShowingTray = false

    var body: some View {
        @Bindable var deck = deck

        NavigationStack {
            Group {
                if let error = deck.loadError {
                    ContentUnavailableView("Deck unavailable", systemImage: "exclamationmark.triangle", description: Text(error))
                } else if deck.hasNoResults {
                    noResults
                } else {
                    CardGridView(cards: deck.visibleCards, drawPositions: draw.positions) { card in
                        draw.add(card)
                        presentedCard = card
                    }
                }
            }
            .sheet(item: $presentedCard) { card in
                CardDetailView(card: card)
                    .environment(draw)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .top, spacing: 0) {
                FilterBar(selection: $deck.filter)
                    .background(.bar)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                DrawBar { isShowingTray = true }
            }
            .sheet(isPresented: $isShowingTray) {
                DrawTrayView()
                    .environment(draw)
            }
            .navigationTitle("Tarot Picker")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $deck.searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search cards"
            )
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            // Haptics: a light tap when a card joins the draw, a tick when the filter changes.
            .sensoryFeedback(.impact(weight: .light), trigger: draw.count) { old, new in new > old }
            .sensoryFeedback(.selection, trigger: deck.filter)
        }
    }

    @ViewBuilder
    private var noResults: some View {
        if deck.searchText.trimmingCharacters(in: .whitespaces).isEmpty {
            ContentUnavailableView("No cards", systemImage: "rectangle.stack")
        } else if deck.filter != .all {
            ContentUnavailableView {
                Label("No Results in \(deck.filter.title)", systemImage: "magnifyingglass")
            } description: {
                Text("Nothing in \(deck.filter.title) matches “\(deck.searchText)”.")
            } actions: {
                Button("Search All Cards") { deck.filter = .all }
                    .buttonStyle(.borderedProminent)
                Button("Clear Search") { deck.searchText = "" }
            }
        } else {
            ContentUnavailableView {
                Label("No Results", systemImage: "magnifyingglass")
            } description: {
                Text("No card matches “\(deck.searchText)”. Try a name like “tower”, “ace cups” or “2 swords”.")
            } actions: {
                Button("Clear Search") { deck.searchText = "" }
            }
        }
    }
}

#Preview("Grid") {
    ContentView()
        .environment(DeckViewModel.preview)
        .environment(DrawViewModel.preview)
}

#Preview("Grid – dark") {
    ContentView()
        .environment(DeckViewModel.preview)
        .environment(DrawViewModel.preview)
        .preferredColorScheme(.dark)
}

#Preview("No results") {
    let deck = DeckViewModel.preview
    deck.searchText = "zzz"
    return ContentView()
        .environment(deck)
        .environment(DrawViewModel())
}

#Preview("No results in filter") {
    let deck = DeckViewModel.preview
    deck.filter = .cups
    deck.searchText = "tower"
    return ContentView()
        .environment(deck)
        .environment(DrawViewModel())
}
