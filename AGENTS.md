# AGENTS.md

This file provides guidance to AI coding agents working with code in this repository.

## What this is

A ZMK firmware user-config for the **Temper**, a 36-key split keyboard (3x5 + 3 thumb keys per half) on nice!nano v2 controllers. It contains both the custom shield definition and the personal keymap.

## Building and flashing

There is no local build setup. Firmware is built by GitHub Actions on every push (`.github/workflows/build.yml` reuses ZMK's `build-user-config.yml@main`). The build matrix is in `build.yaml` (`temper_left` and `temper_right` on `nice_nano//zmk`, the Zephyr 4.1 board name). ZMK is pinned to `main` in `config/west.yml`, so upstream ZMK changes can break builds without any change here.

- Check build status: `gh run list --limit=1`
- Flash a half: `./update-firmware.sh [left|right]` (default `left`) — requires the latest `build.yml` run on `main` to have succeeded and the nice!nano mounted at `/Volumes/NICENANO` (bootloader mode). It downloads the artifact via `gh run download` and copies `temper_<side>-nice_nano__zmk-zmk.uf2`. An I/O error during the copy is expected (the board reboots and unmounts as soon as it has the file).

A keymap change can only be validated by pushing and checking the CI result (`gh run view --log-failed` for devicetree errors).

## Layout

- `boards/shields/temper/` — shield hardware definition. `temper.dtsi` holds the shared kscan (col2row GPIO matrix, rows on pro_micro 4–7), matrix transform, and SSD1306 OLED. `temper_left.overlay`/`temper_right.overlay` set column GPIOs (mirrored order) and the right half's `col-offset = <5>`. Left half is the split central (`Kconfig.defconfig`). `zephyr/module.yml` sets `board_root: .` so ZMK finds this shield.
- `config/temper.keymap` — the keymap.
- `config/temper.conf` — Kconfig options (sleep, split battery reporting, Studio).
- `config/keys_se.h` — `SE_*` keycode aliases for the **Swedish OS layout**. The host uses a Swedish layout, so always use `SE_*` names for symbols (e.g. `SE_MINS` maps to HID `SLASH`); plain ZMK keycodes for punctuation will produce the wrong character.

## Keymap conventions

- Key positions are 0–35: rows of 10 (positions 0–29), thumbs 30–35. `LEFT_HAND`, `RIGHT_HAND`, `THUMBS` macros list these and are used by combos and hold-tap trigger positions.
- Layers (by index define): `COLEMAK` (Colemak-DH base), `NAVI` (numbers + arrows), `SYMB` (symbols), `MEDIA` (BT/media, tri-layer: active while both `NAVI` and `SYMB` are held), `ONE_SHOT` (F-keys and å/ä/ö). Layer node order must match the `#define` indices.
- Homerow mods use urob's "timeless" hold-tap via the `HM(OTHER_HAND)` macro: `&lhm` for left-hand keys, `&rhm` for right-hand keys (each triggers hold only on opposite-hand/thumb keys). `HM`'s first argument is the hold behavior: `&rnm` on the right bottom row uses the `mod_navi` macro so holding it gives the modifier plus the `NAVI` layer (for mod + number with the left hand).
- `___` is an alias for `&trans`. The ASCII-box comment rows are column guides; keep bindings aligned under them.
- Å/Ä/Ö are combos on adjacent right top-row keys (5+6, 6+7, 7+8) on the base layer.
