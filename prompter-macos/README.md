# Prompter

A small, single-file teleprompter overlay for macOS. It floats a translucent, scrolling script at the top of your screen, close to the camera lens, so you can read while looking almost straight at the camera during video calls and recordings.

Prompter lives in the menu bar, has no Dock icon, and is written in Swift using SwiftUI and AppKit with no third-party dependencies.

## Features

- **Floating overlay** that stays above other windows and follows you across Spaces and full-screen apps.
- **Click-through lock mode:** the overlay ignores the mouse, so it never gets in the way of the app underneath.
- **Unlock mode** to drag the overlay into position and resize it from its edges.
- **Hidden from screen sharing** (best effort; see [Limitations](#limitations)).
- **Global keyboard shortcuts** for play/pause, speed, restart and more, which work while another app is in front.
- **Built-in script editor** and **plain-text file loading**.
- **Adjustable** scroll speed, font size and backdrop opacity.
- **Optional looping** when the script reaches the end.
- **Reset Window** safety net (button and shortcut) if the overlay is ever lost or oversized.

## Requirements

- macOS 13 (Ventura) or later
- Xcode command-line tools with Swift 5.9 or later (`xcode-select --install`)

## Quick start

```bash
git clone https://github.com/<your-username>/prompter-macos.git
cd prompter-macos
./build.sh
./build/Prompter
```

A translucent bar appears at the top centre of your main display, and a captions icon appears in the menu bar. Keep the Terminal window open while it runs; closing it quits the app.

To build a double-clickable, menu-bar-only app bundle instead:

```bash
./build.sh --app
open build/Prompter.app
```

### Keeping it in the Dock and updating

Build the app bundle (`./build.sh --app`), drag `build/Prompter.app` onto the Dock, and launch it from there. The Dock icon only appears while Prompter is running, because it is a menu bar app.

To update, pull the latest source, then run `pkill Prompter && ./build.sh --app`. Rebuilding replaces the bundle at the same path, so your existing Dock shortcut starts the new version. Check the version in the footer of the control panel.

## Using Prompter

1. Click the menu bar icon to open the control panel.
2. Choose **Edit Script...** to type or paste text, or **Load .txt...** to open a plain-text file.
3. Press **Option+L** to unlock the overlay, drag it beside your camera, then press **Option+L** again to lock it.
4. Press **Option+Space** to start or pause.

See [docs/USAGE.md](docs/USAGE.md) for the full guide.

## Keyboard shortcuts

All shortcuts are global and use the Option key.

| Shortcut | Action |
| --- | --- |
| Option+Space | Play / pause |
| Option+R | Restart from the beginning |
| Option+L | Lock / unlock (click-through on / off) |
| Option+Up / Down | Increase / decrease scroll speed by 0.1 |
| Option+Left / Right | Nudge the text up / down by 40 points |
| Option+0 | Reset window size and position |
| Option+E | Open the script editor |
| Option+O | Open a `.txt` file |

> **Note:** because these are system-wide, no other app can use these combinations while Prompter is running, and Option+key characters (for example `ø`, `¬`, `®`, `º`) cannot be typed. See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

## Settings

| Setting | Range | Default |
| --- | --- | --- |
| Scroll speed | 0.2 to 2.5 (steps of 0.1) | 0.7 |
| Font size | 15 to 36 pt | 19 pt |
| Backdrop opacity | 15% to 85% | 50% |
| Loop when finished | on / off | on |

Settings and the current script are saved automatically and restored on the next launch. The window position is not saved; use Option+0 to return it to the default. The command-line binary and the `.app` bundle keep separate saved settings.

## Limitations

- **Screen-share hiding is best effort.** Prompter sets the window's sharing type to "none". Some capture methods, particularly on recent macOS releases, may still capture it. Test with your own conferencing software before relying on it.
- **Plain text only.** Files must be UTF-8. A file in another encoding is silently ignored.
- **Window position is not remembered.** The script and settings are saved, but the overlay returns to the top centre on each launch.
- **Main display only.** The overlay opens on the main screen.
- **Global shortcuts are fixed** and not yet configurable.
- **Developed and tested informally** on a single machine. There is no automated test suite.

## Documentation

- [Usage guide](docs/USAGE.md)
- [Architecture and design notes](docs/ARCHITECTURE.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Contributing](CONTRIBUTING.md)
- [Changelog](CHANGELOG.md)

## Roadmap

- Remember the window position
- Configurable shortcuts
- Mirror (flip) mode for hardware prompter glass
- Countdown before scrolling starts
- Multi-display support and remembered window position
- Signed and notarised releases

## Licence

Released under the [MIT Licence](LICENSE).
