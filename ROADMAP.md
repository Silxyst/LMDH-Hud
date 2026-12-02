# LMDH Hud — Future Roadmap & Improvement Ideas

Planned enhancements for future releases, organized by category while preserving the compact `408px` DDU design and low visual clutter.

---

## 1. Endurance & LMDh Telemetry (High Impact)
- **MGU-K / ERS Mode & Regen State**:
  - Display active ERS delivery profile (`car.ersDelivery` / `kersMode`) and distinguish between **delivering** (cyan) and **regenerating** (green) on the `DEPLOY` bar.
- **Tyre Temperature & Wear Corner Indicators**:
  - Optional thermal color coding on the 4 bottom wheel bars (`FL`, `FR`, `RL`, `RR`): cold (blue), optimal (mint/green), overheating (amber/red), using `car.wheels[0..3].tyreCoreTemperature`.
- **In-Car Adjustment Pop-up (Toast)**:
  - Briefly highlight or show a `1.5s` top-edge toast whenever **TC**, **ABS**, **Brake Bias**, or **ERS** is changed on the steering wheel so adjustments are confirmed without looking away from braking markers.

## 2. Race Strategy
- **Pit Stop Refuel Calculator**:
  - When `MARGIN` is negative, calculate exact liters needed at the next pit stop (`REFUEL +XX.X L`) to finish the race.
- **Fuel Target (Lift & Coast)**:
  - Display `TARGET X.XX L/LAP` when running short on fuel so the driver knows the exact consumption target per lap.
- **Relative Gap Header Option**:
  - Optional compact gap readout (`▲ -1.24s | ▼ +0.85s`) to the cars immediately ahead and behind in race order.

## 3. Audio & Immersion
- **Audio Cues (`ac.AudioEvent` / local sound)**:
  - Optional subtle boot chime synced to the selected Drive Intro (`Netflix` / `PlayStation` / `Universal`).
  - Optional **Shift Beep** when `RPM >= 94%` of `rpmLimiter` for VR/cockpit immersion.
- **Auto Day / Night Brightness**:
  - Automatically dim LEDs/text slightly or increase panel opacity when `car.headlightsActive` is true or ambient light drops.

## 4. Customization & Profiles
- **Per-Car / Per-Class Profiles**:
  - Save separate HUD presets (scale, `minRPMRel`, Minimal Mode, visible elements) per car ID (`ac.getCarID(0)`), similar to `APEX-HUD` `profiles.lua`.
- **Multi-Language Support (`PT-BR` / `EN` / `ES`)**:
  - Externalize Settings labels into `language/*.json` with a language selector in `GENERAL`.
- **Custom Layout / Compact Variants**:
  - Optional **Vertical Stack** or **Ultra-Thin Bar** mode for top-of-screen placement.
