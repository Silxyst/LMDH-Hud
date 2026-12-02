<!--
  LMDH Hud — README
  The preview graphics below are original vector mockups, not in-game screenshots.
-->

<div align="center">

<img src="assets/icon.png" alt="LMDH Hud icon" width="104" />

# LMDH Hud

### A clean, endurance-focused telemetry HUD for Assetto Corsa

A compact LMDh / Bosch DDU-inspired display built with **CSP Lua**.
See the data that matters, keep your cockpit clear, and make the HUD feel at home in your setup.

<p>
  <a href="https://github.com/Silxyst/LMDH-Hud/archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/DOWNLOAD-SOURCE%20ZIP-63d9b4?style=for-the-badge&logo=github&logoColor=111820" alt="Download source ZIP" /></a>
  <a href="https://github.com/Silxyst/LMDH-Hud"><img src="https://img.shields.io/badge/VIEW-SOURCE-202832?style=for-the-badge&logo=github" alt="View source" /></a>
</p>

<p>
  <img src="https://img.shields.io/badge/Assetto%20Corsa-CSP%20Lua%20App-e50914?style=flat-square" alt="Assetto Corsa CSP Lua app" />
  <img src="https://img.shields.io/badge/Custom%20Shaders%20Patch-0.1.79%2B-60d6a0?style=flat-square" alt="CSP 0.1.79 or newer" />
  <img src="https://img.shields.io/badge/Version-1.0.0-5caaff?style=flat-square" alt="Version 1.0.0" />
  <a href="https://github.com/Silxyst/LMDH-Hud/stargazers"><img src="https://img.shields.io/github/stars/Silxyst/LMDH-Hud?style=flat-square&color=ffc400" alt="GitHub stars" /></a>
  <a href="https://github.com/Silxyst/LMDH-Hud/issues"><img src="https://img.shields.io/github/issues/Silxyst/LMDH-Hud?style=flat-square" alt="GitHub issues" /></a>
</p>

<p><strong>408px compact layout · Endurance fuel strategy · Live themes · 3 animated drive intros</strong></p>

</div>

---

## At a glance

LMDH Hud is designed around one idea: **put useful racing information within a quick glance, without filling the screen with boxes and clutter.**

<table>
  <tr>
    <td width="50%" align="center">
      <strong>Telemetry HUD</strong><br />
      <a href="assets/readme-hud-preview.svg">
        <img src="assets/readme-hud-preview.svg" alt="Illustrative LMDH Hud telemetry panel preview" width="100%" />
      </a>
    </td>
    <td width="50%" align="center">
      <strong>Customization panel</strong><br />
      <a href="assets/readme-settings-preview.svg">
        <img src="assets/readme-settings-preview.svg" alt="Illustrative LMDH Hud settings panel preview" width="100%" />
      </a>
    </td>
  </tr>
</table>

<sub>These are original interface mockups created for the README, not screenshots captured in Assetto Corsa.</sub>

---

## Features

<table>
  <tr>
    <td width="50%" valign="top">

### 🏁 Telemetry at a glance

- **Compact 408px-wide DDU** with a clean, dark panel and fine dividers.
- **12-segment RPM bar** with a shift / limiter flash near the rev limit.
- **Live speed, gear and lap timing**, including performance delta and best lap.
- **Race position, lap count and pit status** at the top of the display.
- **DRS auto-hide** when the feature is unavailable.
- **ERS / Deploy auto-hide** for cars without hybrid telemetry.
- **Optional race flags** and pedal / wheel-slip indicators.
- **Minimal Mode** for qualifying: keeps the key driving data and removes the extra detail.

    </td>
    <td width="50%" valign="top">

### ⛽ Endurance fuel tools

- **Fuel remaining** displayed in real time.
- **Fuel per lap** estimated from completed running, excluding pit-lane refuelling.
- **Estimated laps remaining** based on the current consumption estimate.
- **Low-fuel warning pulse** when the estimate reaches 1.5 laps or less.
- **Race fuel margin** to help judge whether the current fuel load is enough for the remaining distance.

### ✨ Smooth presentation

- Frame-delta-based smoothing for RPM, pedals, delta, ERS deploy and panel changes.
- Gear-change feedback and new personal-best highlight.
- Three selectable animated drive intros.
- Live settings that persist through CSP storage.

    </td>
  </tr>
</table>

---

## Make it yours

The separate **LMDH Hud Settings** app lets you customize the display without editing Lua files. Changes are applied live and saved automatically.

| Settings tab | What you can configure |
| :--- | :--- |
| **GENERAL** | HUD scale (<code>50%–250%</code>), panel opacity (<code>25%–100%</code>), RPM bar start (<code>10%–90%</code>), Minimal Mode, smooth animations, speed units (<code>KM/H</code> / <code>MPH</code>) and HUD pinning |
| **THEME** | 6 accent colors, 7 panel styles, panel opacity, intro style, intro duration (<code>0.8s–2.5s</code>), accent-color intro option and intro preview |
| **ELEMENTS** | Individual visibility toggles for RPM bar, shift flash, DRS, race flags, position / lap, best lap, ERS / Deploy, fuel per lap, estimated laps, wheel slip / lock and pedals |

### Accent colors

Mint · Sky · Amber · Rose · Violet · Lime

### Panel styles

Midnight · AMOLED · Graphite · Slate · Wine · Forest · Glass

### Drive intro styles

<table>
  <tr>
    <td width="33%" align="center" valign="top">
      <strong>NETFLIX</strong><br />
      3D ribbon-style letter build, signature-inspired flash and spectrum burst.
    </td>
    <td width="33%" align="center" valign="top">
      <strong>PLAYSTATION</strong><br />
      Deep-blue pillars, rotating crystal prism and bloom effects.
    </td>
    <td width="33%" align="center" valign="top">
      <strong>UNIVERSAL</strong><br />
      Starfield, rotating globe and an orbital gold banner.
    </td>
  </tr>
</table>

---

## Installation

### 1. Download the project

Click **Download Source ZIP** at the top of this page, or download it directly from:

[Download LMDH Hud (ZIP)](https://github.com/Silxyst/LMDH-Hud/archive/refs/heads/main.zip)

> There is currently no packaged GitHub Release. The download above is the source archive from the <code>main</code> branch.

### 2. Install the app

1. Extract the ZIP file.
2. Open your Assetto Corsa installation directory.
3. Navigate to <code>assettocorsa/apps/lua/</code>.
4. Copy the project folder there and name it **LMDH Hud**.

Your final folder structure should look like this:

<pre><code>assettocorsa/
└── apps/
    └── lua/
        └── LMDH Hud/
            ├── manifest.ini
            ├── LMDH Hud.lua
            ├── common/
            ├── src/
            ├── assets/
            └── fonts/</code></pre>

Make sure <code>manifest.ini</code> is directly inside the <code>LMDH Hud</code> folder, not inside an extra nested folder.

### 3. Enable it in Assetto Corsa

1. Launch Assetto Corsa with **Custom Shaders Patch (CSP)** enabled.
2. Open the right-side **App Shelf**.
3. Enable **LMDH Hud** for the telemetry display.
4. Open **LMDH Hud Settings** to customize the layout and appearance.

**Position tip:** Hover over the HUD and use the small circle in its top-right corner to pin or unpin it. You can also right-click anywhere on the HUD to toggle its pinned state.

---

## Requirements

- **Assetto Corsa** (PC).
- **Custom Shaders Patch 0.1.79 or newer**.
- CSP Lua app support enabled.

The HUD is built for Assetto Corsa's CSP Lua environment. It is not a standalone desktop telemetry application.

---

## Project structure

<details>
<summary><strong>Explore the source layout</strong></summary>

<pre><code>LMDH Hud/
├── manifest.ini             # CSP app manifest and window definitions
├── LMDH Hud.lua             # Entrypoint, update loop and app hooks
├── common/
│   ├── store.lua            # Shared settings and persistent storage
│   ├── theme.lua            # Accent colors and panel presets
│   ├── window.lua           # Window helpers, resizing and pin state
│   ├── kit.lua              # Font and text / drawing helpers
│   └── form.lua             # Settings controls and UI framework
├── src/
│   ├── hud/main.lua         # Telemetry rendering, calculations and intros
│   ├── settings/main.lua    # GENERAL, THEME and ELEMENTS settings
│   └── ui/pinButton.lua     # HUD pin / unpin control
├── fonts/
│   ├── Inter-Bold.ttf
│   ├── Inter-SemiBold.ttf
│   └── LICENSE-Inter.txt
└── assets/
    ├── icon.png
    ├── readme-hud-preview.svg
    └── readme-settings-preview.svg</code></pre>

</details>

---

## Roadmap

LMDH Hud is a work in progress. Planned ideas include:

- MGU-K regeneration state and ERS delivery mode.
- Tire temperature and wear indicators.
- Steering-wheel adjustment notifications for TC, ABS, brake bias and ERS.
- Pit-stop refuel calculator and lift-and-coast fuel targets.
- Relative gaps to cars ahead and behind.
- Optional audio cues and automatic day / night brightness.
- Per-car profiles, additional languages and alternative HUD layouts.

See **[ROADMAP.md](ROADMAP.md)** for the full list of planned enhancements.

---

## Credits

- **Inter** typeface, distributed under the SIL Open Font License. See [fonts/LICENSE-Inter.txt](fonts/LICENSE-Inter.txt).
- HUD structure and UI inspiration from **[APEX-HUD by moraez](https://github.com/moraez/APEX-HUD)**.
- Original Python LMP GUI inspiration by **Damian Choptiany** ([LmpGUI](https://github.com/DamianCh/LmpGUI), MIT License).

---

## Feedback & support

Found a bug, have an idea, or want to suggest an improvement?

- [Open an issue](https://github.com/Silxyst/LMDH-Hud/issues)
- [Browse the source code](https://github.com/Silxyst/LMDH-Hud)
- [Star the project](https://github.com/Silxyst/LMDH-Hud/stargazers) if you find it useful.

<div align="center">

**Built for the ones who love the details between the braking points.**

<sub>LMDH Hud · Assetto Corsa · CSP Lua</sub>

</div>
