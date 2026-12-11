# Lightgem Crack (`ae_lgc.kpf`)

**Author:** Aftonstjarna

Displays a transparent crack overlay across the lightgem whenever Ghost is broken (`DrAchDetected` becomes non-zero), using a single `DarkOverlay` (`TOverlay`) sprite so both Classic and Remastered lightgem styles are supported without replacing every lightgem texture.

The crack clears automatically if you reload an earlier undetected save, and hides whenever the HUD is hidden (`inv_enabled 0`).

Self-contained in a single `.kpf` archive with no `-local` setup required.

## Installation

1. Open your *Thief: The Dark Project Remastered* install folder
   (In Steam: right-click the game → **Manage** → **Browse local files**).
2. Copy `ae_lgc.kpf` into `$GAME_DIR/mods/`.
3. Launch the game, open **Extras** → **Mods**, enable **Lightgem Crack**, and click **Apply**. *(Alternatively, add `kpf:/mods/ae_lgc` to `mod_path` in `cam_user.cfg`.)*

## Configuration (Optional)

If you have **[Mod Configuration Menu (MCM)](https://github.com/Aftonstjarna/thief-mcm)** installed, all settings below appear automatically under **Extras** → **Mod Config** → **Lightgem Crack** (no extra files needed).

You can also configure them manually in `cam_user.cfg` or `user.cfg` inside your Saved Games config folder (one per line, space-separated):

- **Windows:**
  ```text
  %USERPROFILE%\Saved Games\Nightdive Studios\Thief Remastered\
  ```
- **Linux / SteamOS (Proton):**
  ```text
  ~/.local/share/Steam/steamapps/compatdata/4200960/pfx/drive_c/users/steamuser/Saved Games/Nightdive Studios/Thief Remastered/
  ```

Available settings:

| Setting | Default | Description |
|---|---|---|
| `lg_crack_enabled <0\|1>` | `1` | `1` = Show crack overlay when Ghost is broken<br>`0` = Disable overlay |
| `lg_crack_alpha <0..255>` | `220` | Overlay opacity (`0` = invisible, `255` = fully opaque) |
| `lg_crack_preview <0\|1>` | `0` | `1` = Always show crack even before detection (useful for testing alignment)<br>`0` = Show only when `DrAchDetected` is set |
| `lg_crack_offset_x <int>` | `0` | Horizontal offset in pixels from the calculated lightgem center |
| `lg_crack_offset_y <int>` | `0` | Vertical offset in pixels from the calculated lightgem center |
| `lg_crack_scale_x <25..300>` | `100` | Horizontal scale percentage relative to the lightgem HUD rect |
| `lg_crack_scale_y <25..300>` | `100` | Vertical scale percentage relative to the lightgem HUD rect |

Example `.cfg` snippet:

```text
lg_crack_enabled 1
lg_crack_alpha 220
lg_crack_preview 0
lg_crack_offset_x 0
lg_crack_offset_y 0
lg_crack_scale_x 100
lg_crack_scale_y 100
```

## Custom Artwork

To replace the included placeholder crack art with your own artwork:

1. Replace `src/intrface/lg_crack.png` with a transparent 32-bit RGBA PNG (`226x80` recommended to match the Remastered lightgem crystal window).
2. Run `python3 pack.py` to rebuild `dist/ae_lgc.kpf`.
3. Enable `lg_crack_preview 1` in MCM or `cam_user.cfg` to inspect and fine-tune position/scale directly in-game without waiting for a guard to detect you.

## Changelog

### v0.1.0
- Initial prototype (pending in-game playtesting): `DarkOverlay` (`TOverlay`) crack sprite triggered by `DrAchDetected`, with automatic HUD toggle hiding, resolution/aspect-ratio positioning, alignment/opacity settings, and MCM support.

## AI Notice

This mod and its documentation were created with AI assistance. All behavior and configuration options are reviewed and playtested by the maintainer before release.
