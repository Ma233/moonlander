# Moonlander Mouse Layer

> This project was generated with Codex, comes with no warranty or responsibility, and is offered on a good-luck basis.

This repository contains a ZSA Moonlander keymap exported from Oryx and extended with a small QMK customization for macOS.

Oryx layout: <https://configure.zsa.io/moonlander/layouts/Kvznl/latest/0>

The keyboard sends `F17` when layer 1 becomes active and `F18` when layer 1 becomes inactive. A companion Hammerspoon script listens for those keys and shows a mouse spotlight overlay while the layer is active.

```mermaid
sequenceDiagram
    participant Keyboard as Moonlander firmware
    participant macOS as macOS
    participant Hammerspoon as Hammerspoon

    Keyboard->>macOS: F17 when layer 1 turns on
    macOS->>Hammerspoon: keyDown F17
    Hammerspoon->>Hammerspoon: show mouse spotlight overlay
    Keyboard->>macOS: F18 when layer 1 turns off
    macOS->>Hammerspoon: keyDown F18
    Hammerspoon->>Hammerspoon: hide mouse spotlight overlay
```

## What This Customization Does

- Keeps the Oryx-generated Moonlander layout in `keymap/`.
- Uses layer 0 as the main typing layer.
- Uses layer 1 for mouse keys, navigation, function keys, audio volume, and RGB controls.
- Sends `F17` once when layer 1 becomes active.
- Sends `F18` once when layer 1 becomes inactive.
- Lets macOS react to the layer state without requiring a keyboard-specific driver.

The firmware hook is implemented in `keymap/keymap.c`:

```c
layer_state_t layer_state_set_user(layer_state_t state) {
  static bool layer1_active = false;
  bool new_layer1_active = IS_LAYER_ON_STATE(state, 1);

  if (new_layer1_active != layer1_active) {
    tap_code(new_layer1_active ? KC_F17 : KC_F18);
    layer1_active = new_layer1_active;
  }

  return state;
}
```

## Repository Layout

```text
keymap/
  config.h
  keymap.c
  keymap.json
  rules.mk
hammerspoon/
  moonlander-mouse-layer.lua
manual.md
README.md
```

## Build

Use ZSA's QMK fork because this keymap depends on ZSA/Oryx modules.

```bash
git clone https://github.com/zsa/qmk_firmware.git ~/qmk_firmware_zsa
cd ~/qmk_firmware_zsa
git checkout firmware25
git submodule update --init --recursive
qmk config user.qmk_home="$PWD"
```

Copy this repository's keymap into the ZSA QMK tree. You can choose any simple keymap name; the examples below use `moonlander_mouse_layer`.

```bash
mkdir -p ~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer
rsync -a --delete ./keymap/ ~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer/
```

Compile for Moonlander Mark I / rev B:

```bash
cd ~/qmk_firmware_zsa
qmk compile -kb zsa/moonlander/revb -km moonlander_mouse_layer
```

If your Moonlander uses another revision, replace `zsa/moonlander/revb` with the correct target.

## Flash

```bash
cd ~/qmk_firmware_zsa
qmk flash -kb zsa/moonlander/revb -km moonlander_mouse_layer
```

Press the Moonlander's reset button when QMK asks for bootloader mode.

You can also flash the generated `.bin` file with ZSA's official flashing tools.

## Hammerspoon Setup

Copy `hammerspoon/moonlander-mouse-layer.lua` into your Hammerspoon configuration and load it from `~/.hammerspoon/init.lua`:

```lua
dofile(hs.configdir .. "/moonlander-mouse-layer.lua")
```

The script consumes `F17` and `F18` events so they do not leak into other macOS applications.

## Notes

- Build output such as `.bin`, `.hex`, `.elf`, and `.build/` is intentionally ignored.
- The Oryx-generated `keymap.json` references the `zsa/oryx` and `zsa/defaults` modules, so ZSA's QMK fork and initialized submodules are expected.
- `F17` and `F18` are used because they are rarely bound by applications and work well as internal macOS automation triggers.
