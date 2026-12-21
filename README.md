# Lightgem Crack (`ae_lgc.kpf`)

**Author:** Aftonstjarna

Displays a transparent crack overlay across the lightgem crystal whenever Ghost is broken (`DrAchDetected` becomes non-zero), using a single `DarkOverlay.DrawBitmap` sprite (`intrface/lg_crack.png` + `intrface/lg_crack.mtl`) so both Classic and Remastered lightgem styles are supported without replacing every lightgem texture. It can also play a one-shot glass-shatter sound effect (`snd/sfx/lg_crack.wav`) when Ghost breaks during gameplay.

The crack clears automatically if you reload an earlier undetected save, and hides whenever the native HUD is hidden (`HideInterface` / `inv_enabled 0`).

Self-contained in a single `.kpf` archive with no `-local` setup required.

## Installation

1. Open your *Thief: The Dark Project Remastered* install folder (`$GAME_DIR`)
   (In Steam: right-click the game → **Manage** → **Browse local files**).
2. Extract `ae_lgc-<version>.zip` directly into `$GAME_DIR/` so `mods/ae_lgc.kpf` goes into `$GAME_DIR/mods/`.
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
| `lg_crack_sound <0\|1>` | `1` | `1` = Play a glass-shatter sound once when Ghost breaks during gameplay<br>`0` = Disable crack sound |
| `lg_crack_preview <0\|1>` | `0` | `1` = Always show crack even before detection (useful for testing alignment)<br>`0` = Show only when `DrAchDetected` is set |
| `lg_crack_offset_x <int>` | `0` | Horizontal offset in pixels from the calculated lightgem center |
| `lg_crack_offset_y <int>` | `0` | Vertical offset in pixels from the calculated lightgem center |

Example `.cfg` snippet:

```text
lg_crack_enabled 1
lg_crack_sound 1
lg_crack_preview 0
lg_crack_offset_x 0
lg_crack_offset_y 0
```

## Custom Artwork & Sound

To replace the included placeholder crack art with your own artwork:

1. Replace `src/intrface/lg_crack.png` with a transparent 32-bit RGBA PNG (`226x80` recommended to match the Remastered lightgem crystal window).
2. Adjust `src/intrface/lg_crack.mtl` (`ui_scale 90 28`) if you want a different drawn size on the scaled HUD canvas.
3. Run `python3 pack.py` to rebuild `dist/ae_lgc.kpf`.
4. Enable `lg_crack_preview 1` in MCM or `cam_user.cfg` to inspect and fine-tune position directly in-game without waiting for a guard to detect you.

To replace the crack sound effect, swap `src/snd/sfx/lg_crack.wav` with your own 16-bit PCM `.wav` file and rebuild with `python3 pack.py`.

## Credits

- Glass shatter sound effect by freesound_community on Pixabay / Freesound.

## Changelog

### v1.1.0
- Added a one-shot glass-shatter sound effect (`snd/sfx/lg_crack.wav`) that plays once when Ghost breaks during active gameplay (`DrAchDetected` flips from `0` to non-zero), without replaying when loading an already-detected save or toggling preview mode.
- Added the `lg_crack_sound` setting (default `1`) in `cam_user.cfg` and MCM to toggle the crack sound.
- Packaged releases as a root-extract archive (`ae_lgc-1.1.0.zip`) containing `mods/ae_lgc.kpf`.

### v1.0.0
- Initial release: overlays a transparent crack across the lightgem crystal whenever Ghost is broken (`DrAchDetected`), clears automatically when reloading an earlier undetected save, hides with the native HUD, and includes alignment offsets, preview mode, and MCM configuration support.

## AI Notice

This mod and its documentation were created with AI assistance. All behavior and configuration options were reviewed and playtested by the maintainer.
