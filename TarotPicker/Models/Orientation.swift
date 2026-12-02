import Foundation

/// How a drawn card landed.
enum Orientation: String, CaseIterable, Identifiable, Hashable, Sendable {
    case upright
    case reversed

    var id: String { rawValue }

    /// Text used in the UI and in the copied reading: "Upright" / "Reversed".
    var label: String {
        switch self {
        case .upright: "Upright"
        case .reversed: "Reversed"
        }
    }

    /// Degrees to rotate the card art: reversed cards are shown upside down.
    var rotationDegrees: Double {
        switch self {
        case .upright: 0
        case .reversed: 180
        }
    }

    var toggled: Orientation {
        self == .upright ? .reversed : .upright
    }
}
