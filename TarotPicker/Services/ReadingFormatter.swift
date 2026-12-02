import Foundation

/// Builds the plain text copied to the clipboard for pasting into Claude Chat.
/// Unit-tested in `ReadingFormatterTests`.
///
/// One line per card, numbered from 1 in draw order, joined with "\n",
/// with no trailing newline:
///
///     1. The Tower (Reversed)
///     2. Two of Cups (Upright)
///     3. The Fool (Upright)
///
/// An empty draw gives an empty string.
enum ReadingFormatter {
    static func text(for entries: [DrawnCard]) -> String {
        entries.enumerated()
            .map { index, entry in line(position: index + 1, entry: entry) }
            .joined(separator: "\n")
    }

    static func line(position: Int, entry: DrawnCard) -> String {
        "\(position). \(entry.card.name) (\(entry.orientation.label))"
    }
}
