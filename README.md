# MagicRemotePad

> **Attribution:** MagicRemotePad is a derived work based on [**a-funk/open-appleremote**](https://github.com/a-funk/open-appleremote) (MIT License). All gen-1 Apple Siri Remote Bluetooth HID unlock and `0xFC` report decoding builds directly on their work.

Turn a first-generation **Apple Siri Remote** (A1513 / A1962) into a **native Linux Multitouch Protocol B precision clickpad** with an **Apple TV–style Wayland on-screen keyboard**, managed automatically via `udev` + `systemd` with no kernel module required.

## Features

- **Native Precision Touchpad (`uinput` MT Protocol B)**: Exposes the remote as `ID_INPUT_TOUCHPAD=1` (`INPUT_PROP_POINTER | INPUT_PROP_BUTTONPAD`), giving you native `libinput` acceleration, clickpad press stabilization, kinetic 2-finger scrolling, 2-finger pinch-to-zoom, tap-to-click, 2-finger tap/click right-click, and desktop Touchpad settings.
- **Automatic Hotplug (`udev` + `systemd`)**: Nothing runs while the remote is asleep. The moment Bluetooth connects (`0005:004C:026D.*`), `udev` starts a tightly sandboxed `appleremote-touchpad@hidrawN.service` (zero capabilities, `DevicePolicy=closed`, `PrivateNetwork=yes`) and tears it down cleanly when the remote sleeps or disconnects.
- **Apple TV–Style On-Screen Keyboard (KDE Plasma Wayland)**: Press **TV** to pop up a non-focus-stealing `zwlr_layer_shell_v1` overlay (`LayerOverlay`, `KeyboardInteractivityNone`) at the bottom of the active screen:
  - Smooth appear/disappear animations and thumb-rest parallax tilt.
  - Touchpad switches from pointer mode to directional grid navigation (resolves staggered keys like `w → a/s` and `, → z/x` by swipe angle), with pointer devices strictly muted while typing.
  - 3 layers (`abc`/`ABC` with single-shot Shift & Caps Lock, `123` numbers/punctuation, `#+=` symbols & arrow keys).
  - Auto-dismisses when you click outside the keyboard with another mouse/touchpad, press **TV** again, or click **Done**.

## Controls

### Touchpad mode (default)
| Remote input | Action |
|---|---|
| **1-finger slide / tap** | Move pointer / tap-to-click (via `libinput`) |
| **2-finger slide / pinch** | Kinetic scrolling / pinch-to-zoom |
| **1-finger / 2-finger click** | Left click / Right click (clickfinger clickpad) |
| **Menu** | Right click (`BTN_RIGHT`) |
| **TV / Home** | Toggle On-Screen Keyboard (or Middle click if OSK app isn't running) |
| **Play/Pause** | Media Play/Pause |
| **Volume + / −** | Volume Up / Down |

### On-Screen Keyboard mode (press TV to toggle)
| Remote input | Action |
|---|---|
| **Slide / flick touchpad** | Navigate keys (directional up/down/left/right) |
| **Click** (press touchpad) | Type highlighted key (or toggle `⇧` / `123` / `#+=` / `Done`) |
| **Menu** | Backspace (`⌫`) |
| **Play/Pause** | Space |
| **Volume + / −** | Volume Up / Down |
| **TV** | Close OSK and return to precision touchpad |

## Requirements

- Linux with BlueZ (`hog` plugin enabled, default on Linux) and `systemd` / `udev`
- Python 3.8+ (touchpad driver uses the Python standard library only)
- For the On-Screen Keyboard overlay: **KDE Plasma 6 on Wayland** (`zwlr_layer_shell_v1`) with `PySide6` and `layer-shell-qt` (`org.kde.layershell`)

## Setup

### 1. Pair the Siri Remote (once)

Hold **Menu + Volume Up** for ~5 seconds next to your computer, then pair in `bluetoothctl`:

```sh
bluetoothctl --agent NoInputNoOutput
# inside bluetoothctl:
default-agent
menu scan
transport le
back
scan on
# Look for Apple manufacturer data (0x004c) + Human Interface Device (00001812)
pair AA:BB:CC:DD:EE:FF
trust AA:BB:CC:DD:EE:FF
connect AA:BB:CC:DD:EE:FF
scan off
quit
```

If the remote won't reconnect after sleeping, set `Privacy = off` under `[General]` in `/etc/bluetooth/main.conf` and restart `bluetooth`.

### 2. Recommended: Drop Bluetooth LE latency from 45 ms (22 Hz) to 7.5 ms (133 Hz)

Linux/BlueZ defaults to a 30–50 ms BLE connection interval, which limits the Siri Remote's touch rate to ~22 Hz. Setting the per-device connection interval to `6–8` (units of 1.25 ms = 7.5–10 ms) unlocks smooth **133 Hz** touchpad tracking:

```sh
sudo systemctl stop bluetooth
# Edit /var/lib/bluetooth/<ADAPTER_MAC>/<REMOTE_MAC>/info and set (or add):
# [ConnectionParameters]
# MinInterval=6
# MaxInterval=8
# Latency=0
# Timeout=216
sudo systemctl start bluetooth
```

### 3. Install the hotplug touchpad driver & OSK service

```sh
sudo ./install.sh
```

This installs:
- `/usr/local/bin/appleremote-touchpad`
- `/usr/local/bin/appleremote-osk`
- `/etc/systemd/system/appleremote-touchpad@.service`
- `/etc/systemd/user/appleremote-osk.service`
- `/etc/udev/rules.d/72-appleremote-touchpad.rules`

Check status after waking the remote with any button:

```sh
systemctl status 'appleremote-touchpad@*.service'
systemctl --user status appleremote-osk.service
```

To adjust default touchpad sensitivity, add `--speed 1.2` (or `0.8`) to `ExecStart` in `/etc/systemd/system/appleremote-touchpad@.service` and run `sudo systemctl daemon-reload` (or adjust Touchpad speed in System Settings).

### Uninstall

```sh
sudo ./uninstall.sh
```

## License

MagicRemotePad is licensed under the **GNU General Public License v3.0** ([LICENSE](LICENSE)), with an **Additional Permission under GPLv3 Section 7** ([NOTICE](NOTICE)) granting all current and future contributors and maintainers of [`a-funk/open-appleremote`](https://github.com/a-funk/open-appleremote) and any of its forks permission to incorporate and redistribute any portions of MagicRemotePad's original code under the **MIT License**.

Derived from [a-funk/open-appleremote](https://github.com/a-funk/open-appleremote) (MIT License; see [NOTICE](NOTICE)).

Apple, Siri, and Apple TV are trademarks of Apple Inc. This project is not affiliated with or endorsed by Apple.
