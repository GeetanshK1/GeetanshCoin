# Geetansh Coin

Geetansh Coin is a polished SwiftUI coin-flip app for iPhone. Tap the custom-designed coin to spin it and reveal a random **Heads** or **Tails** result.

## Features

- Random Heads-or-Tails outcomes
- Smooth 3D coin-flip animation with an accessible reduced-motion alternative
- Custom coin artwork and a warm, premium visual style
- Six selectable backgrounds: Walnut, Midnight Marble, Emerald Velvet, Seaside Planks, Deep Ocean, and Sunset Coast
- Optional sound effects and haptic feedback
- Settings and background choices saved between launches
- Swift Testing and UI-test targets included

## Requirements

- macOS with Xcode installed
- An iPhone simulator or a physical iPhone running a supported iOS version

## Run the app

1. Clone the repository:

   ```bash
   git clone https://github.com/GeetanshK1/GeetanshCoin.git
   ```

2. Open `GeetanshCoin.xcodeproj` in Xcode.
3. Select the **GeetanshCoin** scheme and an iPhone simulator or connected device.
4. Press **Run** (or `Cmd + R`).

## How to use

1. Tap the coin to flip it.
2. Check the result panel for Heads or Tails.
3. Use the image button to choose a background.
4. Use the settings button to turn sound effects or haptics on or off.

## Project structure

```text
GeetanshCoin/
├── GeetanshCoin/          # SwiftUI app source and bundled assets
├── GeetanshCoinTests/     # Unit tests
├── GeetanshCoinUITests/   # UI tests
└── GeetanshCoin.xcodeproj # Xcode project
```

## Audio credits

The bundled coin-spin and landing sounds are trimmed CC0 recordings by Breviceps. See [sound credits](GeetanshCoin/Resources/SOUND_CREDITS.md) for the source links.

## License

No license has been added yet. All rights are reserved unless the repository owner adds a license.
