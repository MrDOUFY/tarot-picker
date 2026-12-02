import Foundation

/// Loads the deck from the bundled `cards.json`.
enum CardLoader {
    enum LoadError: Error, Equatable {
        case fileMissing
    }

    static let resourceName = "cards"

    /// Decodes cards from raw JSON. The JSON order is the canonical deck order.
    static func load(from data: Data) throws -> [Card] {
        try JSONDecoder().decode([Card].self, from: data)
    }

    /// Loads `cards.json` from the given bundle (the app bundle by default).
    static func loadBundled(in bundle: Bundle = .main) throws -> [Card] {
        guard let url = bundle.url(forResource: resourceName, withExtension: "json") else {
            throw LoadError.fileMissing
        }
        return try load(from: Data(contentsOf: url))
    }
}
