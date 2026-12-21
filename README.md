# FishingBuddy

A fishing addon for **WoW Vanilla 1.12.1** (Interface `11200`) with support for OctoWoW lures. It records catches by location, displays the current session's catches, and helps with casting, applying lures, and switching fishing gear.

## Installation and updates

1. Place the `FishingBuddy` folder in `Interface/AddOns`, with `FishingBuddy.toc` directly inside it.
2. If you are updating from an earlier version, replace the old folder to remove outdated copies of the reorganized files. If the old installation included `FishingBuddy_OutfitDisplayFrame`, `FishingBuddy_Titan`, or `FishingBuddy_InfoBar`, remove those three folders from `AddOns`.
3. Start the game, check that **Fishing Buddy** is enabled in the addon list, and type `/fb`.

Catch history and preferences are stored in the `FishingBuddy_Info` and `FishingBuddy_Player` saved variables in the client's `WTF` folder. Keep the contents of `WTF` when replacing the addon folder.

## Usage

| Command or option | What it does |
| --- | --- |
| `/fb` or `/fishingbuddy` | Opens or closes the addon window. |
| `/fb help` | Shows the available commands. |
| `/fb switch` | Switches between the fishing outfit and your previous gear when a compatible outfit manager is configured. |
| **Fish Watcher** | Shows catches for the current location and can also display fishing skill and catch percentages by fish. |
| **Easy Cast** | Casts with the right mouse button when enabled and a recognized fishing pole is equipped. |
| **Easy Lures** | Looks for a recognized lure in your bags and tries to apply it when needed. The list includes OctoWoW's Simple, Spicy, Savory, and Premium Fishing Lures. |

The addon window also lets you browse fishing locations and chart the times at which selected fish were caught.

## Optional integrations

- **Outfitter** or **OutfitDisplayFrame** manages fishing outfits. The FishingBuddy Outfits tab is available when OutfitDisplayFrame is the active manager.
- **Titan Panel** (`Titan` or `TitanPanel`) adds a panel button when a compatible API is available.
- **Legacy InfoBar** adds a button when the integration is available.

The main window, catch history, and catch tracking work independently of these integrations.

## History and credits

**Current version 0.8.9.** The [changelog](Docs/changes.txt) contains the release notes and earlier changes. The [original manual](Docs/readme.txt) is archived alongside it.

**Sutorix** created Fishing Buddy. This version is based on **refaim**'s Vanilla fork and retains the fishing pole and lure entries from **Dusk**'s OctoWoW adaptation. Version 0.8.9 reorganized the addon into a single folder and fixed its integrations. [refaim/FishingBuddy](https://github.com/refaim/FishingBuddy) · [Dusk/FishingBuddy](https://octowow.st/git/Dusk/FishingBuddy)
