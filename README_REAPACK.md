# Mastering wPy — REAPER ReaPack Repository

**Created by [hgtech.info](https://hgtech.info)**

This ReaPack repository provides two native REAPER tools that run on **Windows, macOS (Apple Silicon & Intel), and Linux**:

1. **`Effects/hgtech_info/Mastering_wPy_5Stage_Console.jsfx`** — Native real-time REAPER JSFX mastering plugin implementing all 5 Mastering wPy stages (`Input/24dB Subsonic HPF` → `Mid/Side Proportional-Q EQ` → `Sidechain-Filtered Optical + Discrete VCA Dynamics` → `Clean/Nickel/Iron/Steel Transformer Saturation` → `Lookahead Brickwall Limiter`) with a **Brushed Stainless Steel** live stereo Peak/RMS/Crest/GR visualizer.
2. **`Scripts/hgtech_info/Mastering_wPy_Render_Item_Bridge.lua`** — REAPER ReaScript bridge that sends any selected audio item directly through the local Python `Mastering wPy` DSP engine (`pedalboard` + 4x oversampled `scipy` + `pyloudnorm`), exports 24-bit/48kHz WAV + 320kbps MP3, and drops the master onto a new track for instant A/B.

---

## Option A: Instant Local Install in REAPER (No Internet / GitHub Needed)
1. In REAPER, open **Options → Show REAPER resource path in explorer/finder...**
2. Copy the `Effects/hgtech_info/` folder into REAPER's `Effects/` folder.
3. Copy the `Scripts/hgtech_info/` folder into REAPER's `Scripts/` folder.
4. Restart REAPER (or click **FX → Refresh**). Add **`JS: Mastering wPy - 5-Stage Studio Mastering Console`** on your Master Bus!
5. For the Python bridge script, open **Actions → Show action list → New action → Load ReaScript...** and select `Mastering_wPy_Render_Item_Bridge.lua`.

## Option B: Host as a Public/Private ReaPack Repository (GitHub)
1. Push the contents of this `Reaper/` folder to a GitHub repository (e.g. `mastering-wpy-reapack`).
2. Replace `HEXCODE89` in `index.xml` with your GitHub username.
3. In REAPER, go to **Extensions → ReaPack → Import repositories...** and paste:
   ```text
   https://raw.githubusercontent.com/HEXCODE89/mastering-wpy-reapack/main/index.xml
   ```
4. Open **Extensions → ReaPack → Browse packages**, search **`Mastering wPy`**, right-click → **Install**, and click **Apply**.
