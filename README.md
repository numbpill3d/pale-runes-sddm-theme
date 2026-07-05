# Pale Runes

Pale Runes is a custom SDDM theme built around a near-white retro terminal aesthetic with cyber-occult / alien-ritual overtones.

It uses:
- a pale grey to almost-white background
- dark purple and graphite-grey accents
- faint top and bottom rune marquees
- a smaller asymmetric login core
- sigil framing and side-channel status text
- a subtle animated cellular-automata-like grey static field in the background

## Preview

Full preview:

![Pale Runes full preview](assets/pale-runes-full-preview.png)

Cropped preview:

![Pale Runes cropped preview](assets/pale-runes-cropped-preview.png)

Earlier pass:

![Pale Runes retro preview](assets/pale-runes-retro-preview.png)

## Repository layout

```text
.
├── assets/
│   ├── pale-runes-cropped-preview.png
│   ├── pale-runes-full-preview.png
│   └── pale-runes-retro-preview.png
├── extras/
│   └── 99-pale-runes.conf
├── theme/
│   ├── Main.qml
│   ├── metadata.desktop
│   └── theme.conf
├── LICENSE
└── README.md
```

## Requirements

- Linux
- SDDM
- Qt6 SDDM greeter package (commonly `sddm` or distro equivalent)
- `sudo` for installing into system SDDM theme directories

Optional for preview/testing:
- `xvfb-run`
- `sddm-greeter-qt6`
- `imagemagick`
- `xdotool`

## Install

### 1. Clone the repository

```bash
git clone https://github.com/numbpill3d/pale-runes-sddm-theme.git
cd pale-runes-sddm-theme
```

### 2. Install the theme files

```bash
sudo mkdir -p /usr/share/sddm/themes/pale-runes
sudo install -m 0644 theme/Main.qml /usr/share/sddm/themes/pale-runes/Main.qml
sudo install -m 0644 theme/metadata.desktop /usr/share/sddm/themes/pale-runes/metadata.desktop
sudo install -m 0644 theme/theme.conf /usr/share/sddm/themes/pale-runes/theme.conf
```

### 3. Activate the theme safely with a drop-in

```bash
sudo install -d /etc/sddm.conf.d
sudo install -m 0644 extras/99-pale-runes.conf /etc/sddm.conf.d/99-pale-runes.conf
```

That drop-in contains:

```ini
[Theme]
Current=pale-runes
```

Using a high-priority drop-in is safer than editing distro-managed files directly.

## Apply it live

Important: restarting SDDM will end your current graphical session.

Choose one:

- reboot normally, or
- restart SDDM manually:

```bash
sudo systemctl restart sddm
```

If you are currently logged into the desktop session and do not want to be kicked out immediately, install and activate first, then reboot later.

## Preview / test without switching your current session

If your system has `sddm-greeter-qt6` and `xvfb-run`, you can render the greeter in test mode:

```bash
xvfb-run -a -s '-screen 0 1600x900x24' \
  sddm-greeter-qt6 --test-mode --theme "$PWD/theme"
```

For a screenshot-based preview:

```bash
xvfb-run -a -s '-screen 0 1600x900x24' bash -lc '
  sddm-greeter-qt6 --test-mode --theme "$PWD/theme" >/tmp/pale-runes-preview.log 2>&1 &
  pid=$!
  sleep 5
  import -display "$DISPLAY" -window root /tmp/pale-runes-preview.png
  kill "$pid" || true
  wait "$pid" || true
'
```

Then inspect:

```bash
xdg-open /tmp/pale-runes-preview.png
```

## Notes about previewing

Some SDDM setups force an input method such as `qtvirtualkeyboard` from an existing config drop-in. In test mode, that can spawn an on-screen keyboard and partially cover the preview.

If that happens, check files like:

```bash
/etc/sddm.conf
/etc/sddm.conf.d/*.conf
```

Look for lines like:

```ini
[General]
InputMethod=qtvirtualkeyboard
```

You can either:
- dismiss the keyboard inside the preview display, or
- temporarily move the specific preview-interfering drop-in out of the way, capture your screenshot, and restore it immediately

## Rollback / uninstall

To stop using Pale Runes and remove the override:

```bash
sudo rm -f /etc/sddm.conf.d/99-pale-runes.conf
```

To remove the theme files too:

```bash
sudo rm -rf /usr/share/sddm/themes/pale-runes
```

Then either restore another theme override or reboot / restart SDDM.

## Customization guide

### Main visual logic

- `theme/Main.qml` contains the full layout, colors, animation, login controls, and power controls.
- `theme/theme.conf` sets the base background type/color.
- `theme/metadata.desktop` defines the theme metadata SDDM reads.

### Easy things to tweak

#### Background palette

Search in `theme/Main.qml` for the main gradient and automata colors:

- `#efedf0`
- `#e8e6e9`
- `#dfdde1`
- `#c2bec6`
- `#d0ccd3`

#### Accent colors

Purple/terminal accents are mostly built around values like:

- `#5f4c78`
- `#715d87`
- `#5c4576`
- `#735793`

#### Login core sizing

The login panel is controlled here:

```qml
Rectangle {
    id: loginPanel
    width: 338
    height: 208
}
```

#### Cellular automata density and speed

The background motion is controlled by:

- `property int cols: 88`
- `property int rows: 50`
- `Timer { interval: 320 }`
- `seedCells()`
- `stepCells()`

Increasing `cols` / `rows` makes the pattern finer.
Reducing the timer interval makes the pattern update faster.
Changing the survival/birth rules in `stepCells()` changes the overall texture.

#### Rune marquees

The top and bottom scrolling strips are driven by `runeLine` plus the `topBar` and `bottomBar` animations.

#### Side-channel text

The ritual console readouts live in plain text blocks in `Main.qml`, so you can swap in your own phrases easily.

## Activation precedence

If Pale Runes does not appear after install, inspect the active SDDM config priority:

```bash
grep -R "^Current=" /etc/sddm.conf /etc/sddm.conf.d 2>/dev/null
```

Your later-sorting file should win. `99-pale-runes.conf` is intentionally named to outrank earlier distro drop-ins.

## License

This repository is licensed under CC-BY-SA-4.0. See `LICENSE`.
