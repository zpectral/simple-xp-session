# Simple XP Session Tracker

A lightweight, high-performance experience tracking addon written in Lua for the **World of Warcraft: Wrath of the Lich King (3.3.5a / WotLK Classic)** client.

Unlike heavier public addons, this tracker uses zero graphical UI elements or custom anchor frames—making it completely immune to screen-freezing layout bugs. It routes data dynamically to your chat frame and saves historical performance metrics cleanly across loading screens.

## Key Features
* **Zero UI Footprint:** Prints cleanly to your chat log via simple slash commands.
* **Auto-Instance Detection:** Automatically creates fresh tracking sessions when you cross a loading screen into a Dungeon, Raid, or Battleground.
* **Auto-Save History:** Logs your final performance metrics automatically upon exiting an instance and displays your last 15 runs.
* **Level-Up Protection:** Continues tracking smoothly across level thresholds without breaking cumulative session math.
* **Relative Progress Tracking:** Displays real-time speed in both raw values (**XP/Hour**) and bracket-scaled values (**% Level/Hour**).

---

## Chat Commands

Type `/sxp` followed by any command below to interact with the addon:

| Command | Description |
| :--- | :--- |
| `/sxp` | Displays live run details (Elapsed time, XP gained, XP/Hour, %/Hour, and remaining XP needed to level up). |
| `/sxp start` *(or `/sxp reset`)* | Instantly forces a clean baseline restart. Use this when arriving at a grind spot to wipe away travel or AFK time. |
| `/sxp list` | Prints a structured, historical breakdown of your last 15 completed session logs. |
| `/sxp clear` | Completely purges your saved session database history. |

---

## Compatibility & Installation

### Compatibility
* Fully compatible with **all WotLK 3.3.5a client builds** (including standard private servers).
* Fully compatible with **WotLK Classic** clients.

### Installation
1. Download or clone this repository.
2. Ensure the main folder is named exactly `SimpleXPSession`.
3. Move the folder into your game directory:  
   `World of Warcraft / Interface / AddOns /`
4. Launch or reload your game client.
