<div align="center">

<img src="assets/icon.png" alt="LMDH Hud Icon" width="84" />

# LMDH Hud

**A sleek, modern LMDh / Bosch DDU-inspired telemetry HUD for Assetto Corsa (CSP Lua).**

[![Assetto Corsa](https://img.shields.io/badge/Assetto%20Corsa-CSP%20Lua%20App-e50914?style=for-the-badge)](https://assettocorsa.gg/)
[![CSP](https://img.shields.io/badge/Custom%20Shaders%20Patch-0.1.79%2B-60d6a0?style=for-the-badge)](https://acstuff.ru/patch/)
[![Version](https://img.shields.io/badge/Version-1.0.0-5caaff?style=for-the-badge)](https://github.com/Silxyst/LMDH-Hud)
[![Stars](https://img.shields.io/github/stars/Silxyst/LMDH-Hud?style=for-the-badge&color=ffc400)](https://github.com/Silxyst/LMDH-Hud/stargazers)

*Compact `408px` widescreen DDU · Zero box clutter · 60fps smooth animations · 3 Drive Boot Intros · Live Theme Engine*

</div>

---

## Layout at a Glance

```text
┌─────────────────────────────────────────────────────────────────────────┐
│ ████████████░░░░  12-Segment RPM Bar + 10Hz Peripheral Shift Flash      │
│ ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓  DRS Bar (Auto-Hide when unavailable)                  │
│ P2/10 · L3  [PIT]                                        BEST 1:34:210  │
├──────────────────────┬─────────────────────────┬────────────────────────┤
│ KM/H                 │          GEAR           │              LAP TIME  │
│ 248                  │            5            │              1:23:456  │
│ TC 2 · ABS 1 · BB 58 │                         │                -0.420  │
│                      │                         │ ━━━━━━━|░░░░░░░░░░░░░░ │
├──────────────────────┴─────────────────────────┴────────────────────────┤
│ FUEL 18.5 L     EST. LAPS 7.5     FUEL/LAP 2.45 L     MARGIN +2.1 L     │
│ ERS 75%  █████████████████████░░░░░░░░░░░░░░░░░░░░░░░  DEPLOY 75%       │
│ ▓▓▓ ▓▓▓ ▓▓▓ ▓▓▓   (Wheel Slip / Lock)   ▓▓▓▓▓▓▓░░░ | ░░░░░▓▓▓▓▓▓▓▓▓▓▓▓▓ │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Highlights

<table>
<tr>
<td width="50%" valign="top">

### Precision DDU Telemetry
- **Compact `408px` Widescreen Panel**: Single dark canvas with `1px` hairline dividers — ~48% shorter than legacy Python HUDs.
- **Smart Auto-Hide**: **ERS / Deploy** and **DRS** strips automatically collapse on non-hybrid or non-DRS cars.
- **Peripheral Shift Flash**: Triggers at `>= 94%` of `rpmLimiter` with a 10 Hz cyan/white RPM strobe, `2.5px` pulsing outer border, and gear flash.
- **Endurance Fuel Strategy**: Live **Fuel / Lap** (ignoring pit refuels), **Estimated Laps**, **Low Fuel** pulse (`<= 1.5` laps), and **Race Margin** (`+X.X L` / `-X.X L`) for lap & timed races.
- **Minimal Mode (Quali)**: Strips down to RPM, Gear, Speed, Delta, and edge micro-bars (`408×~142`).

</td>
<td width="50%" valign="top">

### Cinema-Style Drive Intros & Themes
- **3 Selectable Boot Intros** (plays automatically when clicking **Drive**):
  - **Netflix** — 3D `"L"` ribbon build, *"ta-dum"* flash & 18-beam spectrum burst
  - **PlayStation (PS1/PS2)** — Abyssal blue pillars, rotating crystal prism & bloom
  - **Universal** — Starfield, rotating meridian globe & orbital gold banner
- **6 Accent Colors**: `Mint`, `Sky`, `Amber`, `Rose`, `Violet`, `Lime`
- **7 Panel Styles**: `Midnight`, `AMOLED`, `Graphite`, `Slate`, `Wine`, `Forest`, `Glass` + `25%–100%` opacity
- **60fps Smooth Animations**: Exponential damping on RPM, pedals, delta bar, ERS deploy, and panel height + gear-shift pop & new-PB flash.

</td>
</tr>
</table>

---

## Installation

### Option 1 — Content Manager (Recommended)
1. Download the latest release `.zip` (or **Code → Download ZIP** on GitHub).
2. Drag and drop the `.zip` into **Content Manager** (or extract the `LMDH Hud` folder).

### Option 2 — Manual
1. Place the `LMDH Hud` folder inside:
   ```text
   <AssettoCorsa>\apps\lua\LMDH Hud\
   ```
2. Start any session in **Assetto Corsa** with **Custom Shaders Patch (CSP)**.
3. Open the right-side **App Shelf** and enable:
   - **`LMDH Hud`** — Main telemetry display
   - **`LMDH Hud Settings`** — Live customization panel

> **Tip:** Hover over the HUD and click the top-right circle (or **right-click anywhere on the HUD**) to pin/unpin its position on screen.

---

## Settings Reference

All changes update live in real time and persist automatically via `ac.storage`.

| Tab | Options |
| :--- | :--- |
| **GENERAL** | `HUD Scale` (`50%–250%`) · `Panel Opacity` (`25%–100%`) · `RPM Bar Start` (`10%–90%`) · `Minimal Mode (Quali)` · `Smooth Animations` · `Speed Units` (`KM/H` / `MPH`) · `Pin HUD Position` |
| **THEME** | `Accent Color` (6 presets) · `Panel Style` (7 presets) · `Panel Opacity` · `Intro Style` (`Netflix` / `PlayStation` / `Universal`) · `Intro Duration` (`0.8s–2.5s`) · `Use Theme Accent Color` · `Preview Intro` |
| **ELEMENTS** | Individual toggles for `RPM Bar`, `Shift Flash`, `DRS Bar`, `Race Flags`, `Position / Lap`, `Best Lap`, `ERS / KERS & Deploy`, `Fuel / Lap`, `Estimated Laps`, `Wheel Slip / Lock`, `Pedals` |

---

<details>
<summary><strong>Project Architecture (Click to expand)</strong></summary>

```text
LMDH Hud/
├── manifest.ini            # CSP app manifest (WINDOW_0 = Settings, WINDOW_1 = HUD)
├── LMDH Hud.lua            # Entrypoint: error isolation, script.update(dt), window hooks
├── common/
│   ├── store.lua           # Shared ac.storage defaults & live state
│   ├── theme.lua           # Accent & panel style presets
│   ├── window.lua          # Window lookup, DPI-aware resize, pin persistence
│   ├── kit.lua             # Font & alignment drawing helpers
│   └── form.lua            # Settings UI card/control framework
├── src/
│   ├── hud/main.lua        # HUD rendering, telemetry math, animations & 3 intros
│   ├── settings/main.lua   # Tabbed Settings UI
│   └── ui/pinButton.lua    # Hover pin button & right-click pin handler
├── fonts/
│   ├── Inter-Bold.ttf
│   ├── Inter-SemiBold.ttf
│   └── LICENSE-Inter.txt
└── assets/
    └── icon.png
```

</details>

---

## Roadmap & Credits

- See **[ROADMAP.md](ROADMAP.md)** for planned features (MGU-K regen indicator, tyre thermal colors, refuel calculator, per-car profiles, audio cues, and multi-language support).
- **Fonts**: Inter (`Inter-Bold.ttf`, `Inter-SemiBold.ttf`) licensed under the SIL Open Font License ([LICENSE-Inter.txt](fonts/LICENSE-Inter.txt)).
- **Inspiration**: UI/architecture inspired by `APEX-HUD` by moraez and the original Python `LmpGUI` by Damian Choptiany (MIT License).
