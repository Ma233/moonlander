# Moonlander 鼠标层

[English](README.md)

这是一个从 Oryx 导出的 ZSA Moonlander 键位配置，并加了一个很小的 macOS 辅助逻辑：进入第 1 层时固件发送 `F17`，离开第 1 层时发送 `F18`。Hammerspoon 脚本监听这两个按键，用来显示或隐藏鼠标聚光灯遮罩。

Oryx 布局：<https://configure.zsa.io/moonlander/layouts/Kvznl/latest/0>

```mermaid
sequenceDiagram
    participant Keyboard as Moonlander 固件
    participant macOS as macOS
    participant Hammerspoon as Hammerspoon

    Keyboard->>macOS: 第 1 层开启时发送 F17
    macOS->>Hammerspoon: keyDown F17
    Hammerspoon->>Hammerspoon: 显示鼠标聚光灯遮罩
    Keyboard->>macOS: 第 1 层关闭时发送 F18
    macOS->>Hammerspoon: keyDown F18
    Hammerspoon->>Hammerspoon: 隐藏鼠标聚光灯遮罩
```

## 目录结构

```text
keymap/
hammerspoon/
  moonlander-mouse-layer.lua
README.md
README.zh.md
```

## 避免 Rev A / Rev B 刷错

刷固件前先确认 Moonlander 的目标型号。按键盘上的物理 reset 进入 bootloader，然后运行：

```bash
system_profiler SPUSBDataType | rg -i -A20 -B5 'moonlander|zsa|3297|2003|0483|df11|stm'
```

对应关系：

```text
STM32 BOOTLOADER / 0483:df11       -> zsa/moonlander/reva
Moonlander Bootloader / 3297:2003  -> zsa/moonlander/revb
```

如果 `qmk flash` 后当次可用，但拔掉重插后系统不再识别键盘，大概率是刷错了 revision。看到 `STM32 BOOTLOADER` 时应使用 `reva`。

## 构建和刷写

使用 ZSA 的 QMK fork，因为这个 keymap 依赖 ZSA/Oryx 模块。

```bash
git clone https://github.com/zsa/qmk_firmware.git ~/qmk_firmware_zsa
cd ~/qmk_firmware_zsa
git checkout firmware25
git submodule update --init --recursive
qmk config user.qmk_home="$PWD"
```

把本仓库的 keymap 复制到 ZSA QMK 目录：

```bash
mkdir -p ~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer
rsync -a --delete ./keymap/ ~/qmk_firmware_zsa/keyboards/zsa/moonlander/keymaps/moonlander_mouse_layer/
```

编译并刷写。下面命令使用 `reva`；只有在 bootloader 检查确认是 `revb` 时才改成 `revb`。

```bash
cd ~/qmk_firmware_zsa
qmk compile -kb zsa/moonlander/reva -km moonlander_mouse_layer
qmk flash -kb zsa/moonlander/reva -km moonlander_mouse_layer
```

QMK 提示进入 bootloader 时，按 Moonlander 的 reset 按钮。

## Hammerspoon 设置

把 `hammerspoon/moonlander-mouse-layer.lua` 复制或软链接到 Hammerspoon 配置目录，并在 `~/.hammerspoon/init.lua` 中加载：

```lua
dofile(hs.configdir .. "/moonlander-mouse-layer.lua")
```

## 说明

- Hammerspoon 脚本会消费 `F17` 和 `F18`，避免它们传到其他应用。
- `.bin`、`.hex`、`.elf`、`.build/` 等构建产物会被忽略。
- 本仓库不会替你安装 QMK 或工具链。
