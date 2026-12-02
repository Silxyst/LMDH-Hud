# LMDH Hud

Modern, compact **LMDh / Bosch DDU-inspired** telemetry HUD for **Assetto Corsa** powered by **Custom Shaders Patch (CSP) Lua Apps**, featuring a separate live-preview Settings window, customizable themes, smooth 60fps animations, and selectable Drive boot intros.

---

## Features

### Compact LMDh DDU Layout (`408px` wide, dynamic height)
- **Single Clean Panel**: Uses `1px` hairline dividers instead of heavy nested boxes, minimizing screen clutter.
- **Auto-Hide Intelligence**: Automatically hides **ERS / Deploy** and **DRS** strips on cars without hybrid or DRS systems.
- **Top Shift & Aero Strip**:
  - 12-segment **RPM Bar** with smooth interpolation and customizable start threshold (`10%–90%`).
  - **Enhanced Shift Flash** (`>= 94%` of `rpmLimiter`): high-contrast 10 Hz strobe on the RPM bar, pulsing `2.5px` outer border, subtle background wash, and gear color flash for peripheral-vision shift timing.
  - **DRS Bar**: amber when available, mint green when active.
- **Header**: Race position & lap (`P2/10 · L3`), automatic **`PIT`** / **`LIM`** badges, and **Best Lap** (with green flash on new personal best).
- **Hero 3-Column Core**:
  - **Left**: Digital **Speed** (`KM/H` or `MPH`) + `TC · ABS · BB` micro-summary.
  - **Center**: Oversized **Gear** indicator with subtle shift-pop animation.
  - **Right**: **Lap Time**, **Delta**, and a live **Delta Visual Bar** (green faster / red slower).
- **Endurance Fuel Strip**:
  - **Fuel Remaining (`L`)**, **Estimated Laps**, **Fuel / Lap** (live calculation excluding pit-lane refuels), and **Fuel Margin (`+X.X L` / `-X.X L`)** for lap-limited and timed races.
  - **Low Fuel Alert**: Smooth pulsing red highlight when `<= 1.5` laps remain.
- **Bottom Edge Micro-Bars (`3px`)**:
  - **Wheel Slip / Lock** (`FL`, `FR`, `RL`, `RR`): blue segments for wheelspin, solid red for lockup.
  - **Pedals**: dual `3px` horizontal **Brake** (left, red) and **Throttle** (right, theme accent) bars.
- **Minimal Mode (Qualifying)**: Hides header, fuel, and ERS strips for an ultra-compact `408×~142` display.

### Themes & Customization (Live Settings App)
- **6 Accent Colors**: `Mint`, `Sky`, `Amber`, `Rose`, `Violet`, `Lime`.
- **7 Panel Styles**: `Midnight`, `AMOLED`, `Graphite`, `Slate`, `Wine`, `Forest`, `Glass` + **Panel Opacity** slider (`25%–100%`).
- **3 Selectable Drive Boot Intros** (triggered automatically when clicking **Drive**, with **Preview Intro** button):
  1. **Netflix**: 3D `"L"` ribbon build, *"ta-dum"* flash, 18-beam spectrum burst, and title reveal.
  2. **PlayStation (PS1/PS2)**: Abyssal blue pillars + rotating crystal prism + bloom reveal.
  3. **Universal**: Starfield + rotating meridian globe + orbital gold banner reveal.
  - Configurable **Intro Duration** (`0.8s–2.5s`) and **Use Theme Accent Color** toggle.
- **Pin / Lock Position**: Hover the HUD for the top-right pin button, **right-click anywhere on the HUD**, or toggle **Pin HUD Position** in Settings.

---

## Requirements

- **Assetto Corsa** (PC)
- **Custom Shaders Patch (CSP)** (recommended `0.1.79+` / `0.2.x` with Lua Apps support)

---

## Installation

### Option 1: Content Manager (Recommended)
1. Download or package the `LMDH Hud` folder as a `.zip`.
2. Drag and drop the `.zip` into **Content Manager**, or extract manually.

### Option 2: Manual Installation
1. Copy the `LMDH Hud` folder into:
   ```text
   <AssettoCorsa>\apps\lua\LMDH Hud\
   ```
2. Launch a session in Assetto Corsa.
3. Open the right-side **App Shelf / Taskbar** and enable:
   - **LMDH Hud** (main telemetry display)
   - **LMDH Hud Settings** (configuration window)

---

## Settings Overview

Open **LMDH Hud Settings** from the Assetto Corsa app bar. All changes apply in real time and persist via `ac.storage`.

| Tab | Controls |
| :--- | :--- |
| **GENERAL** | HUD Scale (`50%–250%`), Panel Opacity (`25%–100%`), RPM Bar Start (`10%–90%`), Minimal Mode, Smooth Animations, Speed Units (`KM/H` / `MPH`), Pin HUD Position |
| **THEME** | 6 Accent Color presets, 7 Panel Style presets, Panel Opacity, Intro Style (`Netflix` / `PlayStation` / `Universal`), Intro Duration (`0.8s–2.5s`), Use Theme Accent Color, Preview Intro |
| **ELEMENTS** | Individual toggles for RPM Bar, Shift Flash, DRS Bar, Race Flags, Position/Lap, Best Lap, ERS/KERS & Deploy, Fuel/Lap, Estimated Laps, Wheel Slip/Lock, Pedals |

---

## Project Architecture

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
│   ├── hud/main.lua        # HUD rendering, telemetry math, animations & intros
│   ├── settings/main.lua   # Tabbed Settings UI
│   └── ui/pinButton.lua    # Hover pin button & right-click pin handler
├── fonts/
│   ├── Inter-Bold.ttf
│   ├── Inter-SemiBold.ttf
│   └── LICENSE-Inter.txt
└── assets/
    └── icon.png
```

---

## Credits & Licensing

- **Fonts**: Inter (`Inter-Bold.ttf`, `Inter-SemiBold.ttf`) — SIL Open Font License (see `fonts/LICENSE-Inter.txt`).
- **UI & Architecture Inspiration**: Inspired by `APEX-HUD` by moraez and the original Python `LmpGUI` by Damian Choptiany (MIT License).
