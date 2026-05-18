# Moonlander Mouse Layer

[中文文档](README.zh.md)

ZSA Moonlander keymap exported from Oryx, with one small macOS helper: the firmware sends `F17` when layer 1 turns on and `F18` when it turns off. Hammerspoon uses those keys to show or hide a mouse spotlight overlay.

Oryx layout: <https://configure.zsa.io/moonlander/layouts/Kvznl/latest/0>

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

## Repository Layout

```text
keymap/
hammerspoon/
  moonlander-mouse-layer.lua
README.md
```

## Avoid the Rev A / Rev B Trap

Identify your Moonlander target before flashing. Put the keyboard in bootloader mode with the physical reset button, then run:

```bash
system_profiler SPUSBDataType | rg -i -A20 -B5 'moonlander|zsa|3297|2003|0483|df11|stm'
```

Use this mapping:

```text
STM32 BOOTLOADER / 0483:df11       -> zsa/moonlander/reva
Moonlander Bootloader / 3297:2003  -> zsa/moonlander/revb
```

If `qmk flash` works once but the keyboard disappears after unplugging and reconnecting, you probably flashed the wrong revision. For `STM32 BOOTLOADER`, use `reva`.

## Build and Flash

Use ZSA's QMK fork because this keymap depends on ZSA/Oryx modules.

```bash
git clone https://github.com/zsa/qmk_firmware.git ~/qmk_firmware_zsa
cd ~/qmk_firmware_zsa
git checkout firmware25
git submodule update --init --recursive
qmk config user.qmk_home="$PWD"
```

Copy this keymap into the ZSA QMK tree:

```bash
mkdir -p ~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer
rsync -a --delete ./keymap/ ~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer/
```

Compile and flash. These commands use `reva`; switch to `revb` only if your bootloader check says so.

```bash
cd ~/qmk_firmware_zsa
qmk compile -kb zsa/moonlander/reva -km moonlander_mouse_layer
qmk flash -kb zsa/moonlander/reva -km moonlander_mouse_layer
```

Press the Moonlander's reset button when QMK asks for bootloader mode.

## Hammerspoon Setup

Copy or symlink `hammerspoon/moonlander-mouse-layer.lua` into your Hammerspoon config and load it from `~/.hammerspoon/init.lua`:

```lua
dofile(hs.configdir .. "/moonlander-mouse-layer.lua")
```

## Notes

- The script consumes `F17` and `F18` so they do not leak into other apps.
- Build output like `.bin`, `.hex`, `.elf`, and `.build/` is ignored.
- This repo does not install QMK or toolchains for you.
