# 🤠 RDR2 – Gambler 8 Assistant

![Platform](https://img.shields.io/badge/Platform-Windows-blue)
![Game](https://img.shields.io/badge/Game-RDR2-darkred)
![AutoHotkey](https://img.shields.io/badge/AutoHotkey-v1.1.35+-green)
![Resolution](https://img.shields.io/badge/Resolution-1920x1080-orange)
![Status](https://img.shields.io/badge/Status-Successfully%20Tested-brightgreen)

An AutoHotkey script that automates the Gambler Challenge 8
in Red Dead Redemption 2 Story Mode using real-time screen
recognition and automated keyboard input.

Developed and successfully tested through seven iterations,
resulting in the completion of the Gambler 8 Challenge.

## 🎯 The Challenge

Gambler Challenge 8 requires the player to win three hands
of Blackjack with three hits or more in each hand.

This challenge depends heavily on luck and can require hours
of repetitive gameplay.

This script automates the repetitive actions while adapting
to the game's current state.

## ✨ Features

- Real-time screen recognition.
- Automatic betting using a calibrated bet amount.
- Automatic detection of the player's turn.
- Automatic Hit and Stand decisions.
- Automatic insurance decline.
- Detection of card-dealing animations through button visibility.
- Protection against repeated key presses.
- Automatic deactivation when the game loses focus.
- Live on-screen activity counters.
- No external image files required.
- No internet connection required.
- No external OCR or AI services required.
- No game memory access.
- No modification of game files.

## ⚙️ How It Works

The script checks specific areas of the game screen
approximately four times per second.

It uses Windows graphics functions and custom pixel-pattern
recognition to identify the current game state.

| Game State | Automated Action |
|---|---|
| Place Bet | Enter |
| Insurance offered | F — Decline |
| First decision | H — Hit |
| Second decision | H — Hit |
| Third decision | H — Hit |
| Fourth decision | S — Stand |
| Dealer animation | Wait |
| End of round | Wait for the next round |

The script waits for the action buttons to disappear and
reappear before requesting another card.

If the player busts or the hand ends automatically, the
script waits for the next betting opportunity.

## 💻 Requirements

| Requirement | Details |
|---|---|
| Operating system | Windows |
| Game | Red Dead Redemption 2 |
| Game mode | Story Mode |
| Resolution | 1920 × 1080 |
| Game language | English |
| Controls | Default keyboard bindings |
| AutoHotkey | v1.1.35 or later within v1.1 |

**Important:** This script uses AutoHotkey v1 syntax
and is not compatible with AutoHotkey v2.

## 📥 Installation

1. Download and install AutoHotkey v1.1 from the
   [official AutoHotkey website](https://www.autohotkey.com/).
2. Download `RDR2_Gambler8_v7.ahk` from this repository.
3. Double-click the script to launch it.
4. Start Red Dead Redemption 2 in Story Mode.
5. Set the game resolution to 1920 × 1080.
6. Make sure the game interface is in English.

## 🎮 Getting Started

1. Make sure Gambler Challenge 8 is unlocked and active.
2. Visit a Blackjack table.
3. Sit down and join the game.
4. Wait until the **Place Bet (2¢)** prompt appears.
5. Press **F8** to capture the betting reference and
   enable automatic betting.
6. Press **F9** to enable the Gambler 8 strategy.
7. Keep the game in the foreground.

The script will continue playing consecutive hands while
the required game prompts are detected.

## ⌨️ Hotkeys

| Hotkey | Function |
|---|---|
| F8 | Calibrate and enable automatic betting, or deactivate |
| F9 | Toggle the Gambler 8 strategy |
| Ctrl + Alt + F12 | Completely terminate the script |

Switching to another application automatically deactivates
the automation. Repeat the activation steps when returning
to the game.

## 📊 On-Screen Statistics

A small tooltip displays the current status of the script.

Example:

`V7 YOUR TURN 96% Max 100% | ON | Enter x45 F x3 H x68 S x4 Hand 2/3 F9 G8 ON`

| Indicator | Description |
|---|---|
| Waiting | Waiting for a recognized game state |
| YOUR TURN | Player's turn detected |
| Insurance | Insurance prompt detected |
| 96% | Current image similarity score |
| Max 100% | Highest recorded similarity score |
| Enter x45 | Number of Enter commands sent |
| F x3 | Insurance decline commands sent |
| H x68 | Total Hit commands sent |
| S x4 | Total Stand commands sent |
| Hand 2/3 | Hit commands sent during the current hand |
| F9 G8 ON | Gambler 8 strategy enabled |

## 🧠 Technical Overview

The script implements a finite-state machine combined
with image recognition.

Its main components include:

- Windows GDI screen capture using BitBlt.
- In-memory bitmap processing.
- Binary image templates.
- XOR-based pixel comparison.
- An 86% similarity threshold for turn detection.
- Consecutive-frame validation.
- Keyboard scan code simulation.
- State transitions based on action button visibility.

All processing takes place locally on the player's computer.

## 🛠️ Troubleshooting

### The script remains in Waiting mode

- Verify that the resolution is 1920 × 1080.
- Verify that the game interface is in English.
- Check that the game is in the foreground.
- Make sure the original HUD layout is being used.
- Try Borderless Windowed mode if screen capture fails.

### Automatic betting does not work

Press F8 while the Place Bet (2¢) prompt is clearly visible.

The script captures the appearance of the betting prompt,
including the selected amount.

### The script bets but does not request cards

Make sure the tooltip displays `F9 G8 ON`.

### The script stops after Alt+Tab

This is intentional. Reactivate it using F8 and F9
when the betting prompt appears again.

## 📋 Development History

| Version | Main Improvement |
|---|---|
| V1 | Initial image recognition prototype |
| V2 | Improved binary pattern recognition |
| V3 | Automatic betting |
| V4 | Automatic Hit detection |
| V5 | Multiple consecutive Hits |
| V6 | Gambler 8 strategy with three Hits followed by Stand |
| V7 | Automatic insurance decline |

## ✅ Tested Configuration

Successfully tested on the following system:

- Alienware 17 R4
- Windows 10
- AutoHotkey v1.1.35.00
- 1920 × 1080 resolution
- English game interface
- Red Dead Redemption 2 Story Mode

Gambler Challenge 8 was successfully completed using
this script.

## ⚠️ Limitations and Disclaimer

- Intended exclusively for single-player Story Mode.
- Do not use in Red Dead Online.
- Other screen resolutions have not been tested.
- The script does not read individual card values.
- The script does not guarantee winning hands.
- Challenge completion depends on randomly dealt cards.
- The script does not detect challenge completion.
- Monitor your in-game funds and challenge progress.
- Stop the script manually once the challenge is completed.
- Use at your own discretion.

This is an unofficial fan-made project and is not
affiliated with Rockstar Games.

## 👤 Author

**Athanasios Argyros**

Developed in collaboration with ChatGPT through iterative
programming, testing and real-world gameplay.

## 💬 Feedback

Suggestions, bug reports and feedback are welcome.

If this project helped you complete Gambler Challenge 8,
consider giving it a ⭐ on GitHub.

---

*Sometimes the hardest part of the Wild West is finding
the patience to play another hand of Blackjack.*
