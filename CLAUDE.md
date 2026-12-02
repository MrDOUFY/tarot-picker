# CLAUDE.md

Guidance for working on Tarot Picker. Read README.md for the user-facing overview.

## What the app is

You draw cards from a physical deck, record them here in order with
upright/reversed orientation, then copy a numbered plain-text list to paste
into Claude Chat. **Out of scope for v1:** accounts, backend, Claude API calls,
history, spread templates or positions, card meanings.

## Build and test

- Xcode 16+, iOS 17.0 deployment target, Swift 5 language mode.
- The project uses `PBXFileSystemSynchronizedRootGroup`, so files under
  `TarotPicker/` and `TarotPickerTests/` join their target automatically.
  Don't add file references to `project.pbxproj` by hand.
- Tests use **Swift Testing** (`import Testing`, `@Test`, `#expect`), not XCTest.
- CLI: `xcodebuild test -project TarotPicker.xcodeproj -scheme TarotPicker -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -derivedDataPath build/DerivedData`
  (`build/` is git-ignored). Verified with Xcode 27.2 / iOS 27.2 simulator.

## Architecture (MVVM)

```
TarotPicker/
  App/          TarotPickerApp: creates view models and injects them with .environment
  Models/       Plain value types (Card, Arcana, Suit, DeckFilter, Orientation, DrawnCard).
                No SwiftUI or UIKit imports.
  Services/     Stateless logic, pure functions, unit-tested: CardLoader (JSON decoding),
                CardSearch (search matching), ReadingFormatter (copy text).
  ViewModels/   @Observable @MainActor classes holding UI state. DeckViewModel owns
                the deck, `filter`, `searchText` and the derived `visibleCards`.
                DrawViewModel owns the current draw (`entries`, in pick order) and
                its edits: add, flip, remove, move, clear, `readingText`.
  Views/        SwiftUI views. Read state from view models; no business logic.
                ContentView (search + FilterBar + CardGridView, presents CardDetailView),
                CardImageView (art or placeholder), OrientedCardView (rotates reversed cards),
                DrawBar (pinned under the grid) → DrawTrayView (sheet), CopyReadingButton.
  Resources/    cards.json (the deck, in canonical order)
  Assets.xcassets/Cards/   one <id>.imageset per card
TarotPickerTests/
scripts/import_card_images.py
```

Conventions:
- Use `@Observable` (Observation framework), not `ObservableObject`/`@Published`.
  Inject with `.environment(vm)` and read with `@Environment(Type.self)`.
- Keep logic that can be tested (search, formatting, draw mutations) out of views,
  in `Services/` or view model methods, and cover it in tests.
- Every view gets a `#Preview`. Preview fixtures live in `#if DEBUG` extensions
  (`Card.previewFool`, `DeckViewModel.preview`) so previews never depend on the bundle.
- Use system colors and semantic styles so dark mode works without special cases.
- No third-party dependencies.

## Search rules (CardSearch)

- Ignores case and diacritics. The query is split on anything that isn't a letter or digit.
- **Every** word must match, in any order.
- A letter word matches if it is a substring of the card name ("tow", "ace cups").
- A digit word matches the card `number` exactly ("2 cups", "16"), never as a
  substring, so "1" doesn't match 10–14.
- A blank query matches everything. Search runs inside the active filter chip,
  and results stay in deck order.
- Change these rules only together with `CardSearchTests`.

## Draw rules (DrawViewModel)

- Tapping a grid card calls `add(card)` (appends it upright) and opens `CardDetailView`.
- A card appears in a draw **at most once**, as in a physical deck. `DrawnCard.id == card.id`.
  Re-tapping a drawn card just reopens it; `add` returns false and keeps its orientation.
- Positions are 1-based and come from array order. Removing a card renumbers the ones after it.
- Reversed means the art is rotated 180° (`Orientation.rotationDegrees`). In the detail
  sheet you can flip a card with the segmented picker or by tapping the card.
- `Orientation.label` ("Upright"/"Reversed") is the text used in the copied reading.
- The tray (`DrawTrayView`) is a flat List: long-press drag or Edit to reorder
  (`move(fromOffsets:toOffset:)` follows SwiftUI `onMove` semantics), swipe left to
  remove, swipe right or tap the pill to flip. No spread positions or templates.
- Clear always goes through a `confirmationDialog`.
- The clipboard is written only in `CopyReadingButton` (`UIPasteboard`). Keep view models
  UIKit-free.

## Copied reading format (ReadingFormatter)

```
1. The Tower (Reversed)
2. Two of Cups (Upright)
3. The Fool (Upright)
```

`"<position>. <card.name> (<Upright|Reversed>)"`, one line per card, joined with `\n`,
no trailing newline; an empty draw gives `""`. Change it only together with
`ReadingFormatterTests`.

## Polish conventions

- **Haptics** use `.sensoryFeedback` (iOS 17), never `UIImpactFeedbackGenerator`:
  - light impact when a card joins the draw, and selection when the filter chip changes (ContentView)
  - soft impact on a flip (CardDetailView; in DrawTrayView only when the cards are unchanged
    and an orientation differs, so reorder and remove don't fire it)
  - success on copy (CopyReadingButton), warning on clear (DrawTrayView)
- **Empty states** use `ContentUnavailableView` with an action where one helps
  ("Clear Search", "Search All Cards"). The draw bar shows a hint when the draw is empty.
- **Dark mode:** only system or semantic colors, plus `AccentColor`. Its dark variant
  (0.55, 0.38, 0.78) is chosen so white text on it passes WCAG AA (4.5:1), because
  white text sits on the accent in borderedProminent buttons, the selected chip and badges.
  Recheck contrast if you change it.
- **Reduce Motion:** OrientedCardView drops the flip animation when
  `accessibilityReduceMotion` is on.
- Every view has a light and a dark `#Preview`.

## Verifying without Xcode

The models, services and view models import only Foundation/Observation, so they
build on macOS. To run the tests with the Command Line Tools alone, copy them
into a throwaway SwiftPM package (sources plus cards.json as a resource), with a
shim `CardLoader.loadBundled()` that loads from `Bundle.module`, then run
`swiftc -parse <file>` syntax-checks any file, views included, but doesn't type-check.
Tests: `swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing`.
Without the explicit plugin path, the build fails now and then with
"plugin for module 'TestingMacros' not found". The views need the iOS SDK, so they
can only be checked in Xcode.

## Card data

`TarotPicker/Resources/cards.json` is an array of 78 objects in deck order
(22 Major Arcana, then Wands, Cups, Swords, Pentacles):

```json
{ "id": "cups_02", "name": "Two of Cups", "arcana": "minor",
  "suit": "cups", "number": 2, "imageName": "cups_02" }
```

- `arcana`: `"major"` or `"minor"`. `suit`: `null` for majors.
- `number`: majors 0–21 (Rider–Waite order: Strength 8, Justice 11);
  minors 1–14 (1 Ace, 2–10, 11 Page, 12 Knight, 13 Queen, 14 King).
- `name` is exactly the text that appears in the copied reading.

## Image naming rule (important)

**`imageName` always equals `id`, and the asset catalog image set has the same name.**

- Major Arcana: `major_NN_slug`, two-digit number plus snake_case name without "the"
  (`major_00_fool`, `major_10_wheel_of_fortune`, `major_12_hanged_man`).
- Minor Arcana: `suit_NN`, two-digit number 01–14 (`wands_01`, `cups_02`, `pentacles_14`).
- Image sets live in `Assets.xcassets/Cards/`. That folder does **not** provide a
  namespace, so `UIImage(named: "cups_02")` resolves.
- Slots ship empty. `CardImageView` falls back to `CardPlaceholderView`
  (text and suit symbol) when `UIImage(named:)` returns nil. Never crash on missing art.
- The placeholder uses a GeometryReader so it never grows past the size it's offered.
  Below `CardPlaceholderView.compactWidth` (70pt, e.g. draw bar and tray thumbnails) it
  shows only the suit symbol. Without this, the text pushed thumbnails out of their frames.
- Never rename an id: it would orphan the user's imported art. To fix a display
  name, change `name` only.
- `CardDeckTests` enforces the counts, the unique ids, `imageName == id`, and this
  naming pattern.
