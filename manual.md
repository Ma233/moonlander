# Moonlander Firmware Maintenance Manual

This document records the local maintenance workflow for this repository without depending on machine-specific paths or usernames.

## Repository Contents

This repository stores an Oryx-exported ZSA Moonlander keymap plus a small QMK customization:

```text
keymap/
  config.h
  keymap.c
  keymap.json
  rules.mk
hammerspoon/
  moonlander-mouse-layer.lua
README.md
manual.md
.gitignore
```

`.gitignore` excludes local files and QMK build output such as:

```text
.DS_Store
*.log
*.md5
*.bin
*.hex
*.elf
.build/
build/
```

## Custom Behavior

`keymap/keymap.c` sends layer-state notifications from the keyboard firmware:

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

Behavior:

- Entering layer 1 sends `F17`.
- Leaving layer 1 sends `F18`.
- `MO(1)`, `TG(1)`, and any other layer-state change path can trigger it.
- A key is sent only when the active/inactive state actually changes.

The optional Hammerspoon script listens for those keys:

- `F17` starts a dimmed screen overlay with a clear circle around the current mouse position.
- `F18` stops and deletes the overlay.
- Both key events are consumed by Hammerspoon.

## QMK Environment

Install QMK CLI separately by following the official QMK documentation. This repository does not vendor or install development tools.

Use ZSA's QMK fork:

```bash
git clone https://github.com/zsa/qmk_firmware.git ~/qmk_firmware_zsa
cd ~/qmk_firmware_zsa
git checkout firmware25
git submodule update --init --recursive
qmk config user.qmk_home="$PWD"
```

Useful Moonlander targets:

```text
zsa/moonlander/reva
zsa/moonlander/revb
```

The examples below use `revb`.

## Sync Keymap Source

Choose a simple QMK keymap name. This manual uses `moonlander_mouse_layer`.

From this repository:

```bash
mkdir -p ~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer

rsync -a --delete \
  ./keymap/ \
  ~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer/
```

The synced keymap location is:

```text
~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer
```

## Compile Firmware

```bash
cd ~/qmk_firmware_zsa
qmk compile -kb zsa/moonlander/revb -km moonlander_mouse_layer
```

Expected output:

```text
~/qmk_firmware_zsa/zsa_moonlander_revb_moonlander_mouse_layer.bin
```

Intermediate files are written under `.build/`.

## Flash Firmware

```bash
cd ~/qmk_firmware_zsa
qmk flash -kb zsa/moonlander/revb -km moonlander_mouse_layer
```

Press the Moonlander's reset button when QMK asks for bootloader mode.

You can also flash the generated `.bin` with ZSA's official flashing tools.

## Hammerspoon Setup

Copy or symlink the script into the Hammerspoon config directory:

```bash
cp hammerspoon/moonlander-mouse-layer.lua ~/.hammerspoon/moonlander-mouse-layer.lua
```

Load it from `~/.hammerspoon/init.lua`:

```lua
dofile(hs.configdir .. "/moonlander-mouse-layer.lua")
```

Reload Hammerspoon after changing the file.

## Common Workflow

```bash
cd /path/to/this/repository

# 1. Edit keymap/keymap.c or other keymap files.

# 2. Sync to the ZSA QMK checkout.
rsync -a --delete \
  ./keymap/ \
  ~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer/

# 3. Compile.
cd ~/qmk_firmware_zsa
qmk compile -kb zsa/moonlander/revb -km moonlander_mouse_layer
```

## Git Hygiene

Commit source and documentation only. Do not commit firmware binaries, QMK build output, logs, or local editor state.

```bash
git status --short
git add README.md manual.md keymap hammerspoon .gitignore
git commit -m "Prepare Moonlander keymap for public release"
```
