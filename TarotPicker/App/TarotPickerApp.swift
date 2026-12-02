import SwiftUI

@main
struct TarotPickerApp: App {
    @State private var deck = DeckViewModel()
    @State private var draw = DrawViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(deck)
                .environment(draw)
        }
    }
}
