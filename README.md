# PetFrenzyBar

Independent, movable Frenzy indicator for Hunter combat pets in World of Warcraft: Forever (interface 1.60.1).

## Features
- Green: Frenzy active, with remaining duration where readable.
- Gray: Frenzy inactive or no pet.
- Amber: aura information unavailable.
- Shift + left-drag to move; position saved per character.
- Independent of PetFocusBar.

## Installation
Download this repository, then copy the inner `PetFrenzyBar` folder into `World of Warcraft/_forever_/Interface/AddOns/`. Restart the game and enable Pet Frenzy Bar.

## Commands
- `/pfrenzy test` — simulate an eight-second countdown.
- `/pfrenzy stats` — report Frenzy uptime over readable samples from the most recent combat period.
- `/pfrenzy` — show help.

## Compatibility
Uses the supported spell-specific aura lookup for Frenzy (spell 19615), without attempting to bypass secret-value restrictions. Missing or restricted aura information may be shown as unavailable. Uptime is not a full-combat estimate when samples are unavailable. Version 1.0.0 has not yet been verified in live combat.

## Credits
Designed and developed by **ChatGPT (OpenAI)** at the request of Bryan Hinkel (ReneSarjeant), who supplied the requirements and will conduct in-game testing.

Unofficial addon; not affiliated with Blizzard Entertainment.
