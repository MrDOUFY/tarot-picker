# Tarot Picker

A small iOS app for recording the cards you drew from a physical tarot deck
(Broken Mirror), in order and with orientation, and copying them as plain
text to paste into Claude for a reading.

```
1. The Tower (Reversed)
2. Two of Cups (Upright)
3. The Fool (Upright)
```

- SwiftUI, iOS 17+, MVVM, no third-party dependencies
- Everything stays on the device: no accounts, no backend, no network

## Using the app

1. **Find a card.** Use the chips (All / Major / Wands / Cups / Swords / Pentacles)
   or type in the search bar: `fool`, `ace cups`, `tower`, `2 swords`.
2. **Tap it** to add it to your draw. It opens large. Choose **Upright** or
   **Reversed**, or tap the card to flip it. Reversed cards are shown upside down.
3. Repeat for each card, in the order you drew them. Drawn cards get a
   numbered badge in the grid.
4. **Copy Reading**, from the bar at the bottom or from the tray, copies:
   ```
   1. The Tower (Reversed)
   2. Two of Cups (Upright)
   3. The Fool (Upright)
   ```
   Paste it into Claude.
5. Tap the bar to open the **Current Draw** tray: long-press and drag to reorder,
   swipe left to remove, tap the Upright/Reversed pill to flip.
   **Clear Draw** asks for confirmation, then takes you back to the grid.

A card can be in a draw only once, as with a physical deck. Tapping it again
just reopens it.

## Requirements

- Xcode 16 or later (the project uses folder-synced groups, so new files you
  add under `TarotPicker/` or `TarotPickerTests/` are picked up automatically)
- An iOS 17+ simulator or device

## Running

1. Open `TarotPicker.xcodeproj`.
2. Choose the **TarotPicker** scheme and a simulator, then press ⌘R.
3. ⌘U runs the unit tests (Swift Testing).

To run on your own iPhone, select your team under
*Signing & Capabilities* and change the bundle identifier
(`com.example.TarotPicker`) to something unique.

## Adding your card images

The app ships with an **empty image slot for every card**. Until a slot has
art, the app draws a text placeholder with the card's name.

### Naming convention

Every image is named by the card's `id` from
`TarotPicker/Resources/cards.json`:

| Cards | Pattern | Examples |
|---|---|---|
| Major Arcana | `major_NN_slug`, where NN is 00–21 | `major_00_fool`, `major_12_hanged_man`, `major_21_world` |
| Minor Arcana | `suit_NN`, where NN is 01–14 | `wands_01` (Ace), `cups_02`, `swords_10`, `pentacles_14` (King) |

Minor Arcana numbers: 01 = Ace, 02–10 = pips, 11 = Page, 12 = Knight,
13 = Queen, 14 = King. Suits: `wands`, `cups`, `swords`, `pentacles`.

All 22 Major Arcana ids:

```
major_00_fool             major_11_justice
major_01_magician         major_12_hanged_man
major_02_high_priestess   major_13_death
major_03_empress          major_14_temperance
major_04_emperor          major_15_devil
major_05_hierophant       major_16_tower
major_06_lovers           major_17_star
major_07_chariot          major_18_moon
major_08_strength         major_19_sun
major_09_hermit           major_20_judgement
major_10_wheel_of_fortune major_21_world
```

Strength is 8 and Justice is 11 (Rider–Waite order). If your deck numbers or
names a card differently, edit `name`/`number` in `cards.json`; keep the
`id` the same so image names don't change.

### Option A: import script (fastest for all 78)

Name your scans by id (`major_00_fool.jpg`, `cups_02.png`, …) in one folder,
then run:

```bash
python3 scripts/import_card_images.py ~/path/to/scans
```

It copies each file into its slot and lists any files it skipped and any
cards still without art. Supports `.png`, `.jpg`, `.jpeg` and `.heic`.

### Option B: drag and drop in Xcode

Open `Assets.xcassets → Cards`, select a card's image set (for example
`cups_02`), and drag your image onto its empty slot.

Portrait images at roughly 2.75 : 4.75 look best. Anything else is cropped
to fill that card shape.

## Project layout

See [CLAUDE.md](CLAUDE.md) for architecture and conventions.
